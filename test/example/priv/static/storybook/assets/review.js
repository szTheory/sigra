(() => {
  let picker;

  function sync() {
    const menu = document.getElementById("psb-colormode-dropdown");
    if (!menu?.dataset.psbSelectedMode) return;

    if (!picker) {
      picker = document.createElement("fieldset");
      picker.id = "sigra-storybook-color-mode";
      picker.setAttribute("aria-label", "Color mode");
      picker.innerHTML = `
        <label><input type="radio" name="storybook-color-mode" value="light"><span>Light</span></label>
        <label><input type="radio" name="storybook-color-mode" value="dark"><span>Dark</span></label>
        <label><input type="radio" name="storybook-color-mode" value="system"><span>System</span></label>
      `;
      picker.addEventListener("change", ({ target }) => {
        // Keep Storybook's own persistence, OS listener and iframe updates.
        document.getElementById("psb-colormode-dropdown").dispatchEvent(
          new CustomEvent("psb:set-color-mode", {
            bubbles: true,
            detail: { mode: target.value },
          }),
        );
      });
    }

    if (!picker.isConnected) menu.closest("button").after(picker);

    for (const radio of picker.elements) {
      radio.checked = radio.value === menu.dataset.psbSelectedMode;
    }
  }

  document.addEventListener("DOMContentLoaded", sync, { once: true });
  document.addEventListener("phx:update", sync);
})();

(() => {
  const root = "/storybook";
  let catalog;
  let navigation;
  let renderedLocation;

  function parent(path) {
    return path.slice(0, path.lastIndexOf("/"));
  }

  function storyLink(path, label, theme) {
    const link = document.createElement("a");
    link.textContent = label;
    link.href = `${root}${path}`;
    if (theme) link.search = new URLSearchParams({ theme }).toString();
    link.dataset.phxLink = "patch";
    link.dataset.phxLinkState = "push";
    return link;
  }

  function breadcrumbs(entry, theme) {
    const nav = document.createElement("nav");
    nav.className = "sigra-story-breadcrumb";
    nav.setAttribute("aria-label", "Breadcrumb");
    const list = document.createElement("ol");

    for (let item = entry; item; item = catalog.get(parent(item.path))) {
      const li = document.createElement("li");
      if (item === entry) {
        li.textContent = item.name;
        li.setAttribute("aria-current", "page");
      } else {
        li.append(storyLink(item.path, item.name, theme));
      }
      list.prepend(li);
    }

    nav.append(list);
    return nav;
  }

  function siblingStories(entry, theme) {
    const folder = parent(entry.path);
    const peers = [...catalog.values()]
      .filter((peer) => peer.story && parent(peer.path) === folder)
      .sort((a, b) => (a.index ?? Infinity) - (b.index ?? Infinity) || a.name.localeCompare(b.name));
    if (peers.length < 2) return null;

    const nav = document.createElement("nav");
    nav.className = "sigra-story-peers";
    nav.setAttribute("aria-label", catalog.has(folder) ? `Stories in ${catalog.get(folder).name}` : "Related stories");

    for (const peer of peers) {
      const link = storyLink(peer.path, peer.name, theme);
      if (peer === entry) link.setAttribute("aria-current", "page");
      nav.append(link);
    }

    return nav;
  }

  function variationLinks(entry, anchors) {
    if (anchors.length === 0) return null;

    const nav = document.createElement("nav");
    nav.className = "sigra-story-peers sigra-story-variations";
    nav.setAttribute("aria-label", `Variations of ${entry.name}`);

    for (const anchor of anchors) {
      const link = document.createElement("a");
      link.href = anchor.hash;
      link.textContent = anchor.textContent.trim();
      nav.append(link);
    }

    return nav;
  }

  function sync() {
    const story = document.getElementById("psb-story-live");
    const path = location.pathname.slice(root.length).replace(/\/$/, "");
    const entry = catalog.get(path);
    if (!story || !entry) {
      navigation?.remove();
      return;
    }

    if (path === "/primitives/text_field" && location.hash === "#date") {
      const date = new URL(location.href);
      date.pathname = `${root}/primitives/date_picker`;
      location.replace(date);
      return;
    }

    const theme = new URLSearchParams(location.search).get("theme");
    const variationAnchors = Array.from(story.querySelectorAll('a.psb-variation-anchor-link[href^="#"]'));
    const key = JSON.stringify([entry.path, theme, variationAnchors.map((anchor) => anchor.hash)]);
    if (key !== renderedLocation) {
      navigation?.remove();
      navigation = document.createElement("div");
      navigation.className = "sigra-story-navigation";
      navigation.append(breadcrumbs(entry, theme));
      if (entry.story) {
        const peers = entry.path.startsWith("/primitives/") || variationAnchors.length
          ? variationLinks(entry, variationAnchors)
          : siblingStories(entry, theme);
        if (peers) navigation.append(peers);
      }
      renderedLocation = key;
    }

    if (!navigation.isConnected) story.before(navigation);

    const variations = navigation.querySelectorAll(".sigra-story-variations a");
    const current = location.hash || variations[0]?.hash;
    for (const link of variations) {
      if (link.hash === current) link.setAttribute("aria-current", "location");
      else link.removeAttribute("aria-current");
    }
  }

  async function init() {
    if (!document.getElementById("psb-live-container")) return;

    try {
      const response = await fetch(`${root}/assets/catalog.json`);
      if (!response.ok) return;
      catalog = new Map((await response.json()).map((entry) => [entry.path, entry]));
    } catch {
      return;
    }

    const afterPatch = () => requestAnimationFrame(sync);
    document.addEventListener("phx:update", afterPatch);
    window.addEventListener("popstate", afterPatch);
    window.addEventListener("hashchange", afterPatch);
    sync();
  }

  document.addEventListener("DOMContentLoaded", init, { once: true });
})();

