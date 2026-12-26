// Sigra admin hooks — plain JS (NO import/export so it runs unbundled when
// pasted into the hand-maintained app.js readable tail).
//
// Defines window.SigraAdminHooks = { CmdK, CopyToClipboard, ThemeSwitch,
// TimeSwitch, AuthBrandingPreview }:
//   - CmdK: a fully client-side Cmd-K / Ctrl-K command palette bound to the
//     topbar trigger. Opens an ARIA dialog/listbox with focus trap, scope-aware
//     nav + find-a-user free text. No server round-trips (window.location.assign
//     only).
//   - CopyToClipboard: ONE delegated click handler on `[data-copy]` — copies
//     that element's own attribute payload (never its display text) and shows a
//     single transient sg-toast. Adding a copyable element means adding the
//     attribute, never wiring a handler. Serves the admin id chips and the
//     public demo credential chip alike.
//   - ThemeSwitch: a Light/Dark/System segmented control. Persists an explicit
//     choice in localStorage; System removes the override and follows
//     prefers-color-scheme through CSS.
//   - TimeSwitch: a UTC/Local segmented control. Persists the display
//     preference in localStorage and rewrites every [data-utc] timestamp in the
//     chosen zone, writing the complementary zone into the element's title.
//   - installTimestampFormatter: one client formatter that owns every
//     [data-utc] element on load, on LiveView page-loading stop, and on toggle.
//   - PageLoadingIndicator: listens to LiveView page-loading events and toggles
//     a restrained admin topbar loading rail for route navigation only.
//   - MetricHelp: delegated metric help popovers for hover, keyboard, and touch.
//   - FieldHelp: delegated form-label help tooltips for hover, keyboard, and touch.
//   - AuthBrandingPreview: optimistic local CSS-token updates for auth-branding
//     color previews while LiveView remains the source of truth for validation.
(function () {
  "use strict";

  var THEME_STORAGE_KEY = "sigra.admin.theme";
  var THEMES = ["light", "dark", "system"];
  var TIME_STORAGE_KEY = "sigra.admin.timestamps";
  var PAGE_LOADING_DELAY_MS = 180;
  var PAGE_LOADING_MIN_VISIBLE_MS = 220;
  var PAGE_LOADING_FADE_MS = 160;
  var PAGE_LOADING_MAX_ACTIVE_MS = 10000;
  var PAGE_LOADING_KINDS = {
    initial: true,
    patch: true,
    redirect: true,
  };
  var AUTH_BRANDING_HEX = /^#[0-9a-fA-F]{6}$/;
  // One confirmation surface for every copy: one message on success, one honest
  // message on failure that names a recovery the operator can perform on the
  // element that failed.
  var COPY_SUCCESS_MESSAGE = "Copied to clipboard";
  var COPY_FAILURE_MESSAGE = "Could not copy. Select the text and copy it.";
  var AUTH_BRANDING_COLOR_TOKENS = {
    accent_color: "--sigra-auth-light-accent",
    accent_foreground: "--sigra-auth-light-on-accent",
    background_color: "--sigra-auth-light-bg",
    surface_color: "--sigra-auth-light-surface",
    text_color: "--sigra-auth-light-text",
    muted_color: "--sigra-auth-light-muted",
    border_color: "--sigra-auth-light-border",
    dark_accent_color: "--sigra-auth-dark-accent",
    dark_accent_foreground: "--sigra-auth-dark-on-accent",
    dark_background_color: "--sigra-auth-dark-bg",
    dark_surface_color: "--sigra-auth-dark-surface",
    dark_text_color: "--sigra-auth-dark-text",
    dark_muted_color: "--sigra-auth-dark-muted",
    dark_border_color: "--sigra-auth-dark-border",
  };

  function storedTheme() {
    try {
      var value =
        window.localStorage && window.localStorage.getItem(THEME_STORAGE_KEY);
      return THEMES.indexOf(value) === -1 ? "system" : value;
    } catch (err) {
      return "system";
    }
  }

  function applyTheme(value) {
    var theme = THEMES.indexOf(value) === -1 ? "system" : value;
    if (theme === "system") {
      document.documentElement.removeAttribute("data-sg-admin-theme");
    } else {
      document.documentElement.setAttribute("data-sg-admin-theme", theme);
    }
    document.documentElement.dataset.sgAdminThemePreference = theme;
    document.querySelectorAll(".sg-admin-shell").forEach(function (shell) {
      shell.dataset.themePreference = theme;
      if (theme === "system") {
        shell.removeAttribute("data-theme");
      } else {
        shell.setAttribute("data-theme", theme);
      }
    });
    return theme;
  }

  applyTheme(storedTheme());

  // ---- timestamp display preference (UTC / Local) -------------------------
  // The server always renders the UTC value. This one formatter rewrites the
  // display text in the chosen zone and puts the complementary rendering in
  // the element's `title`. A stored value is only ever `local` or `utc`, so a
  // crafted localStorage string cannot select anything else (T-278-05).
  function storedTimePreference() {
    try {
      var value =
        window.localStorage && window.localStorage.getItem(TIME_STORAGE_KEY);
      return value === "local" ? "local" : "utc";
    } catch (err) {
      return "utc";
    }
  }

  function applyTimePreference(value) {
    var preference = value === "local" ? "local" : "utc";
    document.documentElement.setAttribute(
      "data-sg-admin-time-preference",
      preference,
    );
    return preference;
  }

  function currentTimePreference() {
    return document.documentElement.getAttribute(
      "data-sg-admin-time-preference",
    ) === "local"
      ? "local"
      : "utc";
  }

  function padTwo(value) {
    return value < 10 ? "0" + value : String(value);
  }

  // Deterministic YYYY-MM-DD HH:MM:SS in UTC, no locale punctuation.
  function renderUtc(date) {
    return (
      date.getUTCFullYear() +
      "-" +
      padTwo(date.getUTCMonth() + 1) +
      "-" +
      padTwo(date.getUTCDate()) +
      " " +
      padTwo(date.getUTCHours()) +
      ":" +
      padTwo(date.getUTCMinutes()) +
      ":" +
      padTwo(date.getUTCSeconds())
    );
  }

  // Deterministic YYYY-MM-DD HH:MM:SS in the browser zone, assembled from
  // formatToParts so the shape never picks up locale separators.
  function renderLocal(date) {
    var parts = new Intl.DateTimeFormat("en-US", {
      hourCycle: "h23",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
      second: "2-digit",
    }).formatToParts(date);
    var get = function (type) {
      for (var i = 0; i < parts.length; i += 1) {
        if (parts[i].type === type) return parts[i].value;
      }
      return "";
    };
    return (
      get("year") +
      "-" +
      get("month") +
      "-" +
      get("day") +
      " " +
      get("hour") +
      ":" +
      get("minute") +
      ":" +
      get("second")
    );
  }

  function shortZoneName(date) {
    try {
      var parts = new Intl.DateTimeFormat(undefined, {
        timeZoneName: "short",
      }).formatToParts(date);
      for (var i = 0; i < parts.length; i += 1) {
        if (parts[i].type === "timeZoneName") return parts[i].value;
      }
      return "";
    } catch (err) {
      return "";
    }
  }

  // A per-element failure must degrade to the server's UTC text, never a blank
  // cell, so the marker is set even when the body throws (T-278-07).
  function formatTimestamp(element, preference) {
    try {
      var iso = element.getAttribute("data-utc");
      if (!iso) return;
      var date = new Date(iso);
      if (isNaN(date.getTime())) return;
      var target = element.querySelector("time") || element;
      var local = renderLocal(date);
      var text;
      var title;
      if (preference === "local") {
        text = local;
        title = "UTC: " + renderUtc(date);
      } else {
        var zone = shortZoneName(date);
        text = renderUtc(date);
        title = "Local: " + local + (zone ? " " + zone : "");
      }
      if (element.getAttribute("title") !== title) {
        element.setAttribute("title", title);
      }
      // Compare before writing: a LiveView patch rewrites this text node, and
      // an unconditional write would make the observer re-trigger forever.
      if (target.textContent !== text) target.textContent = text;
    } catch (err) {
      // Leave the server's UTC text in place.
    } finally {
      if (element.getAttribute("data-sg-time-formatted") !== "") {
        element.setAttribute("data-sg-time-formatted", "");
      }
    }
  }

  function formatAllTimestamps(preference) {
    var elements = document.querySelectorAll(
      "[data-utc]:not([data-sg-time-formatted])",
    );
    for (var i = 0; i < elements.length; i += 1) {
      formatTimestamp(elements[i], preference);
    }
  }

  function rewriteAllTimestamps(preference) {
    var elements = document.querySelectorAll("[data-utc]");
    for (var i = 0; i < elements.length; i += 1) {
      formatTimestamp(elements[i], preference);
    }
  }

  function installTimestampFormatter() {
    if (window.__sigraTimestampFormatterInstalled) return;
    window.__sigraTimestampFormatterInstalled = true;

    var run = function () {
      formatAllTimestamps(currentTimePreference());
    };

    if (document.readyState === "complete") {
      run();
    } else {
      document.addEventListener("DOMContentLoaded", run);
    }
    window.addEventListener("phx:page-loading-stop", run);

    var shell = document.querySelector(".sg-admin-shell");
    if (shell && typeof window.MutationObserver === "function") {
      // LiveView can drop timestamp metadata without changing the UTC text.
      // Only write changed values so the observer settles after the repair.
      var observer = new window.MutationObserver(function (mutations) {
        var preference = currentTimePreference();
        var seen = [];
        var format = function (element) {
          if (seen.indexOf(element) !== -1) return;
          seen.push(element);
          formatTimestamp(element, preference);
        };
        for (var i = 0; i < mutations.length; i += 1) {
          var target = mutations[i].target;
          var host =
            target && target.closest ? target.closest("[data-utc]") : null;
          if (host) format(host);
          var added = mutations[i].addedNodes;
          for (var j = 0; j < added.length; j += 1) {
            var node = added[j];
            if (!node || node.nodeType !== 1) continue;
            if (node.matches("[data-utc]")) format(node);
            var nested = node.querySelectorAll("[data-utc]");
            for (var k = 0; k < nested.length; k += 1) format(nested[k]);
          }
        }
      });
      observer.observe(shell, {
        subtree: true,
        childList: true,
        attributes: true,
        attributeFilter: ["data-utc", "title", "data-sg-time-formatted"],
      });
    }
  }

  // ---- shared toast helper (reuses Stage-0 sg-toast classes) --------------
  function ensureToastRegion() {
    var region = document.querySelector(".sg-toast-region");
    if (!region) {
      region = document.createElement("div");
      region.className = "sg-toast-region";
      region.setAttribute("aria-live", "polite");
      document.body.appendChild(region);
    }
    return region;
  }

  function showToast(message) {
    var region = ensureToastRegion();

    // One toast at a time: a second copy within the current toast's lifetime
    // replaces it rather than stacking an identical duplicate.
    var existing = region.querySelectorAll(".sg-toast");
    for (var i = 0; i < existing.length; i += 1) {
      if (existing[i].parentNode) {
        existing[i].parentNode.removeChild(existing[i]);
      }
    }

    var toast = document.createElement("div");
    toast.className = "sg-toast sg-toast--enter";
    toast.setAttribute("role", "status");
    toast.textContent = message;
    region.appendChild(toast);
    window.setTimeout(function () {
      toast.classList.remove("sg-toast--enter");
      toast.classList.add("sg-toast--leave");
      window.setTimeout(function () {
        if (toast.parentNode) {
          toast.parentNode.removeChild(toast);
        }
      }, 240);
    }, 2000);
  }

  var FOCUSABLE =
    'a[href], button:not([disabled]), input, [tabindex]:not([tabindex="-1"])';

  // ---- CmdK hook ----------------------------------------------------------
  var CmdK = {
    mounted: function () {
      var self = this;

      var ds = this.el.dataset;
      this.commands = [
        { label: "Find users", href: ds.usersHref || "/admin/users" },
        { label: "Investigate audit", href: ds.auditHref || "/admin/audit" },
        {
          label: "Review " + (ds.overviewLabel || "Global") + " overview",
          href: ds.overviewHref || "/admin",
        },
      ];
      this.usersHref = ds.usersHref || "/admin/users";

      this.overlay = null;
      this.activeIndex = 0;
      this.filtered = this.commands.slice();

      this._onKeydown = function (event) {
        var key = event.key ? event.key.toLowerCase() : "";
        if ((event.metaKey || event.ctrlKey) && key === "k") {
          event.preventDefault();
          self.toggle();
        }
      };
      document.addEventListener("keydown", this._onKeydown);

      this._onTriggerClick = function () {
        self.open();
      };
      this.el.addEventListener("click", this._onTriggerClick);
    },

    toggle: function () {
      if (this.overlay) {
        this.close();
      } else {
        this.open();
      }
    },

    open: function () {
      if (this.overlay) return;
      var self = this;

      var overlay = document.createElement("div");
      overlay.className = "sg-cmdk sg-cmdk--enter";

      var dialog = document.createElement("div");
      dialog.className = "sg-cmdk__dialog";
      dialog.setAttribute("role", "dialog");
      dialog.setAttribute("aria-modal", "true");
      dialog.setAttribute("aria-label", "Command palette");

      var input = document.createElement("input");
      input.type = "text";
      input.className = "sg-cmdk__input";
      input.setAttribute("aria-label", "Find a user or jump to a page");
      input.setAttribute("placeholder", "Find a user or jump to a page…");

      var list = document.createElement("ul");
      list.className = "sg-cmdk__list";
      list.setAttribute("role", "listbox");

      dialog.appendChild(input);
      dialog.appendChild(list);
      overlay.appendChild(dialog);
      document.body.appendChild(overlay);

      this.overlay = overlay;
      this.dialog = dialog;
      this.input = input;
      this.list = list;
      this.activeIndex = 0;
      this.renderItems("");

      // click on scrim (outside dialog) closes
      this._onOverlayClick = function (event) {
        if (event.target === overlay) {
          self.close();
        }
      };
      overlay.addEventListener("click", this._onOverlayClick);

      // input filtering
      this._onInput = function () {
        self.activeIndex = 0;
        self.renderItems(input.value);
      };
      input.addEventListener("input", this._onInput);

      // keyboard within the open palette
      this._onDialogKeydown = function (event) {
        self.handleKeydown(event);
      };
      dialog.addEventListener("keydown", this._onDialogKeydown);

      input.focus();
    },

    renderItems: function (query) {
      var self = this;
      var q = (query || "").trim().toLowerCase();
      this.filtered = q
        ? this.commands.filter(function (cmd) {
            return cmd.label.toLowerCase().indexOf(q) !== -1;
          })
        : this.commands.slice();

      this.list.innerHTML = "";

      if (this.filtered.length === 0) {
        var empty = document.createElement("li");
        empty.className = "sg-cmdk__empty";
        empty.textContent = q
          ? 'Press Enter to find users matching "' + query.trim() + '"'
          : "No matches";
        this.list.appendChild(empty);
        return;
      }

      if (this.activeIndex >= this.filtered.length) {
        this.activeIndex = this.filtered.length - 1;
      }

      this.filtered.forEach(function (cmd, index) {
        var item = document.createElement("li");
        item.className = "sg-cmdk__item";
        item.setAttribute("role", "option");
        item.textContent = cmd.label;
        var active = index === self.activeIndex;
        item.classList.toggle("is-active", active);
        item.setAttribute("aria-selected", active ? "true" : "false");
        item.addEventListener("click", function () {
          self.navigate(cmd.href);
        });
        self.list.appendChild(item);
      });
    },

    handleKeydown: function (event) {
      var key = event.key;

      if (key === "Escape") {
        event.preventDefault();
        this.close();
        return;
      }

      if (key === "ArrowDown") {
        event.preventDefault();
        if (this.filtered.length) {
          this.activeIndex = (this.activeIndex + 1) % this.filtered.length;
          this.refreshActive();
        }
        return;
      }

      if (key === "ArrowUp") {
        event.preventDefault();
        if (this.filtered.length) {
          this.activeIndex =
            (this.activeIndex - 1 + this.filtered.length) %
            this.filtered.length;
          this.refreshActive();
        }
        return;
      }

      if (key === "Enter") {
        event.preventDefault();
        var text = this.input.value.trim();
        if (this.filtered.length) {
          this.navigate(this.filtered[this.activeIndex].href);
        } else if (text) {
          var sep = this.usersHref.indexOf("?") !== -1 ? "&" : "?";
          this.navigate(this.usersHref + sep + "q=" + encodeURIComponent(text));
        }
        return;
      }

      if (key === "Tab") {
        this.trapFocus(event);
      }
    },

    refreshActive: function () {
      var self = this;
      var items = this.list.querySelectorAll(".sg-cmdk__item");
      items.forEach(function (item, index) {
        var active = index === self.activeIndex;
        item.classList.toggle("is-active", active);
        item.setAttribute("aria-selected", active ? "true" : "false");
      });
    },

    trapFocus: function (event) {
      var focusables = this.dialog.querySelectorAll(FOCUSABLE);
      if (!focusables.length) return;
      var first = focusables[0];
      var last = focusables[focusables.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    },

    navigate: function (href) {
      this.close();
      window.location.assign(href);
    },

    close: function () {
      if (!this.overlay) return;
      this.overlay.removeEventListener("click", this._onOverlayClick);
      if (this.dialog) {
        this.dialog.removeEventListener("keydown", this._onDialogKeydown);
      }
      if (this.input) {
        this.input.removeEventListener("input", this._onInput);
      }
      if (this.overlay.parentNode) {
        this.overlay.parentNode.removeChild(this.overlay);
      }
      this.overlay = null;
      this.dialog = null;
      this.input = null;
      this.list = null;
      if (this.el) {
        this.el.focus();
      }
    },

    destroyed: function () {
      document.removeEventListener("keydown", this._onKeydown);
      if (this.el && this._onTriggerClick) {
        this.el.removeEventListener("click", this._onTriggerClick);
      }
      this.close();
    },

    disconnected: function () {
      this.close();
    },
  };

  // ---- ConfirmDialog hook -------------------------------------------------
  // Provides WAI-ARIA APG "Dialog (Modal)" behavior for the conditionally
  // rendered `.sg-confirm-overlay` / `.sg-confirm-dialog` markup. Attaches via
  // phx-hook="ConfirmDialog" on the :if-gated overlay div. Works generically
  // for both user_show_live (cancel_confirm) and branding_live
  // (cancel_restore_defaults) — never hardcodes a page-specific server event.
  var ConfirmDialog = {
    mounted: function () {
      var self = this;

      // Capture the triggering element BEFORE moving focus so destroyed() can
      // return focus to it after the overlay is removed from the DOM.
      this._trigger = document.activeElement;

      // Prevent background scroll while dialog is open.
      document.body.classList.add("sg-body-scroll-locked");

      // Move focus to the first focusable element inside the dialog (Cancel
      // renders first in both LiveViews so initial focus lands on Cancel, which
      // is correct for a destructive confirm per APG Dialog guidance).
      var dialog = this.el.querySelector(".sg-confirm-dialog");
      if (dialog) {
        var cancelEl = dialog.querySelector("[data-sg-confirm-cancel]");
        if (cancelEl) {
          cancelEl.focus();
        } else {
          var focusables = dialog.querySelectorAll(FOCUSABLE);
          if (focusables.length) {
            focusables[0].focus();
          }
        }
      }

      // Document-level keydown handles Escape + Tab trap.
      this._onKeydown = function (event) {
        var key = event.key;
        try {
          if (key === "Escape") {
            event.preventDefault();
            event.stopImmediatePropagation();
            self._cancel();
            return;
          }
          if (key === "Tab") {
            self._trapFocus(event);
          }
        } catch (err) {
          // never throw from a keydown handler
        }
      };
      document.addEventListener("keydown", this._onKeydown);

      // Optional enhancement: clicking the overlay scrim (outside the
      // dialog panel) dispatches the Cancel click, same as pressing Escape.
      this._onOverlayClick = function (event) {
        try {
          if (event.target === self.el) {
            self._cancel();
          }
        } catch (err) {
          // never throw from a click handler
        }
      };
      this.el.addEventListener("click", this._onOverlayClick);
    },

    // Dispatch a synthetic click on the Cancel button found inside the dialog.
    // This avoids hardcoding page-specific server event names (cancel_confirm
    // vs cancel_restore_defaults) — the existing Cancel button already carries
    // the correct phx-click event name for whichever LiveView this is.
    _cancel: function () {
      var dialog = this.el.querySelector(".sg-confirm-dialog");
      if (!dialog) return;
      var cancelEl = dialog.querySelector("[data-sg-confirm-cancel]");
      if (cancelEl) {
        cancelEl.click();
        return;
      }
      var focusables = dialog.querySelectorAll(FOCUSABLE);
      // Cancel is always the FIRST button in the dialog (both LiveViews render
      // Cancel before the confirm/danger button).
      if (focusables.length) {
        focusables[0].click();
      }
    },

    // Focus-trap boundary logic — keeps Tab / Shift-Tab within the dialog.
    // Duplicated and specialized from CmdK.trapFocus to avoid coupling.
    _trapFocus: function (event) {
      var dialog = this.el.querySelector(".sg-confirm-dialog");
      if (!dialog) return;
      var focusables = dialog.querySelectorAll(FOCUSABLE);
      if (!focusables.length) return;
      var first = focusables[0];
      var last = focusables[focusables.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    },

    destroyed: function () {
      // Remove listeners and body class added in mounted().
      document.removeEventListener("keydown", this._onKeydown);
      if (this._onOverlayClick) {
        this.el.removeEventListener("click", this._onOverlayClick);
      }
      document.body.classList.remove("sg-body-scroll-locked");
      // Return focus to the element that opened the dialog (the trigger button),
      // not to this.el which has already been removed from the DOM.
      // WR-02: guard with document.contains() so we fall back to document.body
      // when the trigger itself has been removed from the DOM (e.g. after a
      // LiveView patch that replaces the triggering element).
      if (this._trigger && document.contains(this._trigger) && this._trigger.focus) {
        this._trigger.focus();
      } else {
        document.body.focus();
      }
    },
  };

  // ---- CopyToClipboard (delegated; no per-LiveView markup) ----------------
  // One listener serves every `[data-copy]` element. The payload is always the
  // clicked element's own attribute — never its display text — so a timestamp
  // copies its ISO-8601 UTC string in either display mode, and the handler reads
  // no ancestor text and makes no network call (T-278-08).
  function installCopyDelegate() {
    if (window.__sigraCopyDelegateInstalled) return;
    window.__sigraCopyDelegateInstalled = true;

    document.addEventListener("click", function (event) {
      var source;

      // A non-element target (text node, document) must never throw (T-278-10).
      try {
        var target = event && event.target;
        source =
          target && typeof target.closest === "function"
            ? target.closest("[data-copy]")
            : null;
      } catch (err) {
        return;
      }

      if (!source) return;

      var payload = (source.getAttribute("data-copy") || "").trim();
      if (!payload) return;

      // Honest failure (T-278-09): an unavailable clipboard or a rejected write
      // says what happened instead of silently pretending the copy worked.
      var clipboard =
        typeof navigator === "undefined" ? null : navigator.clipboard;

      if (!clipboard || typeof clipboard.writeText !== "function") {
        showToast(COPY_FAILURE_MESSAGE);
        return;
      }

      try {
        clipboard.writeText(payload).then(
          function () {
            showToast(COPY_SUCCESS_MESSAGE);
          },
          function () {
            showToast(COPY_FAILURE_MESSAGE);
          },
        );
      } catch (err) {
        showToast(COPY_FAILURE_MESSAGE);
      }
    });
  }

  // ---- Demo password fill (delegated; gesture-fired only) ------------------
  // Fills the real login password field from the dev-only demo hint's "Fill
  // password" button. Delegated (no per-page mount, boots globally on every
  // page including the plain-controller login page) and ONLY acts on a real
  // click — never on DOMContentLoaded/load, so the field is never pre-filled
  // without an explicit user gesture.
  function installDemoPasswordFill() {
    if (window.__sigraDemoPasswordFillInstalled) return;
    window.__sigraDemoPasswordFillInstalled = true;

    document.addEventListener("click", function (event) {
      var target = event.target;
      if (!target || typeof target.closest !== "function") return;
      var trigger = target.closest("[data-demo-fill-password]");
      if (!trigger) return;

      var password = trigger.getAttribute("data-demo-password");
      if (!password) return;

      var input = document.querySelector('input[name="user[password]"], input[name="sudo[password]"]');
      if (!input) return;

      input.value = password;
      input.dispatchEvent(new Event("input", { bubbles: true }));
    });
  }

  // ---- Demo persona switch (delegated; dev-only login band) ----------------
  // Navigates to the prefilled real login for the chosen persona when the
  // dev-only "Switch persona…" dropdown changes. Routes through the REAL login
  // (?demo=<key>) — never a bypass/auto-submit. Delegated + idempotent so it
  // boots once globally alongside the other demo helpers.
  function installDemoPersonaSwitch() {
    if (window.__sigraDemoPersonaSwitchInstalled) return;
    window.__sigraDemoPersonaSwitchInstalled = true;

    document.addEventListener("change", function (event) {
      var sel =
        event.target && event.target.closest
          ? event.target.closest("select[data-demo-persona-switch]")
          : null;
      if (!sel || !sel.value) return;
      window.location.assign("/demo/use/" + encodeURIComponent(sel.value));
    });
  }

  function adminShell() {
    return document.querySelector(".sg-admin-shell");
  }

  // ---- MetricHelp (delegated; hover/focus/touch help for summary metrics) --
  function installMetricHelp() {
    if (window.__sigraMetricHelpInstalled) return;
    window.__sigraMetricHelpInstalled = true;

    function finePointer() {
      return (
        window.matchMedia &&
        window.matchMedia("(hover: hover) and (pointer: fine)").matches
      );
    }

    // Set when Escape dismisses help; suppresses the synthetic mouseover that
    // Chromium dispatches when hiding the panel collapses layout under a
    // stationary cursor (which would otherwise re-open the help). Cleared on a
    // genuine pointer move so real hover-to-reopen still works.
    var escapeDismissedUntil = 0;
    document.addEventListener(
      "mousemove",
      function () {
        escapeDismissedUntil = 0;
      },
      true,
    );

    function rootFrom(target) {
      return target && target.closest
        ? target.closest("[data-sg-metric-help-root]")
        : null;
    }

    function helpFor(root) {
      var id = root && root.getAttribute("aria-describedby");
      return id ? document.getElementById(id) : null;
    }

    function open(root) {
      var help = helpFor(root);
      if (!root || !help) return;
      help.hidden = false;
      root.dataset.helpOpen = "true";
    }

    function close(root) {
      var help = helpFor(root);
      if (!root || !help) return;
      help.hidden = true;
      delete root.dataset.helpOpen;
      delete root.dataset.helpFocusOpenedAt;
    }

    function closeAll(except) {
      document
        .querySelectorAll('[data-sg-metric-help-root][data-help-open="true"]')
        .forEach(function (root) {
          if (root !== except) close(root);
        });
    }

    function closeRootWhenIdle(root) {
      window.setTimeout(function () {
        if (!root || root.contains(document.activeElement)) return;
        close(root);
      }, 0);
    }

    document.addEventListener("click", function (event) {
      var root = rootFrom(event.target);
      if (root) {
        var alreadyOpen = root.dataset.helpOpen === "true";
        var openedByFocusAt = Number(root.dataset.helpFocusOpenedAt || 0);
        var focusJustOpened =
          alreadyOpen &&
          document.activeElement === root &&
          Date.now() - openedByFocusAt < 350;
        delete root.dataset.helpFocusOpenedAt;
        closeAll(root);
        if (alreadyOpen && !focusJustOpened) {
          close(root);
        } else {
          open(root);
        }
        return;
      }

      closeAll(null);
    });

    document.addEventListener("focusin", function (event) {
      var root = rootFrom(event.target);
      if (!root) return;
      closeAll(root);
      open(root);
      root.dataset.helpFocusOpenedAt = String(Date.now());
    });

    document.addEventListener("focusout", function (event) {
      var root = rootFrom(event.target);
      if (root) closeRootWhenIdle(root);
    });

    document.addEventListener("mouseover", function (event) {
      if (!finePointer()) return;
      if (Date.now() < escapeDismissedUntil) return;
      var root = rootFrom(event.target);
      if (!root) return;
      closeAll(root);
      open(root);
    });

    document.addEventListener("mouseout", function (event) {
      if (!finePointer()) return;
      var root = rootFrom(event.target);
      if (!root || root.contains(event.relatedTarget)) return;
      closeRootWhenIdle(root);
    });

    document.addEventListener("keydown", function (event) {
      if (event.key !== "Escape") return;
      escapeDismissedUntil = Date.now() + 400;
      closeAll(null);
    });
  }

  // ---- FieldHelp (delegated; hover/focus/touch help for form labels) -------
  function installFieldHelp() {
    if (window.__sigraFieldHelpInstalled) return;
    window.__sigraFieldHelpInstalled = true;

    function finePointer() {
      return (
        window.matchMedia &&
        window.matchMedia("(hover: hover) and (pointer: fine)").matches
      );
    }

    function rootFrom(target) {
      return target && target.closest
        ? target.closest("[data-sg-field-help-root]")
        : null;
    }

    function triggerFrom(target) {
      return target && target.closest
        ? target.closest("[data-sg-field-help-trigger]")
        : null;
    }

    function triggerFor(root) {
      return root && root.querySelector("[data-sg-field-help-trigger]");
    }

    function helpFor(root) {
      var trigger = triggerFor(root);
      var id = trigger && trigger.getAttribute("aria-controls");
      return id ? document.getElementById(id) : null;
    }

    function open(root) {
      var trigger = triggerFor(root);
      var help = helpFor(root);
      if (!root || !trigger || !help) return;
      help.hidden = false;
      trigger.setAttribute("aria-expanded", "true");
      root.dataset.helpOpen = "true";
    }

    function close(root) {
      var trigger = triggerFor(root);
      var help = helpFor(root);
      if (!root || !trigger || !help) return;
      help.hidden = true;
      trigger.setAttribute("aria-expanded", "false");
      delete root.dataset.helpOpen;
      delete root.dataset.helpFocusOpenedAt;
    }

    function closeAll(except) {
      document
        .querySelectorAll('[data-sg-field-help-root][data-help-open="true"]')
        .forEach(function (root) {
          if (root !== except) close(root);
        });
    }

    function closeRootWhenIdle(root) {
      window.setTimeout(function () {
        if (!root || root.contains(document.activeElement)) return;
        close(root);
      }, 0);
    }

    document.addEventListener("click", function (event) {
      var trigger = triggerFrom(event.target);
      if (trigger) {
        var root = rootFrom(trigger);
        var alreadyOpen = root && root.dataset.helpOpen === "true";
        var openedByFocusAt = Number(
          (root && root.dataset.helpFocusOpenedAt) || 0,
        );
        var focusJustOpened =
          alreadyOpen &&
          document.activeElement === trigger &&
          Date.now() - openedByFocusAt < 350;
        if (root) delete root.dataset.helpFocusOpenedAt;
        closeAll(root);
        if (alreadyOpen && !focusJustOpened) {
          close(root);
        } else {
          open(root);
        }
        return;
      }

      if (!rootFrom(event.target)) closeAll(null);
    });

    document.addEventListener("focusin", function (event) {
      var root = rootFrom(event.target);
      if (!root) return;
      closeAll(root);
      open(root);
      root.dataset.helpFocusOpenedAt = String(Date.now());
    });

    document.addEventListener("focusout", function (event) {
      var root = rootFrom(event.target);
      if (root) closeRootWhenIdle(root);
    });

    document.addEventListener("mouseover", function (event) {
      if (!finePointer()) return;
      var root = rootFrom(event.target);
      if (!root) return;
      closeAll(root);
      open(root);
    });

    document.addEventListener("mouseout", function (event) {
      if (!finePointer()) return;
      var root = rootFrom(event.target);
      if (!root || root.contains(event.relatedTarget)) return;
      closeRootWhenIdle(root);
    });

    document.addEventListener("keydown", function (event) {
      if (event.key !== "Escape") return;
      closeAll(null);
    });
  }

  function pageLoadingKind(event) {
    var detail = (event && event.detail) || {};
    return detail.kind || "redirect";
  }

  function routePageLoadingKind(event) {
    return PAGE_LOADING_KINDS[pageLoadingKind(event)] === true;
  }

  function installPageLoadingIndicator() {
    if (window.__sigraPageLoadingIndicatorInstalled) return;
    window.__sigraPageLoadingIndicatorInstalled = true;

    var activeCount = 0;
    var showTimer = null;
    var hideTimer = null;
    var resetTimer = null;
    var failsafeTimer = null;
    var visibleSince = 0;

    function clearShowTimer() {
      if (showTimer) {
        window.clearTimeout(showTimer);
        showTimer = null;
      }
    }

    function clearHideTimer() {
      if (hideTimer) {
        window.clearTimeout(hideTimer);
        hideTimer = null;
      }
    }

    function clearResetTimer() {
      if (resetTimer) {
        window.clearTimeout(resetTimer);
        resetTimer = null;
      }
    }

    function clearFailsafeTimer() {
      if (failsafeTimer) {
        window.clearTimeout(failsafeTimer);
        failsafeTimer = null;
      }
    }

    function setShellBusy(value) {
      document.querySelectorAll(".sg-admin-shell").forEach(function (shell) {
        if (value) {
          shell.setAttribute("aria-busy", "true");
        } else {
          shell.removeAttribute("aria-busy");
        }
      });
    }

    function clearTimers() {
      clearShowTimer();
      clearHideTimer();
      clearResetTimer();
      clearFailsafeTimer();
    }

    function removeLoadingState() {
      document.documentElement.removeAttribute("data-sg-admin-page-loading");
      setShellBusy(false);
      visibleSince = 0;
    }

    function resetLoadingState() {
      activeCount = 0;
      clearTimers();
      removeLoadingState();
    }

    function completeLoadingState() {
      clearTimers();
      activeCount = 0;
      setShellBusy(false);

      if (
        document.documentElement.getAttribute("data-sg-admin-page-loading") ===
        "true"
      ) {
        document.documentElement.dataset.sgAdminPageLoading = "complete";
        resetTimer = window.setTimeout(
          removeLoadingState,
          PAGE_LOADING_FADE_MS,
        );
      } else {
        removeLoadingState();
      }
    }

    function startFailsafeTimer() {
      clearFailsafeTimer();
      failsafeTimer = window.setTimeout(
        resetLoadingState,
        PAGE_LOADING_MAX_ACTIVE_MS,
      );
    }

    function show() {
      showTimer = null;
      if (activeCount <= 0 || !adminShell()) return;
      visibleSince = Date.now();
      document.documentElement.dataset.sgAdminPageLoading = "true";
      setShellBusy(true);
    }

    function scheduleHide() {
      if (
        !document.documentElement.hasAttribute("data-sg-admin-page-loading")
      ) {
        completeLoadingState();
        return;
      }

      var elapsed = Date.now() - visibleSince;
      var remaining = Math.max(PAGE_LOADING_MIN_VISIBLE_MS - elapsed, 0);
      if (remaining > 0) {
        hideTimer = window.setTimeout(completeLoadingState, remaining);
      } else {
        completeLoadingState();
      }
    }

    window.addEventListener("phx:page-loading-start", function (event) {
      if (pageLoadingKind(event) === "error") {
        resetLoadingState();
        return;
      }
      if (!routePageLoadingKind(event) || !adminShell()) return;

      activeCount += 1;
      clearHideTimer();
      clearResetTimer();
      setShellBusy(true);
      startFailsafeTimer();

      if (
        document.documentElement.getAttribute("data-sg-admin-page-loading") ===
        "complete"
      ) {
        document.documentElement.removeAttribute("data-sg-admin-page-loading");
      }

      if (
        !showTimer &&
        document.documentElement.getAttribute("data-sg-admin-page-loading") !==
          "true"
      ) {
        showTimer = window.setTimeout(show, PAGE_LOADING_DELAY_MS);
      }
    });

    window.addEventListener("phx:page-loading-stop", function (event) {
      if (pageLoadingKind(event) === "error") {
        resetLoadingState();
        return;
      }
      if (!routePageLoadingKind(event)) return;

      activeCount = Math.max(activeCount - 1, 0);
      if (activeCount === 0) {
        scheduleHide();
      }
    });

    window.addEventListener("pagehide", function () {
      resetLoadingState();
    });

    window.addEventListener("pageshow", function (event) {
      if (event.persisted) {
        resetLoadingState();
      }
    });
  }

  // CopyToClipboard is a no-op LiveView hook shell kept only for adopter
  // compatibility: a host's own markup may still name `phx-hook="CopyToClipboard"`.
  // No admin markup registers it — the delegated document listener installed
  // once below is the only copy path.
  var CopyToClipboard = {
    mounted: function () {
      installCopyDelegate();
    },
  };

  function authBrandingColorInput(target) {
    return target && typeof target.closest === "function"
      ? target.closest("[data-sg-auth-branding-color]")
      : null;
  }

  function applyAuthBrandingColor(form, input) {
    var name = input && input.dataset.sgAuthBrandingColor;
    var property = AUTH_BRANDING_COLOR_TOKENS[name];
    var value = String((input && input.value) || "")
      .trim()
      .toLowerCase();
    if (!property || !AUTH_BRANDING_HEX.test(value)) return;

    form
      .querySelectorAll("[data-sg-auth-branding-preview]")
      .forEach(function (preview) {
        preview.style.setProperty(property, value);
      });

    var field = input.closest(".sg-color-field");
    var label =
      field && field.querySelector("[data-sg-auth-branding-color-value]");
    if (label) {
      label.textContent = value;
    }
  }

  function applyAuthBrandingColors(form) {
    form
      .querySelectorAll("[data-sg-auth-branding-color]")
      .forEach(function (input) {
        applyAuthBrandingColor(form, input);
      });
  }

  var AuthBrandingPreview = {
    mounted: function () {
      var self = this;

      this._onInputCapture = function (event) {
        var input = authBrandingColorInput(event.target);
        if (!input || !self.el.contains(input)) return;
        applyAuthBrandingColor(self.el, input);
        event.stopPropagation();
      };
      this._onChange = function (event) {
        var input = authBrandingColorInput(event.target);
        if (!input || !self.el.contains(input)) return;
        applyAuthBrandingColor(self.el, input);
      };

      this.el.addEventListener("input", this._onInputCapture, true);
      this.el.addEventListener("change", this._onChange);
      applyAuthBrandingColors(this.el);
    },

    updated: function () {
      applyAuthBrandingColors(this.el);
    },

    destroyed: function () {
      if (this.el && this._onInputCapture) {
        this.el.removeEventListener("input", this._onInputCapture, true);
      }
      if (this.el && this._onChange) {
        this.el.removeEventListener("change", this._onChange);
      }
    },
  };

  var ThemeSwitch = {
    mounted: function () {
      var self = this;
      this.buttons = Array.prototype.slice.call(
        this.el.querySelectorAll("[data-theme-value]"),
      );
      this._onClick = function (event) {
        var button = event.target.closest("[data-theme-value]");
        if (!button || self.buttons.indexOf(button) === -1) return;
        event.preventDefault();
        self.setTheme(button.dataset.themeValue || "system", true);
      };
      this.el.addEventListener("click", this._onClick);
      this._onKeydown = function (event) {
        self.handleKeydown(event);
      };
      this.el.addEventListener("keydown", this._onKeydown);
      this._onStorage = function (event) {
        if (event.key === THEME_STORAGE_KEY) {
          self.setTheme(storedTheme(), false);
        }
      };
      window.addEventListener("storage", this._onStorage);
      this.setTheme(storedTheme(), false);
    },

    setTheme: function (value, persist) {
      var theme = applyTheme(value);
      if (persist) {
        try {
          if (theme === "system") {
            window.localStorage.removeItem(THEME_STORAGE_KEY);
          } else {
            window.localStorage.setItem(THEME_STORAGE_KEY, theme);
          }
        } catch (err) {}
      }
      this.buttons.forEach(function (button) {
        var selected = button.dataset.themeValue === theme;
        button.setAttribute("aria-checked", selected ? "true" : "false");
        button.setAttribute("tabindex", selected ? "0" : "-1");
        button.classList.toggle("is-active", selected);
      });
    },

    handleKeydown: function (event) {
      var currentIndex = this.buttons.indexOf(document.activeElement);
      if (currentIndex === -1) return;
      var key = event.key;
      var nextIndex = currentIndex;
      if (key === "ArrowRight" || key === "ArrowDown") {
        nextIndex = (currentIndex + 1) % this.buttons.length;
      } else if (key === "ArrowLeft" || key === "ArrowUp") {
        nextIndex =
          (currentIndex - 1 + this.buttons.length) % this.buttons.length;
      } else if (key === "Home") {
        nextIndex = 0;
      } else if (key === "End") {
        nextIndex = this.buttons.length - 1;
      } else if (key === " " || key === "Enter") {
        event.preventDefault();
        this.setTheme(
          document.activeElement.dataset.themeValue || "system",
          true,
        );
        return;
      } else {
        return;
      }
      event.preventDefault();
      var next = this.buttons[nextIndex];
      next.focus();
      this.setTheme(next.dataset.themeValue || "system", true);
    },

    destroyed: function () {
      if (this.el && this._onClick) {
        this.el.removeEventListener("click", this._onClick);
      }
      if (this.el && this._onKeydown) {
        this.el.removeEventListener("keydown", this._onKeydown);
      }
      if (this._onStorage) {
        window.removeEventListener("storage", this._onStorage);
      }
    },
  };

  var TimeSwitch = {
    mounted: function () {
      var self = this;
      this.buttons = Array.prototype.slice.call(
        this.el.querySelectorAll("[data-time-value]"),
      );
      this._onClick = function (event) {
        var button = event.target.closest("[data-time-value]");
        if (!button || self.buttons.indexOf(button) === -1) return;
        event.preventDefault();
        self.setTimePreference(button.dataset.timeValue || "utc", true);
      };
      this.el.addEventListener("click", this._onClick);
      this._onKeydown = function (event) {
        self.handleKeydown(event);
      };
      this.el.addEventListener("keydown", this._onKeydown);
      this._onStorage = function (event) {
        if (event.key === TIME_STORAGE_KEY) {
          self.setTimePreference(storedTimePreference(), false);
        }
      };
      window.addEventListener("storage", this._onStorage);
      this.setTimePreference(storedTimePreference(), false);
    },

    setTimePreference: function (value, persist) {
      var preference = applyTimePreference(value);
      if (persist) {
        try {
          window.localStorage.setItem(TIME_STORAGE_KEY, preference);
        } catch (err) {}
      }
      this.buttons.forEach(function (button) {
        var selected = button.dataset.timeValue === preference;
        button.setAttribute("aria-checked", selected ? "true" : "false");
        button.setAttribute("tabindex", selected ? "0" : "-1");
        button.classList.toggle("is-active", selected);
      });
      rewriteAllTimestamps(preference);
    },

    handleKeydown: function (event) {
      var currentIndex = this.buttons.indexOf(document.activeElement);
      if (currentIndex === -1) return;
      var key = event.key;
      var nextIndex = currentIndex;
      if (key === "ArrowRight" || key === "ArrowDown") {
        nextIndex = (currentIndex + 1) % this.buttons.length;
      } else if (key === "ArrowLeft" || key === "ArrowUp") {
        nextIndex =
          (currentIndex - 1 + this.buttons.length) % this.buttons.length;
      } else if (key === "Home") {
        nextIndex = 0;
      } else if (key === "End") {
        nextIndex = this.buttons.length - 1;
      } else if (key === " " || key === "Enter") {
        event.preventDefault();
        this.setTimePreference(
          document.activeElement.dataset.timeValue || "utc",
          true,
        );
        return;
      } else {
        return;
      }
      event.preventDefault();
      var next = this.buttons[nextIndex];
      next.focus();
      this.setTimePreference(next.dataset.timeValue || "utc", true);
    },

    destroyed: function () {
      if (this.el && this._onClick) {
        this.el.removeEventListener("click", this._onClick);
      }
      if (this.el && this._onKeydown) {
        this.el.removeEventListener("keydown", this._onKeydown);
      }
      if (this._onStorage) {
        window.removeEventListener("storage", this._onStorage);
      }
    },
  };

  installCopyDelegate();
  installTimestampFormatter();
  installDemoPasswordFill();
  installDemoPersonaSwitch();
  installMetricHelp();
  installFieldHelp();
  installPageLoadingIndicator();

  window.SigraAdminHooks = {
    AuthBrandingPreview: AuthBrandingPreview,
    CmdK: CmdK,
    ConfirmDialog: ConfirmDialog,
    CopyToClipboard: CopyToClipboard,
    ThemeSwitch: ThemeSwitch,
    TimeSwitch: TimeSwitch,
  };
})();
