defmodule Sigra.Install.Features.AdminHooksJsTest do
  use ExUnit.Case, async: true

  # Hermetic coverage for timestamp formatting and the delegated copy handler. The hook is a
  # plain script with no exports, so it is executed inside a `node:vm` context
  # whose `document` / `window` / `navigator` are minimal stubs — no browser, no
  # scaffolded app, no npm install. Deliberately NOT `:scaffold`-tagged: this
  # harness scaffolds nothing, so it belongs in the default `mix ci` step.
  @moduletag timeout: 60_000

  @template_hook "priv/templates/sigra.install/admin/admin_hooks.js"

  test "the delegated [data-copy] handler copies the trimmed attribute payload" do
    if node = System.find_executable("node") do
      result = run_harness!(node)

      assert result["payload"] == "audit-event-id"
      assert "[data-copy]" in result["selectors"]
      assert result["copyExport"] == true
    else
      flunk("node executable is required for the admin hooks copy-delegate harness")
    end
  end

  test "an empty or missing payload copies nothing and never throws" do
    if node = System.find_executable("node") do
      result = run_harness!(node)

      assert result["emptyPayloadWrites"] == []
      assert result["emptyPayloadError"] == nil
      assert result["missingPayloadWrites"] == []
      assert result["missingPayloadError"] == nil
    else
      flunk("node executable is required for the admin hooks copy-delegate harness")
    end
  end

  test "a non-element click target never throws and copies nothing" do
    if node = System.find_executable("node") do
      result = run_harness!(node)

      assert result["nonElementError"] == nil
      assert result["nullTargetError"] == nil
      assert result["nonElementWrites"] == []
    else
      flunk("node executable is required for the admin hooks copy-delegate harness")
    end
  end

  test "a second load installs no second click listener" do
    if node = System.find_executable("node") do
      result = run_harness!(node)

      assert result["copyListenersAfterFirstLoad"] == 1
      assert result["copyListenersAfterSecondLoad"] == 1
    else
      flunk("node executable is required for the admin hooks copy-delegate harness")
    end
  end

  test "attribute-only timestamp patches restore metadata and settle without writes" do
    result = run_harness!(System.find_executable("node"))
    assert "Local: " <> _ = result["restoredTitle"]
    assert result["restoredMarker"] == ""
    assert result["restoredText"] == "2026-05-14 07:10:13"
    assert result["updatedText"] == "2026-05-14 08:10:13"
    assert result["updatedTitle"] != result["restoredTitle"]
    assert result["settledWrites"] == 0
    assert result["fallbackText"] == "server UTC"
    assert result["fallbackMarker"] == ""
  end

  defp run_harness!(node) do
    tmp_dir =
      Path.join(System.tmp_dir!(), "sigra_admin_hooks_js_#{System.unique_integer([:positive])}")

    File.mkdir_p!(tmp_dir)

    try do
      File.write!(Path.join(tmp_dir, "admin_hooks_under_test.js"), File.read!(@template_hook))
      File.write!(Path.join(tmp_dir, "runner.mjs"), runner_source())

      {stdout, 0} =
        System.cmd(node, [Path.join(tmp_dir, "runner.mjs")], stderr_to_stdout: true)

      Jason.decode!(stdout)
    after
      File.rm_rf!(tmp_dir)
    end
  end

  defp runner_source do
    ~S'''
    import { readFileSync } from "node:fs";
    import vm from "node:vm";

    const source = readFileSync(
      new URL("./admin_hooks_under_test.js", import.meta.url),
      "utf8",
    );

    function makeElement(attributes = {}) {
      const attrs = { ...attributes };
      return {
        attributes: attrs,
        children: [],
        className: "",
        textContent: "",
        dataset: {},
        classList: { add() {}, remove() {} },
        setAttribute(name, value) {
          attrs[name] = String(value);
        },
        getAttribute(name) {
          return Object.prototype.hasOwnProperty.call(attrs, name) ? attrs[name] : null;
        },
        removeAttribute(name) {
          delete attrs[name];
        },
        hasAttribute(name) {
          return Object.prototype.hasOwnProperty.call(attrs, name);
        },
        appendChild(child) {
          this.children.push(child);
          return child;
        },
        removeChild(child) {
          const index = this.children.indexOf(child);
          if (index !== -1) this.children.splice(index, 1);
          return child;
        },
        querySelectorAll() {
          return [];
        },
        querySelector() {
          return null;
        },
      };
    }

    // A fresh sandbox per scenario: the hook is an IIFE that mutates window, so
    // isolation between cases must be structural, not a reset.
    function createHarness() {
      const clickListeners = [];
      const timers = [];
      const writes = [];
      const documentElement = makeElement();
      const body = makeElement();
      const region = makeElement();

      const documentStub = {
        readyState: "complete",
        documentElement,
        body,
        addEventListener(type, handler) {
          if (type === "click") clickListeners.push(handler);
        },
        removeEventListener() {},
        createElement() {
          return makeElement();
        },
        querySelector(selector) {
          return selector === ".sg-toast-region" ? region : null;
        },
        querySelectorAll() {
          return [];
        },
      };

      const windowStub = {
        localStorage: {
          getItem() {
            return null;
          },
          setItem() {},
          removeItem() {},
        },
        addEventListener() {},
        removeEventListener() {},
        setTimeout(fn, ms) {
          timers.push({ fn, ms });
          return timers.length;
        },
        clearTimeout() {},
        document: documentStub,
      };

      const navigatorStub = {
        clipboard: {
          writeText(payload) {
            writes.push(payload);
            return Promise.resolve();
          },
        },
      };

      const context = vm.createContext({
        window: windowStub,
        document: documentStub,
        navigator: navigatorStub,
        console,
        Date,
        Promise,
        JSON,
      });

      return { context, clickListeners, writes };
    }

    function load(harness) {
      vm.runInContext(source, harness.context, {
        filename: "admin_hooks_under_test.js",
      });
    }

    function dispatch(harness, event) {
      try {
        for (const listener of harness.clickListeners) listener(event);
        return null;
      } catch (error) {
        return String((error && error.message) || error);
      }
    }

    function targetFor(attributes) {
      const element = makeElement(attributes);
      element.selectorsAsked = [];
      return {
        element,
        target: {
          closest(selector) {
            element.selectorsAsked.push(selector);
            return selector === "[data-copy]" ? element : null;
          },
        },
      };
    }

    // Several delegated listeners share the document click event; this counts
    // only the ones that treat the event as a copy.
    function copyListenerCount(harness) {
      let count = 0;

      for (const listener of harness.clickListeners) {
        const probe = {
          target: {
            closest(selector) {
              if (selector === "[data-copy]") count += 1;
              return null;
            },
          },
        };

        try {
          listener(probe);
        } catch (error) {
          // a throwing listener is reported by the dispatch cases instead
        }
      }

      return count;
    }

    const results = {};

    // (a) a payload is copied verbatim, trimmed of surrounding whitespace.
    {
      const harness = createHarness();
      load(harness);
      const { element, target } = targetFor({ "data-copy": "  audit-event-id \n" });
      results.payloadError = dispatch(harness, { target });
      results.payload = harness.writes[0] ?? null;
      results.writes = harness.writes.length;
      results.selectors = element.selectorsAsked;
      results.copyExport = Boolean(
        harness.context.window.SigraAdminHooks &&
          harness.context.window.SigraAdminHooks.CopyToClipboard,
      );
    }

    // (b) empty and missing payloads do nothing, and never throw.
    {
      const harness = createHarness();
      load(harness);
      const empty = targetFor({ "data-copy": "   " });
      results.emptyPayloadError = dispatch(harness, { target: empty.target });
      results.emptyPayloadWrites = harness.writes.slice();

      const missing = targetFor({});
      results.missingPayloadError = dispatch(harness, { target: missing.target });
      results.missingPayloadWrites = harness.writes.slice();
    }

    // (c) a non-element target (and a missing one) never throws.
    {
      const harness = createHarness();
      load(harness);
      results.nonElementError = dispatch(harness, { target: {} });
      results.nullTargetError = dispatch(harness, { target: null });
      results.nonElementWrites = harness.writes.slice();
    }

    // (d) the idempotency guard prevents a second listener on a second load.
    {
      const harness = createHarness();
      load(harness);
      results.copyListenersAfterFirstLoad = copyListenerCount(harness);
      load(harness);
      results.copyListenersAfterSecondLoad = copyListenerCount(harness);
    }

    // Simulate delivery of only the records the formatter actually subscribed to.
    {
      const harness = createHarness();
      const { document, window } = harness.context;
      const host = makeElement({ "data-utc": "2026-05-14T07:10:13.123456Z" });
      const time = makeElement();
      time.textContent = "2026-05-14 07:10:13";
      host.closest = (selector) => selector === "[data-utc]" ? host : null;
      host.querySelector = (selector) => selector === "time" ? time : null;
      document.querySelector = (selector) => selector === ".sg-admin-shell" ? document.body : null;
      document.querySelectorAll = (selector) => selector.startsWith("[data-utc]") ? [host] : [];

      let callback, options;
      window.MutationObserver = class {
        constructor(fn) { callback = fn; }
        observe(_shell, config) { options = config; }
      };
      load(harness);
      const deliver = (...names) => {
        const records = names
          .filter((name) => options.attributes && options.attributeFilter.includes(name))
          .map((attributeName) => ({ type: "attributes", target: host, attributeName, addedNodes: [] }));
        if (records.length) callback(records);
      };
      host.removeAttribute("title");
      host.removeAttribute("data-sg-time-formatted");
      deliver("title", "data-sg-time-formatted");
      results.restoredTitle = host.getAttribute("title");
      results.restoredMarker = host.getAttribute("data-sg-time-formatted");
      results.restoredText = time.textContent;

      host.setAttribute("data-utc", "2026-05-14T08:10:13.123456Z");
      deliver("data-utc");
      results.updatedText = time.textContent;
      results.updatedTitle = host.getAttribute("title");
      let writes = 0;
      const setAttribute = host.setAttribute;
      host.setAttribute = (...args) => { writes++; setAttribute(...args); };
      let text = time.textContent;
      Object.defineProperty(time, "textContent", {
        get: () => text,
        set: (value) => { writes++; text = value; },
      });
      deliver("title", "data-sg-time-formatted");
      callback([{ type: "childList", target: host, addedNodes: [] }]);
      results.settledWrites = writes;

      time.textContent = "server UTC";
      host.removeAttribute("data-sg-time-formatted");
      host.setAttribute("data-utc", "invalid");
      deliver("data-utc", "data-sg-time-formatted");
      results.fallbackText = time.textContent;
      results.fallbackMarker = host.getAttribute("data-sg-time-formatted");
    }

    console.log(JSON.stringify(results));
    '''
  end
end