(() => {
  const selector = "iframe[data-tasklane-flow-preview]";
  const sizeObservers = new WeakMap();
  const contentObservers = new WeakMap();
  let visibilityObserver;

  function observeWhenVisible(frame) {
    if (!window.IntersectionObserver || frame.dataset.tasklaneVisibility === "bound") return;

    visibilityObserver ??= new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) sizeToContent(entry.target);
        }
      },
      { rootMargin: "240px 0px" },
    );
    visibilityObserver.observe(frame);
    frame.dataset.tasklaneVisibility = "bound";
  }

  function sizeToContent(frame) {
    let childWindow;
    let content;
    let childDocument;
    try {
      childWindow = frame.contentWindow;
      childDocument = frame.contentDocument;
      content = childDocument?.querySelector(".sg-admin-content");
    } catch {
      return;
    }
    if (!childWindow || !childWindow.ResizeObserver) return;

    if (!content) {
      if (!childDocument?.documentElement || contentObservers.has(frame)) return;

      const observer = new childWindow.MutationObserver(() => {
        if (!childDocument.querySelector(".sg-admin-content")) return;
        observer.disconnect();
        contentObservers.delete(frame);
        sizeToContent(frame);
      });
      observer.observe(childDocument.documentElement, { childList: true, subtree: true });
      contentObservers.set(frame, observer);
      return;
    }

    sizeObservers.get(frame)?.disconnect();
    const fit = () => {
      const contentBottom = content.getBoundingClientRect().bottom + childWindow.scrollY;
      frame.style.height = `${Math.max(480, Math.ceil(contentBottom + 16))}px`;
    };
    fit();

    const observer = new childWindow.ResizeObserver(fit);
    observer.observe(content);
    sizeObservers.set(frame, observer);
  }

  function selectedMode() {
    const mode = document.getElementById("psb-colormode-dropdown")?.dataset.psbSelectedMode;
    return ["light", "dark", "system"].includes(mode) ? mode : "system";
  }

  function setFrameMode(frame, mode) {
    const url = new URL(frame.getAttribute("src"), window.location.href);
    if (!url.pathname.startsWith("/storybook/iframe/")) return;
    if (url.searchParams.get("color_mode") !== mode) {
      url.searchParams.set("color_mode", mode);
      frame.src = url.href;
    }
  }

  function sync() {
    const mode = selectedMode();
    for (const frame of document.querySelectorAll(selector)) {
      if (frame.dataset.tasklaneSizing !== "bound") {
        frame.addEventListener("load", () => sizeToContent(frame));
        frame.dataset.tasklaneSizing = "bound";
      }
      observeWhenVisible(frame);
      setFrameMode(frame, mode);
      if (frame.contentDocument?.querySelector(".sg-admin-content")) sizeToContent(frame);
    }
  }

  let mountObserver;
  function start() {
    sync();
    mountObserver = new MutationObserver(() => {
      sync();
      if (document.querySelector(selector)) mountObserver.disconnect();
    });
    mountObserver.observe(document.documentElement, { childList: true, subtree: true });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start, { once: true });
  } else {
    start();
  }
  document.addEventListener("phx:update", sync);
  document.addEventListener("psb:set-color-mode", (event) => {
    const mode = event.detail?.mode;
    if (!["light", "dark", "system"].includes(mode)) return;
    document.querySelectorAll(selector).forEach((frame) => setFrameMode(frame, mode));
  });
})();

window.addEventListener("load", function () {
  const shell = document.querySelector(".sg-primitive-preview");
  if (!shell) return;

  if (shell.closest(".sg-storybook-dark")) shell.dataset.theme = "dark";
  else if (shell.closest(".sg-storybook-light")) shell.dataset.theme = "light";
  shell.style.background = "var(--sg-color-subtle)";
  shell.style.minHeight = "0";

  const buttonPreview = shell.querySelector("[data-sg-button-preview]");
  const button = buttonPreview?.querySelector("button");
  switch (button && buttonPreview.dataset.sgButtonPreview) {
    case "hover":
      button.style.backgroundColor = "var(--sg-color-brand-fill-hover)";
      button.style.boxShadow = "0 16px 28px -20px var(--sg-color-brand-fill-hover)";
      break;
    case "focus":
      button.style.boxShadow = "var(--sg-focus-ring)";
      break;
    case "pressed":
      button.style.backgroundColor = "var(--sg-color-brand-fill-active)";
      button.style.boxShadow = "0 10px 20px -18px var(--sg-color-brand-fill-active)";
      button.style.transform = "scale(0.96)";
      break;
  }

  shell.addEventListener("submit", (event) => event.preventDefault());
  shell.addEventListener("click", (event) => {
    const link = event.target.closest("a[href]");
    if (!link) return;
    event.preventDefault();
    if (link.matches(".sg-applied-chip__remove")) link.closest(".sg-applied-chip")?.remove();
  });

  const paintCanvas = () => {
    const background = getComputedStyle(shell).backgroundColor;
    document.documentElement.style.backgroundColor = background;
    document.body.style.backgroundColor = background;
    const preview = window.frameElement?.parentElement;
    if (preview?.id.endsWith("-component")) preview.style.backgroundColor = background;
  };
  paintCanvas();
  window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", paintCanvas);
}, { once: true });
