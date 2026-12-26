import { randomUUID } from "node:crypto";
import { readFile } from "node:fs/promises";
import { expect, test, type Locator, type Page, type TestInfo } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";
import { generateSync } from "otplib";

// This suite handles emailed codes and signed URLs. Keep failure artifacts
// off so reporters cannot retain a page state containing a live credential.
test.use({ screenshot: "off", trace: "off", video: "off" });

const GENERIC_REGISTRATION_RESPONSE =
  "If an account can be created for this email, check for any confirmation instructions, then sign in.";
const GENERIC_RESET_RESPONSE =
  "If your email is in our system, you will receive reset instructions shortly.";
const PASSWORD = "CorrectHorseBatteryStaple123!";

async function waitForLiveViewReady(page: Page, context?: string) {
  try {
    await page.locator("[data-phx-session].phx-connected").waitFor({
      state: "attached",
    });
  } catch (error) {
    if (!context) throw error;
    const pageTitle = await page.title().catch(() => "");
    const headingTexts = await page.locator("h1").allTextContents();
    const bodyText = await page.locator("body").innerText().catch(() => "");
    const postgresCategory = bodyText.match(/\bERROR\s+[A-Z0-9]{5}\s+\(([^)]+)\)/i)?.[1];
    const missingRelation = bodyText.match(/\brelation\s+"([^"\n]+)"\s+does not exist/i)?.[1];
    const missingColumn = bodyText.match(/\bcolumn\s+"([^"\n]+)"\s+does not exist/i)?.[1];
    const surface = [pageTitle, headingTexts[0]]
      .filter(Boolean)
      .map((text) => text.replace(/\s+/g, " ").trim())
      .join(" | ")
      .slice(0, 160);
    const databaseDetails = [
      postgresCategory && `database=${postgresCategory}`,
      missingRelation && `relation=${missingRelation}`,
      missingColumn && `column=${missingColumn}`,
    ]
      .filter(Boolean)
      .join(" ");
    const surfaceSummary = [
      surface && `page surface: ${surface}`,
      databaseDetails,
    ]
      .filter(Boolean)
      .join("; ");
    throw new Error(
      `LiveView was not ready at ${new URL(page.url()).pathname} (${context})${surfaceSummary ? `; ${surfaceSummary}` : ""}: ${String(error)}`,
    );
  }
}

async function blockLiveViewEvent(page: Page, eventName: string) {
  let observed = false;
  let resolveObserved!: () => void;
  let resolveRelease!: () => void;
  let held = false;
  const observedEvent = new Promise<void>((resolve) => {
    resolveObserved = resolve;
  });
  const releaseEvent = new Promise<void>((resolve) => {
    resolveRelease = resolve;
  });

  await page.routeWebSocket(
    (url) => url.pathname.endsWith("/live/websocket"),
    (websocket) => {
      const server = websocket.connectToServer();
      websocket.onMessage((message) => {
        const serialized = String(message);
        let isTargetEvent = false;
        try {
          const frame = JSON.parse(serialized) as [unknown, unknown, unknown, unknown, { event?: string }?];
          isTargetEvent = frame[3] === "event" && frame[4]?.event === eventName;
        } catch {
          isTargetEvent = false;
        }

        if (isTargetEvent && !held) {
          held = true;
          observed = true;
          resolveObserved();
          void releaseEvent.then(() => server.send(message));
          return;
        }

        server.send(message);
      });
    },
  );

  return {
    observedEvent,
    wasObserved: () => observed,
    release: () => resolveRelease(),
  };
}

async function expectBodyFeedback(
  locator: ReturnType<Page["getByRole"]>,
  page: Page,
  tone: "success" | "danger",
) {
  const feedbackStyle = await locator.evaluate((element, feedbackTone) => {
    const style = getComputedStyle(element);
    const rootSize = Number.parseFloat(getComputedStyle(document.documentElement).fontSize);
    const token = document.createElement("span");
    token.style.color = `var(--sigra-auth-${feedbackTone === "success" ? "ok" : "risk"})`;
    element.append(token);
    const expectedColor = getComputedStyle(token).color;
    token.remove();
    return {
      fontSize: Number.parseFloat(style.fontSize),
      fontWeight: style.fontWeight,
      lineHeight: Number.parseFloat(style.lineHeight),
      rootSize,
      color: style.color,
      expectedColor,
    };
  }, tone);
  expect(feedbackStyle.fontSize).toBe(feedbackStyle.rootSize);
  expect(feedbackStyle.fontWeight).toBe("400");
  expect(feedbackStyle.lineHeight).toBe(feedbackStyle.rootSize * 1.5);
  expect(feedbackStyle.color).toBe(feedbackStyle.expectedColor);
  await expect(page.locator("main.sigra-auth")).toHaveCSS("background-image", "none");
}

async function assertUniqueIds(page: Page) {
  const duplicates = await page.locator("[id]").evaluateAll((elements) => {
    const seen = new Set<string>();
    const repeated = new Set<string>();
    for (const element of elements) {
      if (seen.has(element.id)) repeated.add(element.id);
      seen.add(element.id);
    }
    return [...repeated].sort();
  });
  expect(duplicates, "generated public auth IDs must be unique").toEqual([]);
}

async function assertNativeLabels(
  page: Page,
  labels: string[],
  formSelector = "#registration_form",
) {
  const form = page.locator(formSelector);
  for (const labelText of labels) {
    const control = form.getByLabel(labelText, { exact: true });
    await expect(control, `one visible control labeled ${labelText}`).toHaveCount(1);
    await expect(control).toBeVisible();
    const association = await form.evaluate((element, expectedText) => {
      const labels = Array.from(element.querySelectorAll("label")).filter(
        (label) => label.textContent?.trim() === expectedText,
      );
      return {
        count: labels.length,
        associated: labels[0]?.control !== null && labels[0]?.control !== undefined,
      };
    }, labelText);
    expect(association, `native label association for ${labelText}`).toEqual({
      count: 1,
      associated: true,
    });
  }
}

async function assertInputReferences(page: Page, formSelector: string) {
  const references = await page.locator(`${formSelector} input`).evaluateAll((inputs) =>
    inputs.flatMap((input) =>
      [input.getAttribute("aria-describedby"), input.getAttribute("aria-errormessage")]
        .filter((value): value is string => Boolean(value))
        .flatMap((value) => value.split(/\s+/)),
    ),
  );

  for (const reference of references) {
    await expect(page.locator(`[id="${reference}"]`), `accessible reference ${reference}`).toHaveCount(1);
  }
}

const RESTORED_SETTINGS_STATE =
  "account restored through the grace-period recovery path";

const SAFE_CONTRAST_TAGS = new Set([
  "a",
  "article",
  "button",
  "div",
  "fieldset",
  "footer",
  "form",
  "h1",
  "h2",
  "h3",
  "header",
  "input",
  "label",
  "legend",
  "li",
  "main",
  "nav",
  "ol",
  "option",
  "p",
  "section",
  "select",
  "small",
  "span",
  "strong",
  "summary",
  "table",
  "tbody",
  "td",
  "textarea",
  "th",
  "thead",
  "tr",
  "ul",
]);

type SafeContrastDiagnostic = {
  target: string;
  foreground: string;
  background: string;
  ratio: number;
};

async function safeStructuralTarget(
  page: Page,
  axeTarget: unknown,
): Promise<string | null> {
  if (
    !Array.isArray(axeTarget) ||
    axeTarget.length !== 1 ||
    typeof axeTarget[0] !== "string" ||
    axeTarget[0].length === 0 ||
    axeTarget[0].length > 512
  ) {
    return null;
  }

  try {
    return await page.evaluate(({ selector, allowedTags }) => {
      let matches: NodeListOf<Element>;
      try {
        matches = document.querySelectorAll(selector);
      } catch {
        return null;
      }
      if (matches.length !== 1) return null;

      const element = matches[0];
      const root = element.closest("main");
      if (!root || !root.contains(element)) return null;

      const path: string[] = [];
      let current: Element | null = element;
      while (current) {
        const tag = current.tagName.toLowerCase();
        if (!allowedTags.includes(tag)) return null;
        const parent = current.parentElement;
        const index = parent ? Array.from(parent.children).indexOf(current) + 1 : 1;
        if (index < 1) return null;
        path.unshift(`${tag}[${index}]`);
        if (current === root) break;
        current = parent;
        if (path.length > 8) return null;
      }

      if (path[0] !== `main[${Array.from(root.parentElement?.children ?? []).indexOf(root) + 1}]`) {
        return null;
      }
      const result = path.join(">");
      return result.length <= 120 ? result : null;
    }, { selector: axeTarget[0], allowedTags: [...SAFE_CONTRAST_TAGS] });
  } catch {
    return null;
  }
}

async function safeContrastDiagnostic(
  page: Page,
  violation: Awaited<ReturnType<AxeBuilder["analyze"]>>["violations"][number],
): Promise<SafeContrastDiagnostic | null> {
  for (const node of violation.nodes) {
    const target = await safeStructuralTarget(page, node.target);
    if (!target) continue;

    const checks = [...node.any, ...node.all, ...node.none];
    for (const check of checks) {
      const data = check.data as Record<string, unknown> | undefined;
      const foreground = data?.fgColor;
      const background = data?.bgColor;
      const ratio = data?.contrastRatio;
      if (
        typeof foreground === "string" &&
        /^#[0-9a-f]{6}$/i.test(foreground) &&
        typeof background === "string" &&
        /^#[0-9a-f]{6}$/i.test(background) &&
        typeof ratio === "number" &&
        Number.isFinite(ratio) &&
        ratio >= 1 &&
        ratio <= 21
      ) {
        return { target, foreground, background, ratio };
      }
    }
  }

  return null;
}

async function assertAuthAxe(page: Page, state: string) {
  let violations: Awaited<ReturnType<AxeBuilder["analyze"]>>["violations"];
  try {
    ({ violations } = await new AxeBuilder({ page })
      .include("main")
      .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
      .analyze());
  } catch {
    throw new Error(`generated public auth ${state} axe scan failed safely`);
  }
  if (violations.length === 0) return;

  if (
    state === RESTORED_SETTINGS_STATE &&
    violations.length === 1 &&
    violations[0].id === "color-contrast" &&
    violations[0].impact === "serious"
  ) {
    const diagnostic = await safeContrastDiagnostic(page, violations[0]);
    if (!diagnostic) {
      throw new Error("generated public auth restored account axe diagnostic unavailable");
    }
    throw new Error(
      `generated public auth ${state} axe violations=1 rule=color-contrast impact=serious contrast=${JSON.stringify(diagnostic)}`,
    );
  }

  throw new Error(`generated public auth ${state} axe violations=${violations.length}`);
}

type AuthStatusContrast = {
  target: "role=status";
  foreground: string;
  background: string;
  ratio: number;
};

async function restoredStatusContrast(page: Page): Promise<AuthStatusContrast> {
  return page.getByRole("status").evaluate((element) => {
    type Color = { r: number; g: number; b: number; a: number };

    const canvas = document.createElement("canvas");
    canvas.width = 1;
    canvas.height = 1;
    const context = canvas.getContext("2d", { willReadFrequently: true });
    if (!context) throw new Error("restored status color could not be measured");

    const parseColor = (value: string): Color => {
      if (!CSS.supports("color", value)) {
        throw new Error("restored status color could not be measured");
      }
      context.clearRect(0, 0, 1, 1);
      context.fillStyle = value;
      context.fillRect(0, 0, 1, 1);
      const [r, g, b, alpha] = context.getImageData(0, 0, 1, 1).data;
      return { r, g, b, a: alpha / 255 };
    };

    const over = (top: Color, bottom: Color): Color => {
      const alpha = top.a + bottom.a * (1 - top.a);
      if (alpha === 0) return { r: 0, g: 0, b: 0, a: 0 };
      return {
        r: (top.r * top.a + bottom.r * bottom.a * (1 - top.a)) / alpha,
        g: (top.g * top.a + bottom.g * bottom.a * (1 - top.a)) / alpha,
        b: (top.b * top.a + bottom.b * bottom.a * (1 - top.a)) / alpha,
        a: alpha,
      };
    };

    const toHex = ({ r, g, b }: Color) =>
      `#${[r, g, b]
        .map((channel) => Math.round(channel).toString(16).padStart(2, "0"))
        .join("")}`;
    const luminance = ({ r, g, b }: Color) => {
      const linear = (channel: number) => {
        const normalized = channel / 255;
        return normalized <= 0.04045
          ? normalized / 12.92
          : ((normalized + 0.055) / 1.055) ** 2.4;
      };
      return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b);
    };

    const foreground = parseColor(getComputedStyle(element).color);
    const ancestors: Element[] = [];
    for (let current: Element | null = element; current; current = current.parentElement) {
      ancestors.push(current);
    }
    let background: Color = { r: 255, g: 255, b: 255, a: 1 };
    for (const ancestor of ancestors.reverse()) {
      background = over(parseColor(getComputedStyle(ancestor).backgroundColor), background);
    }

    const foregroundLuminance = luminance(foreground);
    const backgroundLuminance = luminance(background);
    const [lighter, darker] =
      foregroundLuminance >= backgroundLuminance
        ? [foregroundLuminance, backgroundLuminance]
        : [backgroundLuminance, foregroundLuminance];

    return {
      target: "role=status" as const,
      foreground: toHex(foreground),
      background: toHex(background),
      ratio: Math.round(((lighter + 0.05) / (darker + 0.05)) * 1000) / 1000,
    };
  });
}

test("@axe-diagnostics safe contrast failures report only structural measurements", async ({ page }) => {
  const syntheticEmail = "contrast-regression@example.test";
  const syntheticToken = "contrast-regression-sensitive-token-value";
  await page.setContent(`
    <style>main { color: oklch(0.62 0 0); background: oklch(0.99 0 0); }</style>
    <main><p id="${syntheticToken}" data-session="${syntheticToken}" role="status">${syntheticEmail} ${syntheticToken}</p></main>
  `);

  const measuredLowContrast = await restoredStatusContrast(page);
  if (measuredLowContrast.ratio >= 4.5) {
    throw new Error("synthetic low-contrast page did not produce a failing measured pair");
  }

  let failure: unknown;
  try {
    await assertAuthAxe(page, RESTORED_SETTINGS_STATE);
  } catch (error) {
    failure = error;
  }
  if (!(failure instanceof Error)) {
    throw new Error("synthetic low-contrast page did not fail the axe gate");
  }

  const line = failure.message.split("\n", 1)[0];
  if (line.length >= 300) throw new Error("safe axe diagnostic exceeded its output bound");
  if (
    !line.startsWith(
      `generated public auth ${RESTORED_SETTINGS_STATE} axe violations=1 rule=color-contrast impact=serious contrast=`,
    )
  ) {
    throw new Error("synthetic contrast failure did not produce the expected safe diagnostic");
  }

  let diagnostic: SafeContrastDiagnostic;
  try {
    diagnostic = JSON.parse(line.split("contrast=", 2)[1]) as SafeContrastDiagnostic;
  } catch {
    throw new Error("safe contrast diagnostic was not valid JSON");
  }
  if (
    Object.keys(diagnostic).sort().join(",") !== "background,foreground,ratio,target" ||
    !/^(?:[a-z][a-z0-9-]{0,11}\[\d+\])(?:>(?:[a-z][a-z0-9-]{0,11}\[\d+\])){0,7}$/.test(
      diagnostic.target,
    ) ||
    !/^#[0-9a-f]{6}$/i.test(diagnostic.foreground) ||
    !/^#[0-9a-f]{6}$/i.test(diagnostic.background) ||
    typeof diagnostic.ratio !== "number" ||
    diagnostic.ratio <= 1 ||
    diagnostic.ratio >= 4.5
  ) {
    throw new Error("safe contrast diagnostic omitted its structural target or measured colors");
  }
  if (line.includes(syntheticEmail) || line.includes(syntheticToken)) {
    throw new Error("safe contrast diagnostic exposed synthetic sensitive content");
  }

  await page.setContent(
    '<style>main { color: #111111; background: #ffffff; }</style><main><p role="status">Readable text</p></main>',
  );
  const measuredHighContrast = await restoredStatusContrast(page);
  if (measuredHighContrast.ratio < 4.5) {
    throw new Error("synthetic high-contrast page did not produce a passing measured pair");
  }
  await assertAuthAxe(page, RESTORED_SETTINGS_STATE);
});

async function attachAuthScreenshot(testInfo: TestInfo, page: Page, name: string) {
  if (process.env.SIGRA_GENERATED_AUTH_CAPTURE_SCREENSHOTS !== "1") return;

  await testInfo.attach(name, {
    body: await page.screenshot({ animations: "disabled" }),
    contentType: "image/png",
  });
}

async function assertPublicAuthReflow(
  page: Page,
  formSelector: string,
  nextLabel: string | null,
  firstLabel = "Email",
  nextRole: "label" | "button" = "label",
) {
  await page.setViewportSize({ width: 320, height: 800 });
  await page.locator("html").evaluate((element) => {
    (element as HTMLElement).style.fontSize = "32px";
  });

  const form = page.locator(formSelector);
  const firstControl = form.getByLabel(firstLabel, { exact: true });
  const nextControl = nextLabel
    ? nextRole === "button"
      ? form.getByRole("button", { name: nextLabel })
      : form.getByLabel(nextLabel, { exact: true })
    : form.getByRole("button", { name: /Send reset instructions/ });

  for (const theme of ["light", "dark", "system"] as const) {
    const colorSchemes =
      theme === "system" ? (["light", "dark"] as const) : (["light"] as const);
    for (const colorScheme of colorSchemes) {
      await page.emulateMedia({ colorScheme });
      await page.locator("main.sigra-auth").evaluate((root, value) => {
        root.setAttribute("data-theme", value);
      }, theme);

      await firstControl.focus();
      await page.keyboard.press("Tab");
      await expect(nextControl).toBeFocused();
      const layout = await page.evaluate(() => {
        const root = document.querySelector("main.sigra-auth");
        const panel = root?.querySelector(".sigra-auth__panel");
        const panelRect = panel?.getBoundingClientRect();
        const visibleControls = Array.from(
          root?.querySelectorAll("a, input:not([type='hidden']), button") ?? [],
        )
          .map((control) => {
            const rect = control.getBoundingClientRect();
            const style = getComputedStyle(control);
            return {
              visible:
                rect.width > 0 &&
                rect.height > 0 &&
                style.visibility !== "hidden" &&
                style.display !== "none",
              insideViewport: rect.left >= 0 && rect.right <= window.innerWidth,
              insidePanel:
                panelRect !== undefined &&
                rect.left >= panelRect.left &&
                rect.right <= panelRect.right,
            };
          })
          .filter(({ visible }) => visible);
        const horizontalOverflow = Array.from(root?.querySelectorAll("*") ?? [])
          .map((element) => {
            const rect = element.getBoundingClientRect();
            const style = getComputedStyle(element);
            return {
              tag: element.tagName.toLowerCase(),
              className: typeof element.className === "string" ? element.className : "",
              left: Math.round(rect.left * 10) / 10,
              right: Math.round(rect.right * 10) / 10,
              width: Math.round(rect.width * 10) / 10,
              scrollWidth: element.scrollWidth,
              clientWidth: element.clientWidth,
              whiteSpace: style.whiteSpace,
              text: (element.textContent ?? "").trim().replace(/\s+/g, " ").slice(0, 72),
            };
          })
          .filter(({ left, right }) => left < -0.5 || right > window.innerWidth + 0.5)
          .slice(0, 8);
        const active = document.activeElement;
        const activeStyle = active ? getComputedStyle(active) : null;
        return {
          viewportWidth: window.innerWidth,
          documentWidth: document.documentElement.scrollWidth,
          rootWidth: root?.clientWidth ?? 0,
          rootScrollWidth: root?.scrollWidth ?? 0,
          visibleControls,
          horizontalOverflow,
          focusVisible: Boolean(active?.matches(":focus-visible")),
          focusRingVisible:
            activeStyle !== null &&
            ((Number.parseFloat(activeStyle.outlineWidth) > 0 &&
              activeStyle.outlineStyle !== "none") ||
              activeStyle.boxShadow !== "none"),
          background: root
            ? getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim()
            : "",
        };
      });

      expect(
        layout.documentWidth,
        JSON.stringify({ theme, colorScheme, layout }),
      ).toBeLessThanOrEqual(layout.viewportWidth);
      expect(
        layout.rootScrollWidth,
        JSON.stringify({ theme, colorScheme, layout }),
      ).toBeLessThanOrEqual(layout.rootWidth);
      expect(layout.visibleControls.length).toBeGreaterThan(0);
      expect(
        layout.visibleControls.every(
          ({ insideViewport, insidePanel }) => insideViewport && insidePanel,
        ),
        JSON.stringify({ theme, colorScheme, layout }),
      ).toBe(true);
      expect(layout.focusVisible, JSON.stringify({ theme, colorScheme, layout })).toBe(true);
      expect(layout.focusRingVisible, JSON.stringify({ theme, colorScheme, layout })).toBe(true);
      expect(layout.background, JSON.stringify({ theme, colorScheme, layout })).not.toBe("");
    }
  }

  await page.emulateMedia({ colorScheme: "light" });
  await page.locator("main.sigra-auth").evaluate((root) => {
    root.setAttribute("data-theme", "system");
  });
  const systemLight = await page.locator("main.sigra-auth").evaluate((root) =>
    getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim(),
  );
  await page.emulateMedia({ colorScheme: "dark" });
  const systemDark = await page.locator("main.sigra-auth").evaluate((root) =>
    getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim(),
  );
  expect(
    systemDark,
    "system theme follows the operating system color scheme",
  ).not.toBe(systemLight);
}

async function assertReactivationPresentation(
  page: Page,
  state: string,
  actions: Array<{ role: "button" | "link"; name: string }>,
) {
  await page.setViewportSize({ width: 320, height: 800 });
  await page.locator("html").evaluate((element) => {
    (element as HTMLElement).style.fontSize = "32px";
  });

  const controls = actions.map(({ role, name }) =>
    page.getByRole(role, { name, exact: true }),
  );
  for (const control of controls) await expect(control).toBeVisible();

  for (const theme of ["light", "dark", "system"] as const) {
    const colorSchemes =
      theme === "system" ? (["light", "dark"] as const) : (["light"] as const);
    for (const colorScheme of colorSchemes) {
      await page.emulateMedia({ colorScheme });
      await page.locator("main.sigra-auth").evaluate((root, value) => {
        root.setAttribute("data-theme", value);
      }, theme);

      await controls[0].focus();
      await page.keyboard.press("Tab");
      await page.keyboard.press("Shift+Tab");
      await expect(controls[0]).toBeFocused();
      const layout = await page.evaluate(() => {
        const root = document.querySelector("main.sigra-auth");
        const panel = root?.querySelector(".sigra-auth__panel");
        const panelRect = panel?.getBoundingClientRect();
        const active = document.activeElement;
        const activeStyle = active ? getComputedStyle(active) : null;
        const visibleControls = Array.from(
          root?.querySelectorAll("a, input:not([type='hidden']), button") ?? [],
        )
          .map((control) => {
            const rect = control.getBoundingClientRect();
            const style = getComputedStyle(control);
            return {
              visible:
                rect.width > 0 &&
                rect.height > 0 &&
                style.visibility !== "hidden" &&
                style.display !== "none",
              insideViewport: rect.left >= 0 && rect.right <= window.innerWidth,
              insidePanel:
                panelRect !== undefined &&
                rect.left >= panelRect.left &&
                rect.right <= panelRect.right,
            };
          })
          .filter(({ visible }) => visible);
        return {
          viewportWidth: window.innerWidth,
          documentWidth: document.documentElement.scrollWidth,
          rootWidth: root?.clientWidth ?? 0,
          rootScrollWidth: root?.scrollWidth ?? 0,
          visibleControls,
          focusVisible: Boolean(active?.matches(":focus-visible")),
          focusRingVisible:
            activeStyle !== null &&
            ((Number.parseFloat(activeStyle.outlineWidth) > 0 &&
              activeStyle.outlineStyle !== "none") ||
              activeStyle.boxShadow !== "none"),
          background: root
            ? getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim()
            : "",
        };
      });

      expect(layout.documentWidth, `${state}: ${JSON.stringify(layout)}`).toBeLessThanOrEqual(
        layout.viewportWidth,
      );
      expect(layout.rootScrollWidth, `${state}: ${JSON.stringify(layout)}`).toBeLessThanOrEqual(
        layout.rootWidth,
      );
      expect(layout.visibleControls.length).toBeGreaterThan(0);
      expect(
        layout.visibleControls.every(
          ({ insideViewport, insidePanel }) => insideViewport && insidePanel,
        ),
        `${state}: ${JSON.stringify(layout)}`,
      ).toBe(true);
      expect(layout.focusVisible, `${state}: ${JSON.stringify(layout)}`).toBe(true);
      expect(layout.focusRingVisible, `${state}: ${JSON.stringify(layout)}`).toBe(true);
      expect(layout.background, `${state}: ${JSON.stringify(layout)}`).not.toBe("");
    }
  }

  await page.emulateMedia({ colorScheme: "light" });
  await page.locator("main.sigra-auth").evaluate((root) => {
    root.setAttribute("data-theme", "system");
  });
  const systemLight = await page.locator("main.sigra-auth").evaluate((root) =>
    getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim(),
  );
  await page.emulateMedia({ colorScheme: "dark" });
  const systemDark = await page.locator("main.sigra-auth").evaluate((root) =>
    getComputedStyle(root).getPropertyValue("--sigra-auth-bg").trim(),
  );
  expect(systemDark, `${state}: system theme follows the operating system`).not.toBe(systemLight);
}

async function assertConfirmationMail(page: Page, recipient: string) {
  await expect
    .poll(
      async () =>
        page.evaluate(async (address) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return false;
          const mailbox = (await response.json()) as {
            data: Array<{ to: string[] }>;
          };
          return mailbox.data.some((message) => message.to.includes(address));
        }, recipient),
      {
        message: "generated host delivers confirmation mail to the new account",
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .toBe(true);
}

async function confirmationCredentialFromMailbox(
  page: Page,
  recipient: string,
  kind: "code" | "link",
) {
  let credential: string | null = null;

  await expect
    .poll(
      async () => {
        credential = await page.evaluate(async ({ address, expectedKind }) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return null;

          const mailbox = (await response.json()) as {
            data: Array<{
              sent_at?: string | null;
              to: string[];
              subject?: string | null;
              html_body?: string | null;
              text_body?: string | null;
            }>;
          };
          const messages = mailbox.data
            .filter((entry) => {
              if (!entry.to.includes(address)) return false;
              const content = `${entry.subject ?? ""}\n${entry.html_body ?? ""}\n${entry.text_body ?? ""}`;
              return /confirm|confirmation/i.test(content);
            })
            .sort((left, right) => {
              const leftTime = left.sent_at ? Date.parse(left.sent_at) : 0;
              const rightTime = right.sent_at ? Date.parse(right.sent_at) : 0;
              return rightTime - leftTime;
            });
          const message = messages[0];
          if (!message) return null;

          const parsed = new DOMParser().parseFromString(
            message.html_body ?? "",
            "text/html",
          );
          if (expectedKind === "code") {
            const text = `${parsed.body.textContent ?? ""}\n${message.text_body ?? ""}`;
            return /Your confirmation code:/i.test(text)
              ? text.match(/\b[0-9](?: [0-9]){5}\b/)?.[0] ?? null
              : null;
          }

          const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
            try {
              return new URL((node as HTMLAnchorElement).href, window.location.origin).pathname.startsWith(
                "/users/confirm/",
              );
            } catch {
              return false;
            }
          }) as HTMLAnchorElement | undefined;
          return anchor ? new URL(anchor.href, window.location.origin).href : null;
        }, { address: recipient, expectedKind: kind });

        return credential;
      },
      {
        message: `Waiting for the ${kind} confirmation message addressed to ${recipient}`,
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .not.toBeNull();

  if (!credential) {
    throw new Error(`No ${kind} confirmation credential found for the run-owned recipient`);
  }

  return credential;
}

async function emailChangeCredentialFromMailbox(page: Page, recipient: string) {
  let credential: string | null = null;

  await expect
    .poll(
      async () => {
        credential = await page.evaluate(async (address) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return null;

          const mailbox = (await response.json()) as {
            data: Array<{
              to: string[];
              subject?: string | null;
              html_body?: string | null;
            }>;
          };
          const message = mailbox.data
            .filter(
              (entry) =>
                entry.to.includes(address) &&
                entry.subject === "Confirm your new email address",
            )
            .at(-1);
          if (!message?.html_body) return null;

          const parsed = new DOMParser().parseFromString(message.html_body, "text/html");
          const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
            try {
              return (
                new URL((node as HTMLAnchorElement).href, window.location.origin).pathname ===
                "/users/settings/confirm-email"
              );
            } catch {
              return false;
            }
          }) as HTMLAnchorElement | undefined;

          return anchor ? new URL(anchor.href, window.location.origin).href : null;
        }, recipient);

        return credential !== null;
      },
      {
        message: "the generated host delivers an email-change confirmation to the new address",
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .toBe(true);

  if (!credential) {
    throw new Error("No email-change confirmation link found for the run-owned recipient");
  }

  return credential;
}

async function magicLinksInMailbox(page: Page, recipient: string) {
  return page.evaluate(async (address) => {
    const response = await fetch("/dev/mailbox/json");
    if (!response.ok) return [];

    const mailbox = (await response.json()) as {
      data: Array<{
        to: string[];
        subject?: string | null;
        html_body?: string | null;
      }>;
    };
    return mailbox.data
      .filter((entry) => entry.to.includes(address) && entry.subject?.startsWith("Log in to "))
      .flatMap((entry) => {
        const parsed = new DOMParser().parseFromString(entry.html_body ?? "", "text/html");
        const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
          try {
            return new URL((node as HTMLAnchorElement).href, window.location.origin).pathname.startsWith(
              "/users/log_in/",
            );
          } catch {
            return false;
          }
        }) as HTMLAnchorElement | undefined;

        return anchor ? [new URL(anchor.href, window.location.origin).href] : [];
      });
  }, recipient);
}

async function magicLinkCredentialFromMailbox(
  page: Page,
  recipient: string,
  exclude: string[] = [],
) {
  let credential: string | null = null;

  await expect
    .poll(
      async () => {
        credential = await page.evaluate(async ({ address, excludedURLs }) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return null;

          const mailbox = (await response.json()) as {
            data: Array<{
              sent_at?: string | null;
              to: string[];
              subject?: string | null;
              html_body?: string | null;
            }>;
          };
          const credentials = mailbox.data
            .filter((entry) => entry.to.includes(address) && entry.subject?.startsWith("Log in to "))
            .flatMap((entry) => {
              const parsed = new DOMParser().parseFromString(entry.html_body ?? "", "text/html");
              const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
                try {
                  return new URL(
                    (node as HTMLAnchorElement).href,
                    window.location.origin,
                  ).pathname.startsWith("/users/log_in/");
                } catch {
                  return false;
                }
              }) as HTMLAnchorElement | undefined;

              return anchor ? [new URL(anchor.href, window.location.origin).href] : [];
            });

          return credentials.find((url) => !excludedURLs.includes(url)) ?? null;
        }, { address: recipient, excludedURLs: exclude });

        return credential !== null;
      },
      {
        message: "the generated host delivers a sign-in link to the passwordless fixture",
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .toBe(true);

  if (!credential) {
    throw new Error("No sign-in link was delivered to the run-owned passwordless account");
  }

  return credential;
}

async function sudoEmailLinksInMailbox(page: Page, recipient: string) {
  return page.evaluate(async (address) => {
    const response = await fetch("/dev/mailbox/json");
    if (!response.ok) return [];

    const mailbox = (await response.json()) as {
      data: Array<{
        to: string[];
        subject?: string | null;
        html_body?: string | null;
      }>;
    };
    return mailbox.data
      .filter(
        (entry) =>
          entry.to.includes(address) && entry.subject === "Confirm your account session",
      )
      .flatMap((entry) => {
        const parsed = new DOMParser().parseFromString(entry.html_body ?? "", "text/html");
        const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
          try {
            return new URL(
              (node as HTMLAnchorElement).href,
              window.location.origin,
            ).pathname.startsWith("/users/sudo/confirm/");
          } catch {
            return false;
          }
        }) as HTMLAnchorElement | undefined;

        return anchor ? [new URL(anchor.href, window.location.origin).href] : [];
      });
  }, recipient);
}

async function sudoEmailLinkCredentialFromMailbox(
  page: Page,
  recipient: string,
  exclude: string[] = [],
) {
  let credential: string | null = null;

  await expect
    .poll(
      async () => {
        const credentials = await sudoEmailLinksInMailbox(page, recipient);
        credential = credentials.find((url) => !exclude.includes(url)) ?? null;

        return credential !== null;
      },
      {
        message: "the generated host delivers a session-bound verification link",
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .toBe(true);

  if (!credential) {
    throw new Error("No email verification link was delivered to the run-owned account");
  }

  return credential;
}

async function openMagicLinkForm(page: Page) {
  const form = page.locator("#magic_link_form");
  if (!(await form.isVisible())) {
    const disclosure = page.locator("details.sigra-auth-disclosure").filter({ has: form });
    await expect(disclosure).toHaveCount(1);
    const summary = disclosure.locator(":scope > summary");
    await summary.focus();
    await summary.press("Enter");
    await expect(disclosure).toHaveAttribute("open", "");
  }
  await expect(form).toBeVisible();
  return form;
}

async function assertPasswordlessSettings(page: Page, context: string) {
  await expectAuthRoute(page, /\/users\/settings\/?$/, context);
  await waitForLiveViewReady(page, context);
  const section = page.locator("section#password");
  await expect(section).toBeVisible();
  await expect(section).toContainText("You signed in without a password.");
  await expect(section.locator("form")).toHaveCount(0);
  const verifyEmail = section.getByRole("link", {
    name: "Verify email to set a password",
    exact: true,
  });
  await expect(verifyEmail).toBeVisible();
  return { section, verifyEmail };
}

async function signInWithMagicLink(
  page: Page,
  email: string,
  destination: "settings" | "reactivation" = "settings",
) {
  await page.goto("/users/log_in");
  await expect(page.locator("[data-phx-session]")).toHaveCount(0);
  const previousCredentials = await magicLinksInMailbox(page, email);
  const form = await openMagicLinkForm(page);

  const emailInput = form.getByLabel("Email for sign-in link", { exact: true });
  const submit = form.getByRole("button", { name: "Email me a sign-in link", exact: true });
  await assertNativeLabels(page, ["Email for sign-in link"], "#magic_link_form");
  await emailInput.fill(email);
  await submit.press("Enter");
  await expect(page.getByRole("status")).toContainText("If your email is registered, you will receive a magic link shortly.");

  const credential = await magicLinkCredentialFromMailbox(page, email, previousCredentials);
  await page.goto(credential);
  await expect(page).not.toHaveURL(/\/users\/log_in(?:\?.*)?$/);
  const route =
    destination === "reactivation"
      ? { pattern: /\/users\/reactivation\/?$/, description: "scheduled account reactivation" }
      : { pattern: /\/users\/settings\/?$/, description: "account settings" };
  await page.goto("/users/settings");
  await expectAuthRoute(
    page,
    route.pattern,
    `after passwordless magic-link sign-in to ${route.description}`,
  );
  await waitForLiveViewReady(page, `after passwordless magic-link sign-in to ${route.description}`);
}

async function emailChangeDeliveryCount(page: Page, recipient: string) {
  return page.evaluate(async (address) => {
    const response = await fetch("/dev/mailbox/json");
    if (!response.ok) throw new Error("the local mailbox could not be read");

    const mailbox = (await response.json()) as {
      data: Array<{ to: string[]; subject?: string | null }>;
    };

    return mailbox.data.filter(
      (entry) =>
        entry.to.includes(address) && entry.subject === "Confirm your new email address",
    ).length;
  }, recipient);
}

async function registerConfirmationAccount(page: Page, email: string, enrollPasskey = false) {
  await page.goto("/users/register");
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await waitForLiveViewReady(page);
  }

  const form = page.locator("#registration_form");
  await form.getByLabel("Email", { exact: true }).fill(email);
  await form.getByLabel("Password", { exact: true }).fill(PASSWORD);
  const passkeyEnrollment = form.locator('input[name="user[enroll_passkey]"]');
  if (enrollPasskey) {
    await expect(passkeyEnrollment).toBeVisible();
    await passkeyEnrollment.check();
  }
  await form.getByRole("button", { name: /Create an account/ }).click();
  await expect(page.getByRole("status")).toContainText(GENERIC_REGISTRATION_RESPONSE);
  await assertConfirmationMail(page, email);
}

function watchExternalRequests(page: Page, trustedOrigin: string) {
  const externalOrigins = new Set<string>();
  page.on("request", (request) => {
    try {
      const url = new URL(request.url());
      if ((url.protocol === "http:" || url.protocol === "https:") && url.origin !== trustedOrigin) {
        externalOrigins.add(url.origin);
      }
    } catch {
      // Browser-internal and data URLs are not outbound page requests.
    }
  });
  return externalOrigins;
}

async function revealPasswordLoginForm(page: Page) {
  const form = page.locator("#login_form");
  if (!(await form.isVisible())) {
    const disclosure = page
      .locator("details.sigra-auth-disclosure")
      .filter({ has: form });
    await expectAuthCount(disclosure, 1, "Password login disclosure");
    const summary = disclosure.locator(":scope > summary");
    await summary.focus();
    await summary.press("Enter");
    await expect(disclosure).toHaveAttribute("open", "");
  }

  await expectAuthVisible(form, "Password login form");
  return form;
}

async function signInWithPassword(page: Page, email: string, password: string) {
  await page.goto("/users/log_in");
  await expectAuthCount(
    page.locator("[data-phx-session]"),
    0,
    "Unauthenticated password login surface",
  );

  const form = await revealPasswordLoginForm(page);
  const emailInput = form.getByLabel("Email", { exact: true });
  const passwordInput = form.getByLabel("Password", { exact: true });
  const submit = form.getByRole("button", {
    name: "Sign in with password",
    exact: true,
  });
  await assertNativeLabels(page, ["Email", "Password"], "#login_form");
  await assertUniqueIds(page);

  // Try the visible password action before entering credentials; native
  // validation must leave a clear correction path for either host mode.
  await submit.focus();
  await submit.press("Enter");
  await expect(emailInput).toBeFocused();
  expect(
    await emailInput.evaluate((element: HTMLInputElement) => element.validity.valueMissing),
  ).toBe(true);

  await emailInput.fill(email);
  await passwordInput.fill(password);
  await submit.press("Enter");
  await expectAuthAwayFromRoute(
    page,
    /\/users\/log_in(?:\?.*)?$/,
    "Password sign-in",
  );
}

async function signInToMfaSettings(page: Page, email: string, password: string) {
  await page.goto("/users/settings/mfa");
  await expectAuthRoute(page, /\/users\/log_in(?:\?.*)?$/, "MFA settings requires sign-in");
  const loginForm = await revealPasswordLoginForm(page);
  await loginForm.getByLabel("Email", { exact: true }).fill(email);
  await loginForm.getByLabel("Password", { exact: true }).fill(password);
  await loginForm
    .getByRole("button", { name: "Sign in with password", exact: true })
    .press("Enter");
  await expectAuthAwayFromRoute(
    page,
    /\/users\/log_in(?:\?.*)?$/,
    "MFA settings password sign-in",
  );

  if (new URL(page.url()).pathname !== "/users/settings/mfa") {
    await page.goto("/users/sudo?return_to=%2Fusers%2Fsettings%2Fmfa");
    if (new URL(page.url()).pathname === "/users/sudo") {
      const sudoForm = page.locator('form[action="/users/sudo"]');
      await sudoForm.getByLabel("Password", { exact: true }).fill(password);
      await sudoForm
        .getByRole("button", { name: "Confirm password", exact: true })
        .press("Enter");
    }
  }

  await expectAuthRoute(
    page,
    /\/users\/settings\/mfa(?:#.*)?$/,
    "Password step-up to MFA settings",
  );
  await waitForLiveViewReady(page, "after step-up to MFA settings");
}

async function signOutCurrentSession(page: Page) {
  await page.goto("/users/sessions");
  await waitForLiveViewReady(page, "before revoking the current session");
  const revokeCurrent = page
    .getByRole("button", { name: "Revoke session", exact: true })
    .and(page.locator('button[data-confirm^="This is your current session"]'));
  await expectAuthCount(revokeCurrent, 1, "Current session revocation control");
  page.once("dialog", (dialog) => dialog.accept());
  await revokeCurrent.focus();
  await revokeCurrent.press("Enter");
  await expectAuthRoute(page, /\/users\/log_in\/?$/, "Current session revocation");
}

async function enterBackupCode(page: Page, backupCode: string) {
  const backupMethod = page.getByRole("button", {
    name: "Use a backup code",
    exact: true,
  });
  await expectAuthVisible(backupMethod, "Backup-code method control");
  await backupMethod.focus();
  await backupMethod.press("Enter");

  const backupForm = page.locator("#mfa_backup_form");
  await expectAuthVisible(backupForm, "Backup-code form");
  await assertNativeLabels(page, ["Backup code"], "#mfa_backup_form");
  const backupInput = backupForm.getByLabel("Backup code", { exact: true });
  await backupInput.fill(backupCode);
  const verificationResponse = page.waitForResponse((response) => {
    const request = response.request();
    return request.method() === "POST" && new URL(response.url()).pathname === "/users/mfa";
  });
  await backupForm.getByRole("button", { name: "Verify", exact: true }).press("Enter");
  return (await verificationResponse).status();
}

async function expectAuthAlert(page: Page, expectedText: string, context: string) {
  try {
    await expect(page.getByRole("alert")).toContainText(expectedText);
  } catch {
    throw new Error(`${context}: expected security feedback was not shown in an alert.`);
  }
}

async function expectAuthCount(locator: Locator, expectedCount: number, context: string) {
  try {
    await expect(locator).toHaveCount(expectedCount);
  } catch {
    const observedCount = await locator.count();
    throw new Error(
      `${context}: expected ${expectedCount} matching elements; observed ${observedCount}.`,
    );
  }
}

async function expectAuthVisible(locator: Locator, context: string) {
  try {
    await expect(locator).toBeVisible();
  } catch {
    throw new Error(`${context}: expected visible UI was absent.`);
  }
}

async function expectAuthRoute(page: Page, expectedRoute: RegExp, context: string) {
  try {
    await expect(page).toHaveURL(expectedRoute);
  } catch {
    const currentPath = new URL(page.url()).pathname;
    const alertTexts = await page.getByRole("alert").allTextContents();
    const feedback = alertTexts.map((text) => text.replace(/\s+/g, " ").trim()).find(Boolean);
    const feedbackSummary = feedback ? `; alert: ${feedback.slice(0, 160)}` : "";
    throw new Error(`${context}: current path is ${currentPath}${feedbackSummary}.`);
  }
}

async function expectAuthAwayFromRoute(page: Page, rejectedRoute: RegExp, context: string) {
  try {
    await expect(page).not.toHaveURL(rejectedRoute);
  } catch {
    const currentPath = new URL(page.url()).pathname;
    const alertTexts = await page.getByRole("alert").allTextContents();
    const feedback = alertTexts.map((text) => text.replace(/\s+/g, " ").trim()).find(Boolean);
    const feedbackSummary = feedback ? `; alert: ${feedback.slice(0, 160)}` : "";
    throw new Error(`${context}: current path is ${currentPath}${feedbackSummary}.`);
  }
}

function generateAuthenticatorCode(secret: string) {
  return generateSync({ secret, strategy: "totp", algorithm: "sha1", digits: 6, period: 30 });
}

async function assertConfirmationSuccess(page: Page, outcome: string) {
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await expect(page.getByRole("status")).toContainText("Your email has been confirmed.");
    await assertAuthAxe(page, outcome);
  } else {
    // The controller deliberately redirects to the host's root after setting
    // the confirmation flash. Fresh Phoenix hosts do not render that flash on
    // their scaffold home page, so assert the actual emitted redirect.
    await expect.poll(() => new URL(page.url()).pathname).toBe("/");
    if (await page.locator("main.sigra-auth").count()) {
      await assertAuthAxe(page, outcome);
    }
  }
}

async function assertResetMail(page: Page, recipient: string) {
  await expect
    .poll(
      async () =>
        page.evaluate(async (address) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return false;
          const mailbox = (await response.json()) as {
            data: Array<{ to: string[] }>;
          };
          return mailbox.data.some((message) => message.to.includes(address));
        }, recipient),
      {
        message: "the local generated host delivers reset mail for the known fixture",
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .toBe(true);
}

async function resetCredentialFromMailbox(page: Page, recipient: string) {
  let resetURL: string | null = null;

  await expect
    .poll(
      async () => {
        resetURL = await page.evaluate(async (address) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return null;

          const mailbox = (await response.json()) as {
            data: Array<{
              sent_at?: string | null;
              to: string[];
              subject?: string | null;
              html_body?: string | null;
              text_body?: string | null;
            }>;
          };
          const messages = mailbox.data
            .filter((entry) => {
              if (!entry.to.includes(address)) return false;
              const content = `${entry.subject ?? ""}\n${entry.html_body ?? ""}\n${entry.text_body ?? ""}`;
              return /reset|password/i.test(content);
            })
            .sort((left, right) => {
              const leftTime = left.sent_at ? Date.parse(left.sent_at) : 0;
              const rightTime = right.sent_at ? Date.parse(right.sent_at) : 0;
              return rightTime - leftTime;
            });
          const message = messages[0];
          if (!message) return null;

          const parsed = new DOMParser().parseFromString(
            message.html_body ?? "",
            "text/html",
          );
          const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
            try {
              return new URL((node as HTMLAnchorElement).href, window.location.origin).pathname.startsWith(
                "/users/reset-password/",
              );
            } catch {
              return false;
            }
          }) as HTMLAnchorElement | undefined;
          return anchor ? new URL(anchor.href, window.location.origin).href : null;
        }, recipient);

        return resetURL;
      },
      {
        message: `Waiting for the delivered reset link addressed to ${recipient}`,
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .not.toBeNull();

  if (!resetURL) {
    throw new Error("No password reset link was delivered to the run-owned recipient");
  }

  return resetURL;
}

async function invitationCredentialFromMailbox(page: Page, recipient: string) {
  let invitationURL: string | null = null;

  await expect
    .poll(
      async () => {
        invitationURL = await page.evaluate(async (address) => {
          const response = await fetch("/dev/mailbox/json");
          if (!response.ok) return null;

          const mailbox = (await response.json()) as {
            data: Array<{
              sent_at?: string | null;
              to: string[];
              subject?: string | null;
              html_body?: string | null;
              text_body?: string | null;
            }>;
          };
          const messages = mailbox.data
            .filter((entry) => {
              if (!entry.to.includes(address)) return false;
              const content = `${entry.subject ?? ""}\n${entry.html_body ?? ""}\n${entry.text_body ?? ""}`;
              return /invited to join|accept invitation/i.test(content);
            })
            .sort((left, right) => {
              const leftTime = left.sent_at ? Date.parse(left.sent_at) : 0;
              const rightTime = right.sent_at ? Date.parse(right.sent_at) : 0;
              return rightTime - leftTime;
            });
          const message = messages[0];
          if (!message) return null;

          const parsed = new DOMParser().parseFromString(
            message.html_body ?? "",
            "text/html",
          );
          const anchor = Array.from(parsed.querySelectorAll("a[href]")).find((node) => {
            try {
              return new URL(
                (node as HTMLAnchorElement).href,
                window.location.origin,
              ).pathname.startsWith("/invitations/");
            } catch {
              return false;
            }
          }) as HTMLAnchorElement | undefined;
          return anchor ? new URL(anchor.href, window.location.origin).href : null;
        }, recipient);

        return invitationURL;
      },
      {
        message: `Waiting for the generated invitation delivered to ${recipient}`,
        intervals: [250, 500, 1_000, 2_000],
        timeout: 30_000,
      },
    )
    .not.toBeNull();

  if (!invitationURL) {
    throw new Error("No invitation link was delivered to the run-owned recipient");
  }

  return invitationURL;
}

async function assertInvitationSignupBranch(page: Page, recipient: string) {
  const section = page.locator("#invitation-accept-signup");
  await expect(section).toBeVisible();
  await expect(section).toContainText("Create your account to accept.");
  await expect(section).toContainText("Already have an account for this address?");
  await expect(section).toContainText("After signing in as");

  const form = section.locator("#invitation-signup-form");
  const emailInput = form.getByLabel("Email", { exact: true });
  const passwordInput = form.getByLabel("Password", { exact: true });
  await expect(emailInput).toHaveValue(recipient);
  await expect(emailInput).toHaveAttribute("readonly", "");
  await expect(emailInput).not.toBeDisabled();
  await expect(passwordInput).toBeVisible();
  await assertNativeLabels(page, ["Email", "Password"], "#invitation-signup-form");
  await assertUniqueIds(page);

  const controls = await form.locator("input:not([type='hidden'])").evaluateAll((inputs) =>
    inputs.map((input) => {
      const element = input as HTMLInputElement;
      return {
        type: element.type,
        name: element.name,
        readOnly: element.readOnly,
        disabled: element.disabled,
      };
    }),
  );
  expect(controls).toEqual([
    { type: "email", name: "user[email]", readOnly: true, disabled: false },
    { type: "password", name: "user[password]", readOnly: false, disabled: false },
  ]);
  await expect(form.locator("[name*='consent' i], [name*='marketing' i], [name*='promo' i]")).toHaveCount(0);
  await expect(form.locator("[required]:not([name='user[password]'])")).toHaveCount(0);
  await expect(section.getByRole("link", { name: `Sign in as ${recipient}`, exact: true })).toHaveAttribute(
    "href",
    "/users/log_in",
  );
  return { form, emailInput, passwordInput };
}

async function openResetRequest(page: Page, keyboardActivation: boolean, testInfo: TestInfo) {
  await page.goto("/users/log_in");
  // Login is deliberately emitted as SessionController in both Core modes;
  // only the subsequent reset route is a LiveView in the default install.
  await expect(page.locator("[data-phx-session]")).toHaveCount(0);
  await attachAuthScreenshot(
    testInfo,
    page,
    keyboardActivation ? "known-sign-in-first-visit" : "unknown-sign-in-first-visit",
  );

  const resetLink = page.getByRole("link", {
    name: "Forgot your password?",
    exact: true,
  });
  await expect(resetLink).toHaveCount(1);
  await expect(resetLink).toBeVisible();
  if (keyboardActivation) {
    await resetLink.focus();
    await expect(resetLink).toBeFocused();
    await expect
      .poll(() => resetLink.evaluate((element) => element.matches(":focus-visible")))
      .toBe(true);
    await resetLink.press("Enter");
  } else {
    await resetLink.click();
  }

  await expect(page).toHaveURL(/\/users\/reset-password\/?$/);
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await waitForLiveViewReady(page);
  }

  const form = page.locator("#reset_password_request_form");
  await expect(form).toBeVisible();
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await expect(form).toHaveAttribute("phx-submit", "send_instructions");
  } else {
    await expect(form).toHaveAttribute("method", "post");
    await expect(form).not.toHaveAttribute("phx-submit");
    await expect(page.locator("[data-phx-session]")).toHaveCount(0);
  }
  await assertNativeLabels(page, ["Email"], "#reset_password_request_form");
  await assertUniqueIds(page);
  await attachAuthScreenshot(
    testInfo,
    page,
    keyboardActivation ? "known-reset-request-initial" : "unknown-reset-request-initial",
  );
  return form;
}

async function resetOutcome(page: Page) {
  const status = await page.getByRole("status").innerText();
  return {
    path: new URL(page.url()).pathname,
    status: status.trim().replace(/\s+/g, " "),
  };
}

test("@confirmation the delivered code remains correctable and its explicit link action is private and owner-bound", async ({
  browser,
  page,
}, testInfo) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  if (!baseURL || !runId) {
    throw new Error("the generated confirmation journey requires its run-owned host identity");
  }

  const codeEmail = `confirmation-code-${runId}-${randomUUID()}@example.test`;
  const linkEmail = `confirmation-link-${runId}-${randomUUID()}@example.test`;
  const anonymousContext = await browser.newContext({ baseURL });
  const anonymousPage = await anonymousContext.newPage();
  const otherContext = await browser.newContext({ baseURL });
  const otherPage = await otherContext.newPage();
  const ownerContext = await browser.newContext({ baseURL });
  const ownerPage = await ownerContext.newPage();

  try {
    await registerConfirmationAccount(page, codeEmail);
    await signInWithPassword(page, codeEmail, PASSWORD);
    const emailedCode = await confirmationCredentialFromMailbox(page, codeEmail, "code");
    if (!/^[0-9](?: [0-9]){5}$/.test(emailedCode)) {
      throw new Error("the confirmation email did not contain a grouped six-digit code");
    }

    await page.goto("/users/confirm");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(page);
    }
    const codeForm = page.locator("#confirmation_form");
    const codeInput = codeForm.getByRole("textbox", { name: "Confirmation code" });
    const confirmCode = codeForm.getByRole("button", { name: "Confirm email" });
    await expect(codeInput).toBeVisible();
    await assertNativeLabels(page, ["Confirmation code"], "#confirmation_form");

    const wrongCode = `${emailedCode[0] === "0" ? "1" : "0"}${emailedCode.slice(1)}`;
    await codeInput.fill(wrongCode);
    await confirmCode.click();
    const codeError = page.getByRole("alert");
    await expect(codeError).toContainText("Invalid confirmation code. Please try again.");
    await expect(codeInput).toHaveAttribute("aria-invalid", "true");
    const describedBy = await codeInput.getAttribute("aria-describedby");
    expect(describedBy).toBeTruthy();
    await expect(page.locator(`#${describedBy}`)).toContainText("Invalid confirmation code.");
    await assertAuthAxe(page, "rejected confirmation code");
    await assertPublicAuthReflow(
      page,
      "#confirmation_form",
      "Confirm email",
      "Confirmation code",
      "button",
    );

    await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
    await page.evaluate((value) => navigator.clipboard.writeText(value), emailedCode);
    await codeInput.fill("");
    await codeInput.click();
    await codeInput.press("ControlOrMeta+V");
    if ((await codeInput.inputValue()) !== emailedCode) {
      throw new Error("pasting the delivered confirmation code did not populate the expected value");
    }
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(page);
      if ((await codeInput.inputValue()) !== emailedCode) {
        throw new Error("the LiveView update changed the pasted confirmation code");
      }
    }
    await confirmCode.click();
    await assertConfirmationSuccess(page, "confirmed email code success");

    const expectsPasskeyRedirect =
      process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live" &&
      process.env.SIGRA_GENERATED_AUTH_PASSKEYS === "on";
    await registerConfirmationAccount(ownerPage, linkEmail, expectsPasskeyRedirect);
    await signInWithPassword(ownerPage, linkEmail, PASSWORD);
    const confirmationURL = await confirmationCredentialFromMailbox(ownerPage, linkEmail, "link");
    const generatedEndpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
    if (!generatedEndpointURL) {
      throw new Error("the generated confirmation journey requires its emitted endpoint URL");
    }
    const trustedOrigin = new URL(generatedEndpointURL).origin;
    expect(new URL(confirmationURL).origin).toBe(trustedOrigin);
    expect(new URL(confirmationURL).port).toBe(new URL(baseURL).port);
    expect(new URL(confirmationURL).searchParams.get("enroll_passkey")).toBe(
      expectsPasskeyRedirect ? "1" : null,
    );

    const anonymousExternal = watchExternalRequests(anonymousPage, trustedOrigin);
    const anonymousResponse = await anonymousPage.goto(confirmationURL);
    expect(anonymousResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(anonymousPage);
    }
    const anonymousRouteState = await anonymousPage.evaluate(() => {
      const pathname = window.location.pathname;
      return {
        path: /^\/users\/confirm\/[^/]+$/.test(pathname)
          ? "/users/confirm/:token"
          : pathname,
        connected: Boolean(document.querySelector("[data-phx-session].phx-connected")),
        heading: document.querySelector("main.sigra-auth h1")?.textContent?.trim() ?? "",
      };
    });
    const expectedAnonymousHeading =
      process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live"
        ? "Sign in required"
        : "Sign in to confirm your email";
    expect(
      anonymousRouteState,
      "anonymous token navigation should retain the token route and render recovery after LiveView connects",
    ).toEqual({
      path: "/users/confirm/:token",
      connected: process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live",
      heading: expectedAnonymousHeading,
    });
    await expect(anonymousPage.getByText(/Please sign in to confirm your email\./)).toBeVisible();
    await expect(anonymousPage.getByRole("link", { name: "Sign in", exact: true })).toHaveAttribute(
      "href",
      "/users/log_in",
    );
    await expect(anonymousPage.locator("#confirmation_link_form")).toHaveCount(0);
    await assertAuthAxe(anonymousPage, "anonymous confirmation-link recovery");
    expect([...anonymousExternal]).toEqual([]);

    await signInWithPassword(otherPage, codeEmail, PASSWORD);
    const otherExternal = watchExternalRequests(otherPage, trustedOrigin);
    const otherResponse = await otherPage.goto(confirmationURL);
    expect(otherResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(otherPage);
    }
    const mismatchForm = otherPage.locator("#confirmation_link_form");
    await mismatchForm.getByRole("button", { name: "Confirm email" }).click();
    await expect(
      otherPage.getByText(
        "Sign in as the account that received this email, then reopen the original confirmation email.",
        { exact: true },
      ),
    ).toBeVisible();
    await expect(otherPage.getByRole("button", { name: "Confirm email" })).toHaveCount(0);
    if (expectsPasskeyRedirect) {
      await expect(otherPage).toHaveURL(/\/users\/confirm\/[^/?#]+\?enroll_passkey=1$/);
    }
    await expect(otherPage).not.toHaveURL(/\/users\/sudo(?:[/?#]|$)/);
    await assertAuthAxe(otherPage, "mismatched confirmation-link recovery");
    expect([...otherExternal]).toEqual([]);

    const ownerExternal = watchExternalRequests(ownerPage, trustedOrigin);
    const ownerResponse = await ownerPage.goto(confirmationURL);
    expect(ownerResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(ownerPage);
    }
    const linkForm = ownerPage.locator("#confirmation_link_form");
    await expect(linkForm.getByRole("button", { name: "Confirm email" })).toBeVisible();
    await linkForm.getByRole("button", { name: "Confirm email" }).click();
    if (
      process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live" &&
      process.env.SIGRA_GENERATED_AUTH_PASSKEYS === "on"
    ) {
      await expect(ownerPage).toHaveURL(/\/users\/sudo\?return_to=/);
      const sudoURL = new URL(ownerPage.url());
      expect(sudoURL.pathname).toBe("/users/sudo");
      expect(sudoURL.searchParams.get("return_to")).toBe(
        "/users/settings/mfa?bootstrap_passkey=1#passkeys",
      );
    } else {
      await assertConfirmationSuccess(ownerPage, "explicit confirmation-link success");
    }

    const replayURL = new URL(confirmationURL);
    replayURL.searchParams.set("replay", "1");
    const replayResponse = await ownerPage.goto(replayURL.href);
    expect(replayResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(ownerPage);
    }
    const replayForm = ownerPage.locator("#confirmation_link_form");
    if (await replayForm.count()) {
      await replayForm.getByRole("button", { name: "Confirm email" }).click();
    }
    await expect(ownerPage.locator("#confirmation_link_form")).toHaveCount(0);
    await expect(ownerPage.locator("main.sigra-auth")).toContainText(
      /already confirmed|invalid|expired|already used/i,
    );
    await assertAuthAxe(ownerPage, "used confirmation-link recovery");
    expect([...ownerExternal]).toEqual([]);

    await attachAuthScreenshot(testInfo, ownerPage, "confirmation-link-success");
  } finally {
    await anonymousContext.close();
    await otherContext.close();
    await ownerContext.close();
  }
});

test("@registration first-time visitor recovers from a rejected submission and receives confirmation instructions", async ({
  page,
}, testInfo) => {
  const email = `public-auth-${randomUUID()}@example.test`;
  const pendingSubmission =
    process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live"
      ? await blockLiveViewEvent(page, "save")
      : undefined;

  // Rehearse the first visible action with untouched sign-in fields.
  await page.goto("/users/log_in");
  await attachAuthScreenshot(testInfo, page, "sign-in-first-visit");
  const createAccount = page.getByRole("link", {
    name: "Create an account",
    exact: true,
  });
  await expect(createAccount).toBeVisible();
  await createAccount.click();
  await expect(page).toHaveURL(/\/users\/register(?:\?.*)?$/);
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await waitForLiveViewReady(page);
  }

  const form = page.locator("#registration_form");
  await expect(form).toBeVisible();
  await attachAuthScreenshot(testInfo, page, "registration-initial");
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await expect(form).toHaveAttribute("phx-submit", "save");
  } else {
    await expect(form).toHaveAttribute("method", "post");
    await expect(form).not.toHaveAttribute("phx-submit");
    await expect(page.locator("[data-phx-session]")).toHaveCount(0);
  }
  const emailInput = form.getByLabel("Email", { exact: true });
  const passwordInput = form.getByLabel("Password", { exact: true });
  const submit = form.getByRole("button", {
    name: /Create an account/,
  });
  const enrollPasskey = form.locator('input[name="user[enroll_passkey]"]');
  if (process.env.SIGRA_GENERATED_AUTH_PASSKEYS === "on") {
    await expect(enrollPasskey).toHaveCount(1);
    await expect(enrollPasskey).toBeVisible();
    const association = await enrollPasskey.evaluate((element) => {
      const input = element as HTMLInputElement;
      return {
        labelCount: input.labels?.length ?? 0,
        nativeAssociation: input.labels?.[0]?.control === input,
        labelText: input.labels?.[0]?.textContent?.trim() ?? "",
      };
    });
    expect(association.labelCount).toBe(1);
    expect(association.nativeAssociation).toBe(true);
    expect(association.labelText).toContain(
      "Add a passkey after creating your account",
    );
  } else {
    await expect(enrollPasskey).toHaveCount(0);
  }
  await assertNativeLabels(page, ["Email", "Password"]);
  await assertUniqueIds(page);

  // Keyboard submit on untouched fields must leave the visitor at the first
  // required field with native browser correction available.
  await submit.focus();
  await submit.press("Enter");
  await expect(emailInput).toBeFocused();
  await expect(emailInput).toHaveAttribute("required", "");
  expect(
    await emailInput.evaluate((element: HTMLInputElement) => element.validity.valueMissing),
  ).toBe(true);

  await emailInput.fill(email);
  await passwordInput.fill("short");
  await submit.click();
  if (pendingSubmission) {
    await pendingSubmission.observedEvent;
    const pendingButton = form.getByRole("button", {
      name: "Creating account...",
    });
    try {
      await expect(pendingButton).toBeDisabled();
      await expect(pendingButton).toHaveText("Creating account...");
    } finally {
      pendingSubmission.release();
    }
  }
  await expect(page.getByRole("alert")).toHaveText(
    "We couldn't create your account. Check the highlighted fields and try again.",
  );
  await expectBodyFeedback(page.getByRole("alert"), page, "danger");
  await attachAuthScreenshot(testInfo, page, "registration-rejection");
  await expect(passwordInput).toBeVisible();
  await assertNativeLabels(page, ["Email", "Password"]);
  await assertUniqueIds(page);
  await assertAuthAxe(page, "rejected registration");
  await assertPublicAuthReflow(page, "#registration_form", "Password");

  await passwordInput.fill(PASSWORD);
  await submit.click();
  await expect(page.getByRole("status")).toContainText(
    GENERIC_REGISTRATION_RESPONSE,
  );
  await expectBodyFeedback(page.getByRole("status"), page, "success");
  await attachAuthScreenshot(testInfo, page, "registration-acknowledgement");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "registration acknowledgement");
  await assertConfirmationMail(page, email);

  // A duplicate address follows the same generic acknowledgement path.
  await page.goto("/users/register");
  if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
    await waitForLiveViewReady(page);
  }
  const duplicateForm = page.locator("#registration_form");
  await duplicateForm.getByLabel("Email", { exact: true }).fill(email);
  await duplicateForm.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await duplicateForm.getByRole("button", { name: /Create an account/ }).click();
  await expect(page.getByRole("status")).toContainText(
    GENERIC_REGISTRATION_RESPONSE,
  );
  await assertUniqueIds(page);
  await assertAuthAxe(page, "duplicate registration acknowledgement");
});

test("@reset visitor recovers from invalid email and receives equivalent local-delivery acknowledgement", async ({
  browser,
}, testInfo) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const knownEmail = process.env.SIGRA_GENERATED_AUTH_EMAIL;
  if (!baseURL || !knownEmail) {
    throw new Error("the generated reset journey requires its run-owned host and fixture email");
  }
  const knownContext = await browser.newContext({ baseURL });
  const unknownContext = await browser.newContext({ baseURL });
  const knownPage = await knownContext.newPage();
  const unknownPage = await unknownContext.newPage();
  const pendingSubmission =
    process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live"
      ? await blockLiveViewEvent(knownPage, "send_instructions")
      : undefined;
  const unknownEmail = `unknown-${randomUUID()}@example.test`;

  try {
    const knownForm = await openResetRequest(knownPage, true, testInfo);
    const knownEmailInput = knownForm.getByLabel("Email", { exact: true });
    const knownSubmit = knownForm.getByRole("button", {
      name: /Send reset instructions/,
    });

    await knownSubmit.focus();
    await knownSubmit.press("Enter");
    await expect(knownEmailInput).toBeFocused();
    expect(
      await knownEmailInput.evaluate((element: HTMLInputElement) => element.validity.valueMissing),
    ).toBe(true);

    await knownEmailInput.fill("missing-at-sign");
    await knownSubmit.click();
    await expect(knownEmailInput).toBeFocused();
    expect(
      await knownEmailInput.evaluate((element: HTMLInputElement) => element.validity.typeMismatch),
    ).toBe(true);
    await assertNativeLabels(knownPage, ["Email"], "#reset_password_request_form");
    await assertUniqueIds(knownPage);
    await assertAuthAxe(knownPage, "malformed reset address");
    await assertPublicAuthReflow(knownPage, "#reset_password_request_form", null);

    const unknownForm = await openResetRequest(unknownPage, false, testInfo);
    const unknownEmailInput = unknownForm.getByLabel("Email", { exact: true });
    const unknownSubmit = unknownForm.getByRole("button", {
      name: /Send reset instructions/,
    });

    await knownEmailInput.fill(knownEmail);
    await knownSubmit.click();
    if (pendingSubmission) {
      await pendingSubmission.observedEvent;
      const pendingButton = knownForm.getByRole("button", {
        name: "Sending...",
      });
      try {
        await expect(pendingButton).toBeDisabled();
        await expect(pendingButton).toHaveText("Sending...");
      } finally {
        pendingSubmission.release();
      }
    }
    await expect(knownPage).toHaveURL(/\/users\/log_in\/?$/);
    await expect(knownPage.getByRole("status")).toContainText(GENERIC_RESET_RESPONSE);
    await expectBodyFeedback(knownPage.getByRole("status"), knownPage, "success");
    await assertUniqueIds(knownPage);
    await assertAuthAxe(knownPage, "known-address reset acknowledgement");

    await unknownEmailInput.fill(unknownEmail);
    await unknownSubmit.click();
    await expect(unknownPage).toHaveURL(/\/users\/log_in\/?$/);
    await expect(unknownPage.getByRole("status")).toContainText(GENERIC_RESET_RESPONSE);
    await assertUniqueIds(unknownPage);
    await assertAuthAxe(unknownPage, "unknown-address reset acknowledgement");

    expect(await resetOutcome(knownPage)).toEqual({
      path: "/users/log_in",
      status: GENERIC_RESET_RESPONSE,
    });
    expect(await resetOutcome(unknownPage)).toEqual(await resetOutcome(knownPage));
    await assertResetMail(knownPage, knownEmail);
  } finally {
    await knownContext.close();
    await unknownContext.close();
  }
});

test("@settings-email signed-in user confirms a pending email change through host mail", async ({
  browser,
  page,
}) => {
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const email = process.env.SIGRA_GENERATED_AUTH_SETTINGS_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD;
  if (!runId || !email || !password) {
    throw new Error("the generated email-settings journey requires its run-owned confirmed fixture");
  }

  const newEmail = `settings-${runId}@example.test`;

  // Begin with the protected route so the ordinary sign-in path returns to settings.
  await page.goto("/users/settings");
  await expect(page).toHaveURL(/\/users\/log_in\/?$/);
  const loginForm = await revealPasswordLoginForm(page);
  await loginForm.getByLabel("Email", { exact: true }).fill(email);
  await loginForm.getByLabel("Password", { exact: true }).fill(password);
  await loginForm
    .getByRole("button", { name: "Sign in with password", exact: true })
    .press("Enter");
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await waitForLiveViewReady(page, "after sign-in to account settings");
  await expect(page.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "signed-in account settings");

  const securityLink = page.getByRole("link", { name: "Security settings", exact: true });
  const sessionsLink = page.getByRole("link", { name: "Active sessions", exact: true });
  await expect(securityLink).toHaveAttribute("href", "/users/settings/mfa");
  await expect(sessionsLink).toHaveAttribute("href", "/users/sessions");
  await sessionsLink.focus();
  await expect(sessionsLink).toBeFocused();
  await sessionsLink.press("Enter");
  await expect(page).toHaveURL(/\/users\/sessions\/?$/);
  await waitForLiveViewReady(page, "after keyboard navigation to active sessions");
  await expect(page.getByRole("heading", { name: "Active Sessions", exact: true })).toBeVisible();
  await page.goto("/users/settings");
  await waitForLiveViewReady(page, "after returning to account settings");

  const emailSection = page.locator("section#email");
  const emailForm = emailSection.locator("form");
  const newEmailInput = emailForm.getByLabel("New email", { exact: true });
  const updateEmail = emailForm.getByRole("button", { name: "Update email", exact: true });
  await assertNativeLabels(page, ["New email"], "section#email form");
  await updateEmail.focus();
  await updateEmail.press("Enter");
  await expect(newEmailInput).toBeFocused();
  expect(await newEmailInput.evaluate((input: HTMLInputElement) => input.validity.valueMissing)).toBe(true);

  await newEmailInput.fill("not-an-email");
  await updateEmail.press("Enter");
  await expect(newEmailInput).toBeFocused();
  expect(await newEmailInput.evaluate((input: HTMLInputElement) => input.validity.typeMismatch)).toBe(true);
  await assertInputReferences(page, "section#email form");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "correctable email change address");

  await newEmailInput.fill(newEmail);
  await updateEmail.press("Enter");
  await expect(page.getByRole("status")).toContainText("We sent a confirmation link to");
  await expect(emailSection).toContainText(`Current email: ${email}`);
  await expect(emailSection).toContainText(`Changing to: ${newEmail}`);
  await expect(emailSection).toContainText("awaiting confirmation");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "pending email change");

  const confirmationURL = await emailChangeCredentialFromMailbox(page, newEmail);
  const confirmationURLValue = new URL(confirmationURL);
  expect(confirmationURLValue.pathname).toBe("/users/settings/confirm-email");
  await page.goto(confirmationURL);
  await expect(page.getByRole("status")).toContainText("Your email has been updated.");

  const verifiedContext = await browser.newContext();
  const verifiedPage = await verifiedContext.newPage();
  try {
    await signInWithPassword(verifiedPage, newEmail, password);
    await verifiedPage.goto("/users/settings");
    await waitForLiveViewReady(verifiedPage, "after signing in with the confirmed email");
    const verifiedEmailSection = verifiedPage.locator("section#email");
    await expect(verifiedEmailSection).toContainText(`Current email: ${newEmail}`);
    await expect(verifiedEmailSection).not.toContainText("awaiting confirmation");
    await assertUniqueIds(verifiedPage);
    await assertAuthAxe(verifiedPage, "confirmed email change");
  } finally {
    await verifiedContext.close();
  }
});

test("@settings-mfa signed-in user enrolls MFA and recovers with a one-time backup code", async ({
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_SETTINGS_MFA_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD;
  if (!email || !password) {
    throw new Error("the generated MFA journey requires its run-owned confirmed fixture");
  }

  await signInToMfaSettings(page, email, password);
  await expectAuthVisible(
    page.getByRole("heading", { name: "Two-Factor Authentication", exact: true }),
    "MFA settings heading",
  );
  await expectAuthCount(
    page.getByRole("heading", { name: "Passkeys", exact: true }),
    0,
    "Passkeys heading with passkeys disabled",
  );
  await expectAuthCount(
    page.getByRole("button", { name: "Add passkey", exact: true }),
    0,
    "Passkey action with passkeys disabled",
  );
  await assertUniqueIds(page);
  await assertAuthAxe(page, "MFA enrollment start");

  const setup = page.getByRole("button", {
    name: "Set up two-factor authentication",
    exact: true,
  });
  await setup.focus();
  await setup.press("Enter");

  const secret = (await page.getByTestId("mfa-totp-secret").innerText()).trim();
  const enrollmentForm = page.locator("#mfa_enroll_form");
  const enrollmentCode = enrollmentForm.getByRole("textbox", {
    name: "6-digit verification code",
    exact: true,
  });
  await expectAuthVisible(enrollmentCode, "MFA enrollment code field");
  await expect(enrollmentCode).toBeFocused();
  await expect(enrollmentCode).toHaveAttribute("required", "");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "MFA enrollment code entry");

  const rejectedCode = generateAuthenticatorCode(secret) === "000000" ? "000001" : "000000";
  await enrollmentCode.fill(rejectedCode);
  await expectAuthAlert(
    page,
    "Invalid verification code. Please try again.",
    "Rejected MFA enrollment code",
  );
  await expect(enrollmentCode).toBeFocused();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "rejected MFA enrollment code");

  await enrollmentCode.fill(generateAuthenticatorCode(secret));
  const backupCodes = page.locator(".sigra-auth-code-list code");
  await expectAuthVisible(
    page.getByRole("heading", { name: "Save your backup codes", exact: true }),
    "MFA enrollment backup-code heading",
  );
  await expectAuthCount(backupCodes, 8, "New MFA backup code list");
  const backupCode = (await backupCodes.first().innerText()).trim();
  const acknowledgeCodes = page.getByRole("checkbox", {
    name: "I have saved these backup codes in a safe place",
    exact: true,
  });
  const finishEnrollment = page.getByRole("button", {
    name: "I saved these codes",
    exact: true,
  });
  await expect(finishEnrollment).toBeDisabled();
  await acknowledgeCodes.focus();
  await acknowledgeCodes.press("Space");
  await expect(acknowledgeCodes).toBeChecked();
  await expect(finishEnrollment).toBeEnabled();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "MFA backup codes");
  await finishEnrollment.focus();
  await finishEnrollment.press("Enter");

  await expectAuthVisible(page.getByText("Enabled", { exact: true }), "MFA enabled status");
  await expectAuthCount(backupCodes, 0, "Backup codes after acknowledgment");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "MFA enabled settings");

  await signOutCurrentSession(page);
  await signInWithPassword(page, email, password);
  await expectAuthRoute(page, /\/users\/mfa\/?$/, "Password sign-in to MFA challenge");
  await waitForLiveViewReady(page, "after password sign-in to MFA challenge");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "MFA challenge methods");
  const backupResponseStatus = await enterBackupCode(page, backupCode);
  await expectAuthRoute(
    page,
    /\/$/,
    `One-time backup code recovery (HTTP ${backupResponseStatus})`,
  );

  await signOutCurrentSession(page);
  await signInWithPassword(page, email, password);
  await expectAuthRoute(page, /\/users\/mfa\/?$/, "Password sign-in after backup-code reuse");
  await waitForLiveViewReady(page, "after password sign-in to reused backup-code challenge");
  await enterBackupCode(page, backupCode);
  await expectAuthAlert(page, "Invalid verification code.", "Reused MFA backup code");
  await expect(page.locator("#mfa_backup_code")).toHaveValue("");
  await expect(page.locator("#mfa_backup_code")).toBeFocused();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "rejected reused backup code");
});

test("@settings-passkeys signed-in user registers and removes a passkey", async ({ page }) => {
  const email = process.env.SIGRA_GENERATED_AUTH_SETTINGS_PASSKEYS_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD;
  if (!email || !password) {
    throw new Error("the generated passkey journey requires its run-owned confirmed fixture");
  }

  await signInToMfaSettings(page, email, password);
  const passkeysSection = page.locator("#passkeys");
  const addPasskey = page.getByRole("button", { name: "Add passkey", exact: true });
  await expect(passkeysSection).toBeVisible();
  await expect(addPasskey).toBeVisible();
  await expect(passkeysSection).toContainText("No passkeys added yet");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "passkey settings before enrollment");

  const authenticatorSession = await page.context().newCDPSession(page);
  await authenticatorSession.send("WebAuthn.enable");
  const { authenticatorId } = await authenticatorSession.send(
    "WebAuthn.addVirtualAuthenticator",
    {
      options: {
        protocol: "ctap2",
        transport: "internal",
        hasResidentKey: true,
        hasUserVerification: true,
        isUserVerified: true,
        automaticPresenceSimulation: true,
      },
    },
  );

  try {
    await page.evaluate(() => {
      const credentials = navigator.credentials as CredentialsContainer & Record<string, unknown>;
      const nativeCreate = credentials.create.bind(credentials);
      Object.defineProperty(credentials, "__sigraNativeCreate", {
        configurable: true,
        value: nativeCreate,
      });
      Object.defineProperty(credentials, "create", {
        configurable: true,
        value: async () => {
          throw new DOMException("Passkey registration was canceled.", "AbortError");
        },
      });
    });
    const canceledOptions = page.waitForResponse(
      (response) =>
        response.url().includes("/users/settings/mfa/passkeys/options") &&
        response.request().method() === "POST",
    );
    await addPasskey.focus();
    await addPasskey.press("Enter");
    const canceledOptionsStatus = (await canceledOptions).status();
    if (canceledOptionsStatus !== 200) {
      throw new Error(`Passkey registration options returned HTTP ${canceledOptionsStatus}.`);
    }
    const cancellationNotice = page.locator("#passkeys").getByText(
      "Passkey sign-in was canceled.",
      { exact: true },
    );
    await expect(cancellationNotice).toBeVisible();
    await expect(addPasskey).toBeEnabled();
    await assertUniqueIds(page);
    await assertAuthAxe(page, "canceled passkey registration recovery");
    await page.evaluate(() => {
      const credentials = navigator.credentials as CredentialsContainer & Record<string, unknown>;
      const nativeCreate = credentials.__sigraNativeCreate as CredentialsContainer["create"] | undefined;
      if (nativeCreate) {
        Object.defineProperty(credentials, "create", {
          configurable: true,
          value: nativeCreate,
        });
        delete credentials.__sigraNativeCreate;
      }
    });

    const [optionsResponse, completionResponse] = await Promise.all([
      page.waitForResponse(
        (response) =>
          response.url().includes("/users/settings/mfa/passkeys/options") &&
          response.request().method() === "POST",
      ),
      page.waitForResponse(
        (response) =>
          response.url().includes("/users/settings/mfa/passkeys") &&
          !response.url().includes("/options") &&
          response.request().method() === "POST",
      ),
      addPasskey.press("Enter"),
    ]);
    expect(optionsResponse.status()).toBe(200);
    const completionStatus = completionResponse.status();
    if (completionStatus !== 302) {
      const errorBody = await completionResponse.text();
      const exceptionType = errorBody.match(
        /\b([A-Z][A-Za-z0-9_.]{0,99}(?:Error|Exception))\b/,
      )?.[1];
      const exceptionSummary = exceptionType ? ` (${exceptionType})` : "";
      const sourceMatch = errorBody.match(
        /(?:^|[/\\])([A-Za-z0-9_]+\.ex):(\d+)(?::\d+)?/,
      );
      const sourceSummary = sourceMatch ? ` at ${sourceMatch[1]}:${sourceMatch[2]}` : "";
      throw new Error(
        `Passkey registration completion returned HTTP ${completionStatus}${exceptionSummary}${sourceSummary}.`,
      );
    }
    await expect(page).toHaveURL(/\/users\/settings\/mfa(?:#passkeys)?$/);
    await waitForLiveViewReady(page, "after passkey registration");
    await expect(passkeysSection).not.toContainText("No passkeys added yet");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "registered passkey");

    await page.reload();
    await waitForLiveViewReady(page, "after reloading registered passkey settings");
    await expect(page.locator("#passkeys")).not.toContainText("No passkeys added yet");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "persisted passkey after reload");

    const deleteTrigger = page.locator("#passkeys").getByRole("button", {
      name: "Delete",
      exact: true,
    });
    await expect(deleteTrigger).toHaveCount(1);
    await deleteTrigger.focus();
    await deleteTrigger.press("Enter");
    const confirmation = page.locator("#passkeys .sigra-auth-notice--danger");
    await expect(confirmation.getByText("Delete this passkey?", { exact: true })).toBeVisible();
    await assertUniqueIds(page);
    await assertAuthAxe(page, "passkey deletion confirmation");
    const confirmDelete = confirmation.getByRole("button", {
      name: "Delete",
      exact: true,
    });
    const deletionResponse = page.waitForResponse(
      (response) =>
        response.url().includes("/users/settings/mfa/passkeys/") &&
        response.url().includes("/delete") &&
        response.request().method() === "POST",
    );
    await confirmDelete.focus();
    await confirmDelete.press("Enter");
    expect((await deletionResponse).status()).toBe(302);
    await expect(page).toHaveURL(/\/users\/settings\/mfa#passkeys$/);
    await waitForLiveViewReady(page, "after passkey removal");
    await expect(page.locator("#passkeys")).toContainText("No passkeys added yet");
    await expect(page.locator("#passkeys").getByRole("button", { name: "Add passkey", exact: true })).toBeVisible();
    await assertUniqueIds(page);
    await assertAuthAxe(page, "removed passkey settings");
    await page.reload();
    await waitForLiveViewReady(page, "after reloading removed passkey settings");
    await expect(page.locator("#passkeys")).toContainText("No passkeys added yet");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "persisted passkey removal");
  } finally {
    await authenticatorSession.send("WebAuthn.removeVirtualAuthenticator", {
      authenticatorId,
    });
    await authenticatorSession.send("WebAuthn.disable");
    await authenticatorSession.detach();
  }
});

test("@controller-mfa controller host completes an MFA challenge", async ({ page }) => {
  const email = process.env.SIGRA_GENERATED_AUTH_CONTROLLER_MFA_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_PASSWORD;
  const secretPath = process.env.SIGRA_GENERATED_AUTH_MFA_SECRET_FILE;
  if (!email || !password || !secretPath) {
    throw new Error("the generated controller MFA journey requires its private fixture inputs");
  }

  test.setTimeout(60_000);
  const [secret, enrollmentStepText] = (await readFile(secretPath, "utf8")).trim().split(/\s+/);
  const enrollmentStep = Number(enrollmentStepText);
  if (!secret || !Number.isSafeInteger(enrollmentStep)) {
    throw new Error("the generated controller MFA fixture is missing its enrollment step");
  }
  await signInWithPassword(page, email, password);
  await expectAuthRoute(page, /\/users\/mfa\/?$/, "Controller password sign-in to MFA challenge");
  await expect(page.locator("[data-phx-session]")).toHaveCount(0);
  await expect(page.getByRole("heading", { name: "Two-factor authentication", exact: true })).toBeVisible();
  await expect(page.getByRole("button", { name: /passkey/i })).toHaveCount(0);
  const totpForm = page.locator("#mfa_totp_form");
  const totpInput = totpForm.getByRole("textbox", {
    name: "6-digit authenticator code",
    exact: true,
  });
  await expect(totpInput).toBeVisible();
  await expect(totpInput).toBeFocused();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "controller MFA challenge");

  const association = await totpInput.evaluate((input) => {
    const element = input as HTMLInputElement;
    return {
      labelCount: element.labels?.length ?? 0,
      nativeLabel: element.labels?.[0]?.textContent?.trim() ?? "",
      required: element.required,
    };
  });
  expect(association).toEqual({
    labelCount: 1,
    nativeLabel: "Authenticator code",
    required: true,
  });
  const verify = totpForm.getByRole("button", { name: "Verify", exact: true });
  await verify.focus();
  await verify.press("Enter");
  await expect(totpInput).toBeFocused();
  expect(await totpInput.evaluate((input: HTMLInputElement) => input.validity.valueMissing)).toBe(true);

  await expect
    .poll(() => Math.floor(Date.now() / 30_000), {
      message: "a TOTP step newer than enrollment is available",
      timeout: 35_000,
    })
    .toBeGreaterThan(enrollmentStep);
  await totpInput.fill(generateAuthenticatorCode(secret));
  await expectAuthRoute(page, /\/$/, "Controller MFA challenge completion");
  const missingSettings = await page.goto("/users/settings/mfa");
  expect(missingSettings?.status()).toBe(404);
  await expect(page.getByRole("heading", { name: "MFA Settings", exact: true })).toHaveCount(0);
  await expect(page.getByRole("heading", { name: "Passkeys", exact: true })).toHaveCount(0);
});

test("@settings-sessions signed-in user revokes only the selected session", async ({
  browser,
  page,
}) => {
  const ownerEmail = process.env.SIGRA_GENERATED_AUTH_SETTINGS_SESSIONS_EMAIL;
  const unrelatedEmail = process.env.SIGRA_GENERATED_AUTH_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_PASSWORD;
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  if (!ownerEmail || !unrelatedEmail || !password || !baseURL) {
    throw new Error("the generated session journey requires its run-owned confirmed accounts");
  }

  const selectedContext = await browser.newContext({
    baseURL,
    userAgent:
      "Mozilla/5.0 (Linux; Android 10; Pixel 3) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36",
  });
  const selectedPage = await selectedContext.newPage();
  const unrelatedContext = await browser.newContext({ baseURL });
  const unrelatedPage = await unrelatedContext.newPage();

  try {
    await signInWithPassword(page, ownerEmail, password);
    await signInWithPassword(selectedPage, ownerEmail, password);
    await signInWithPassword(unrelatedPage, unrelatedEmail, password);

    await page.goto("/users/settings");
    await waitForLiveViewReady(page, "after signing in to the initiating owner session");
    const sessionsLink = page.getByRole("link", { name: "Active sessions", exact: true });
    await sessionsLink.focus();
    await expect(sessionsLink).toBeFocused();
    await sessionsLink.press("Enter");
    await expect(page).toHaveURL(/\/users\/sessions\/?$/);
    await waitForLiveViewReady(page, "after keyboard navigation to owner sessions");
    await expect(page.getByRole("heading", { name: "Active Sessions", exact: true })).toBeVisible();

    const sessions = page.locator("div.sigra-auth-section.sigra-auth-split");
    const initiatingSession = sessions.filter({
      has: page.getByText("This device", { exact: true }),
    });
    const selectedSession = sessions.filter({
      hasText: "Chrome 120 on Android",
    });
    await expect(initiatingSession).toHaveCount(1);
    await expect(selectedSession).toHaveCount(1);
    const sessionCount = await sessions.count();
    expect(sessionCount).toBeGreaterThanOrEqual(2);
    const revokeSelectedSession = selectedSession.getByRole("button", {
      name: "Revoke session",
      exact: true,
    });
    await revokeSelectedSession.focus();
    await expect(revokeSelectedSession).toBeFocused();
    await revokeSelectedSession.press("Enter");

    await expect(sessions).toHaveCount(sessionCount - 1);
    await expect(initiatingSession).toHaveCount(1);
    await expect(selectedSession).toHaveCount(0);
    await expect(page.getByRole("status")).toContainText("Session revoked.");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "owner session after selected-session revocation");

    await selectedPage.goto("/users/settings");
    await expect(selectedPage).toHaveURL(/\/users\/log_in\/?$/);
    const recoveryForm = await openMagicLinkForm(selectedPage);
    await expect(recoveryForm.getByLabel("Email for sign-in link", { exact: true })).toBeVisible();

    await page.goto("/users/settings");
    await waitForLiveViewReady(page, "initiating owner session remains active");
    await expect(page.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
    await unrelatedPage.goto("/users/settings");
    await waitForLiveViewReady(unrelatedPage, "unrelated account session remains active");
    await expect(unrelatedPage.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
    await unrelatedPage.goto("/users/sessions");
    await waitForLiveViewReady(unrelatedPage, "unrelated account session listing");
    const unrelatedSessions = unrelatedPage.locator("div.sigra-auth-section.sigra-auth-split");
    await expect(
      unrelatedSessions.filter({
        has: unrelatedPage.getByText("This device", { exact: true }),
      }),
    ).toHaveCount(1);
    await assertUniqueIds(unrelatedPage);
    await assertAuthAxe(unrelatedPage, "unrelated account session remains active");
  } finally {
    await selectedContext.close();
    await unrelatedContext.close();
  }
});

test("@settings-deletion passwordless user confirms deletion and keeps the recovery path", async ({
  browser,
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_DELETION_EMAIL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  if (!email || !runId || email !== `passwordless-${runId}@example.test` || !baseURL) {
    throw new Error("the generated deletion journey requires its run-owned passwordless fixture");
  }

  const secondContext = await browser.newContext({ baseURL });
  const secondPage = await secondContext.newPage();
  try {
    await signInWithMagicLink(page, email);
    await signInWithMagicLink(secondPage, email);
    await secondPage.goto("/users/settings");
    await waitForLiveViewReady(secondPage, "second passwordless session before deletion proof");

    const deleteButton = page.getByRole("button", { name: "Delete my account", exact: true });
    await expect(deleteButton).toBeVisible();
    await assertUniqueIds(page);
    await assertAuthAxe(page, "passwordless account settings before deletion");

    page.once("dialog", async (dialog) => {
      expect(dialog.message()).toContain("all sessions will be signed out");
      await dialog.dismiss();
    });
    await deleteButton.focus();
    await expect(deleteButton).toBeFocused();
    await deleteButton.press("Enter");
    await expect(page).toHaveURL(/\/users\/settings\/?$/);
    await expect(deleteButton).toBeFocused();
    await expect(deleteButton).toBeVisible();
    await assertAuthAxe(page, "canceled account deletion confirmation");

    const verifySecondSession = secondPage.locator("section#password").getByRole("link", {
      name: "Verify email to set a password",
      exact: true,
    });
    const previousSecondProof = await sudoEmailLinksInMailbox(secondPage, email);
    await verifySecondSession.focus();
    await expect(verifySecondSession).toBeFocused();
    await verifySecondSession.press("Enter");
    await expect(secondPage).toHaveURL(/\/users\/sudo\?/);
    const sendSecondProof = secondPage.getByRole("button", {
      name: "Send verification link",
      exact: true,
    });
    await sendSecondProof.focus();
    await sendSecondProof.press("Enter");
    await expect(secondPage.getByRole("status")).toContainText(
      "We sent a verification link to your email.",
    );
    const secondVerificationURL = await sudoEmailLinkCredentialFromMailbox(
      secondPage,
      email,
      previousSecondProof,
    );
    await secondPage.goto(secondVerificationURL);
    const confirmSecondProof = secondPage.getByRole("button", {
      name: "Confirm email and continue",
      exact: true,
    });
    await confirmSecondProof.focus();
    await confirmSecondProof.press("Enter");
    await expect(secondPage).toHaveURL(/\/users\/settings\/?$/);
    await waitForLiveViewReady(secondPage, "after proving the second browser session");
    await expect(secondPage.getByRole("status")).toContainText("Email verified.");

    // The first settings LiveView is still open, but the email proof belongs
    // only to the second browser session. Its destructive action must recheck
    // the current session at the mutation boundary.
    page.once("dialog", async (dialog) => {
      expect(dialog.message()).toContain("all sessions will be signed out");
      await dialog.accept();
    });
    await deleteButton.focus();
    await deleteButton.press("Enter");
    await expect(page).toHaveURL(/\/users\/sudo\?/);
    await expect(page.getByRole("heading", { name: "Verify your email", exact: true })).toBeVisible();
    await expect(page.getByRole("status")).toContainText("Confirm your identity to continue.");
    await expect(secondPage).toHaveURL(/\/users\/settings\/?$/);
    await expect(secondPage.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
    await assertUniqueIds(page);
    await assertAuthAxe(page, "stale owner session requires its own proof");

    const previousOwnerProof = await sudoEmailLinksInMailbox(page, email);
    const sendOwnerProof = page.getByRole("button", { name: "Send verification link", exact: true });
    await sendOwnerProof.focus();
    await sendOwnerProof.press("Enter");
    await expect(page.getByRole("status")).toContainText("We sent a verification link to your email.");
    const ownerVerificationURL = await sudoEmailLinkCredentialFromMailbox(
      page,
      email,
      previousOwnerProof,
    );
    await page.goto(ownerVerificationURL);
    const confirmOwnerProof = page.getByRole("button", {
      name: "Confirm email and continue",
      exact: true,
    });
    await assertUniqueIds(page);
    await assertAuthAxe(page, "owner-session email proof confirmation");
    await confirmOwnerProof.focus();
    await confirmOwnerProof.press("Enter");
    await expect(page).toHaveURL(/\/users\/settings\/?$/);
    await waitForLiveViewReady(page, "after proving the owner browser session");
    await expect(page.getByRole("status")).toContainText("Email verified.");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "settings after owner-session email proof");

    const confirmedDeleteButton = page.getByRole("button", {
      name: "Delete my account",
      exact: true,
    });
    page.once("dialog", async (dialog) => {
      expect(dialog.message()).toContain("all sessions will be signed out");
      await dialog.accept();
    });
    await confirmedDeleteButton.focus();
    await confirmedDeleteButton.press("Enter");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.getByRole("status")).toContainText("Your account is scheduled for deletion");
    await page.goto("/users/settings");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    const signInRecoveryForm = await openMagicLinkForm(page);
    await expect(signInRecoveryForm.getByLabel("Email for sign-in link", { exact: true })).toBeVisible();

    await signInWithMagicLink(page, email, "reactivation");
    await expect(page).toHaveURL(/\/users\/reactivation\/?$/);
    await waitForLiveViewReady(page, "scheduled passwordless account recovery");
    await expect(
      page.getByRole("heading", { name: "Your account is scheduled for deletion", exact: true }),
    ).toBeVisible();
    const keepAccount = page.getByRole("button", {
      name: "Cancel deletion and keep my account",
      exact: true,
    });
    await keepAccount.focus();
    await keepAccount.press("Enter");
    await expect(page).toHaveURL(/\/users\/settings\/?$/);
    await expect(page.getByRole("status")).toContainText(
      "Account deletion cancelled. Your account is active again.",
    );
    await assertUniqueIds(page);
    const initialContrast = await restoredStatusContrast(page);
    expect(initialContrast.ratio, JSON.stringify(initialContrast)).toBeGreaterThanOrEqual(4.5);
    await assertAuthAxe(page, RESTORED_SETTINGS_STATE);
    const themeCases = [
      { theme: "light", colorScheme: "light" },
      { theme: "dark", colorScheme: "dark" },
      { theme: "system", colorScheme: "light" },
      { theme: "system", colorScheme: "dark" },
    ] as const;
    const authRoot = page.locator("main.sigra-auth");
    await expect(authRoot).toHaveCount(1);
    for (const { theme, colorScheme } of themeCases) {
      await page.emulateMedia({ colorScheme, reducedMotion: "reduce" });
      await authRoot.evaluate((root, value) => root.setAttribute("data-theme", value), theme);
      await page.waitForFunction(
        () =>
          document
            .getAnimations()
            .every((animation) => animation.playState !== "running" && animation.playState !== "pending"),
        undefined,
        { timeout: 2_000 },
      );
      const contrast = await restoredStatusContrast(page);
      expect(
        contrast.ratio,
        JSON.stringify({ theme, colorScheme, ...contrast }),
      ).toBeGreaterThanOrEqual(4.5);
      await assertUniqueIds(page);
      await assertAuthAxe(page, RESTORED_SETTINGS_STATE);
    }
  } finally {
    await secondContext.close();
  }
});

test("@settings-password signed-in user proves current-password change and session boundaries", async ({
  browser,
  page,
}) => {
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const email = process.env.SIGRA_GENERATED_AUTH_SETTINGS_PASSWORD_EMAIL;
  const oldPassword = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD;
  if (!runId || !email || !oldPassword) {
    throw new Error("the generated password settings journey requires its run-owned confirmed fixture");
  }

  const newPassword = "NewCorrectHorseBatteryStaple123!";
  const deniedEmail = `ended-session-${runId}@example.test`;

  await page.goto("/users/settings");
  await expect(page).toHaveURL(/\/users\/log_in\/?$/);
  const loginForm = await revealPasswordLoginForm(page);
  await loginForm.getByLabel("Email", { exact: true }).fill(email);
  await loginForm.getByLabel("Password", { exact: true }).fill(oldPassword);
  await loginForm
    .getByRole("button", { name: "Sign in with password", exact: true })
    .press("Enter");
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await waitForLiveViewReady(page);

  const secondContext = await browser.newContext();
  const secondPage = await secondContext.newPage();
  try {
    await signInWithPassword(secondPage, email, oldPassword);
    await secondPage.goto("/users/sessions");
    await waitForLiveViewReady(secondPage);
    await expect(secondPage.getByRole("heading", { name: "Active Sessions", exact: true })).toBeVisible();

    const sessions = secondPage
      .locator("div.sigra-auth-section.sigra-auth-split")
      .filter({
        has: secondPage.getByRole("button", { name: "Revoke session", exact: true }),
      });
    const initialSessionCount = await sessions.count();
    expect(initialSessionCount).toBeGreaterThan(1);
    await expect(
      sessions.filter({ has: secondPage.getByText("This device", { exact: true }) }),
    ).toHaveCount(1);
    const endedSession = sessions.filter({
      hasNot: secondPage.getByText("This device", { exact: true }),
    });
    await expect(endedSession).toHaveCount(initialSessionCount - 1);
    while ((await endedSession.count()) > 0) {
      const beforeRevokeCount = await sessions.count();
      const revokeSession = endedSession
        .first()
        .getByRole("button", { name: "Revoke session", exact: true });
      await revokeSession.focus();
      await expect(revokeSession).toBeFocused();
      await revokeSession.press("Enter");
      await expect(sessions).toHaveCount(beforeRevokeCount - 1);
      await expect(
        sessions.filter({ has: secondPage.getByText("This device", { exact: true }) }),
      ).toHaveCount(1);
      await expect(secondPage.getByRole("status")).toContainText("Session revoked.");
    }

    const staleEmailForm = page.locator("section#email form");
    await staleEmailForm.getByLabel("New email", { exact: true }).fill(deniedEmail);
    await staleEmailForm.getByRole("button", { name: "Update email", exact: true }).press("Enter");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.getByRole("alert")).toContainText("Your session has ended.");
    expect(await emailChangeDeliveryCount(page, deniedEmail)).toBe(0);

    await secondPage.goto("/users/settings");
    await waitForLiveViewReady(secondPage);
    const passwordSection = secondPage.locator("section#password");
    const passwordForm = passwordSection.locator("form");
    const currentPasswordInput = passwordForm.getByLabel("Current password", { exact: true });
    const newPasswordInput = passwordForm.getByLabel("New password", { exact: true });
    const confirmPasswordInput = passwordForm.getByLabel("Confirm new password", { exact: true });
    const changePassword = passwordForm.getByRole("button", { name: "Change password", exact: true });

    await assertNativeLabels(
      secondPage,
      ["Current password", "New password", "Confirm new password"],
      "section#password form",
    );
    await changePassword.focus();
    await changePassword.press("Enter");
    await expect(currentPasswordInput).toBeFocused();
    expect(
      await currentPasswordInput.evaluate((input: HTMLInputElement) => input.validity.valueMissing),
    ).toBe(true);

    await currentPasswordInput.fill("IncorrectCurrentPassword123!");
    await newPasswordInput.fill(newPassword);
    await confirmPasswordInput.fill(newPassword);
    await changePassword.press("Enter");
    await expect(secondPage.getByRole("alert")).toContainText("Current password is incorrect.");
    await assertInputReferences(secondPage, "section#password form");
    await assertUniqueIds(secondPage);
    await assertAuthAxe(secondPage, "rejected current-password change");

    const oldPasswordContext = await browser.newContext();
    const oldPasswordPage = await oldPasswordContext.newPage();
    try {
      await signInWithPassword(oldPasswordPage, email, oldPassword);
      await oldPasswordPage.goto("/users/settings");
      await waitForLiveViewReady(oldPasswordPage);
      await expect(oldPasswordPage.locator("section#email")).toContainText(`Current email: ${email}`);
    } finally {
      await oldPasswordContext.close();
    }

    await secondPage.goto("/users/settings");
    if (new URL(secondPage.url()).pathname === "/users/log_in") {
      await signInWithPassword(secondPage, email, oldPassword);
      await secondPage.goto("/users/settings");
    }
    await waitForLiveViewReady(secondPage);

    await currentPasswordInput.fill(oldPassword);
    await newPasswordInput.fill(newPassword);
    await confirmPasswordInput.fill(newPassword);
    await changePassword.click();
    await expect(secondPage.getByRole("status")).toContainText("Your password has been changed.");
    await expect(secondPage).toHaveURL(/\/users\/settings\/?$/);
    await expect(currentPasswordInput).toHaveValue("");
    await expect(newPasswordInput).toHaveValue("");
    await expect(confirmPasswordInput).toHaveValue("");
    await expect(secondPage.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
    await assertUniqueIds(secondPage);
    await assertAuthAxe(secondPage, "accepted current-password change");

    await page.goto("/users/settings");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.getByRole("alert")).toBeVisible();

    const newPasswordContext = await browser.newContext();
    const newPasswordPage = await newPasswordContext.newPage();
    try {
      await signInWithPassword(newPasswordPage, email, newPassword);
      await newPasswordPage.goto("/users/settings");
      await waitForLiveViewReady(newPasswordPage);
      await expect(newPasswordPage.locator("section#email")).toContainText(`Current email: ${email}`);
    } finally {
      await newPasswordContext.close();
    }

    await page.goto("/users/log_in");
    const rejectedLogin = await revealPasswordLoginForm(page);
    await rejectedLogin.getByLabel("Email", { exact: true }).fill(email);
    await rejectedLogin.getByLabel("Password", { exact: true }).fill(oldPassword);
    await rejectedLogin
      .getByRole("button", { name: "Sign in with password", exact: true })
      .press("Enter");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.getByRole("alert")).toBeVisible();
  } finally {
    await secondContext.close();
  }
});

test("@passwordless-step-up passwordless user proves the account and current session by email", async ({
  browser,
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_PASSWORDLESS_STEP_UP_EMAIL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  if (!email || !runId || email !== `passwordless-step-up-${runId}@example.test`) {
    throw new Error("the generated step-up journey requires its run-owned passwordless fixture");
  }

  await signInWithMagicLink(page, email);
  const { section: passwordSection, verifyEmail } = await assertPasswordlessSettings(
    page,
    "passwordless account settings before email proof",
  );
  await assertUniqueIds(page);
  await assertAuthAxe(page, "passwordless settings before email proof");

  const secondContext = await browser.newContext();
  const secondPage = await secondContext.newPage();
  try {
    await signInWithMagicLink(secondPage, email);
    const { section: secondPasswordSection } = await assertPasswordlessSettings(
      secondPage,
      "second account session before email proof",
    );

    // A fresh account session must be taken through the same explicit flow.
    await verifyEmail.focus();
    await verifyEmail.press("Enter");
    await expect(page).toHaveURL(/\/users\/sudo\?/);
    await expect(page.getByRole("heading", { name: "Verify your email", exact: true })).toBeVisible();
    const sendLink = page.getByRole("button", { name: "Send verification link", exact: true });
    const previousVerificationURLs = await sudoEmailLinksInMailbox(page, email);
    await assertUniqueIds(page);
    await assertAuthAxe(page, "passwordless email step-up request");
    await sendLink.focus();
    await expect(sendLink).toBeFocused();
    await sendLink.press("Enter");
    await expect(page.getByRole("status")).toContainText("We sent a verification link to your email.");
    await assertUniqueIds(page);
    await assertAuthAxe(page, "passwordless email step-up sent");

    const verificationURL = await sudoEmailLinkCredentialFromMailbox(
      page,
      email,
      previousVerificationURLs,
    );
    const invalidURL = new URL(verificationURL);
    invalidURL.pathname = `${invalidURL.pathname}invalid`;
    await page.goto(invalidURL.toString());
    const invalidConfirm = page.getByRole("button", { name: "Confirm email and continue", exact: true });
    await assertUniqueIds(page);
    await assertAuthAxe(page, "unredeemed step-up confirmation page");
    await invalidConfirm.focus();
    await invalidConfirm.press("Enter");
    await expect(page).toHaveURL(/\/users\/sudo(?:\?|$)/);
    await expect(page.getByRole("alert")).toContainText("invalid, expired, or no longer matches this session");
    await expect(passwordSection.locator("form")).toHaveCount(0);
    await assertUniqueIds(page);
    await assertAuthAxe(page, "rejected invalid step-up proof");

    // The same email link cannot elevate a different active session, even for
    // the same account. Its failed attempt does not consume the owner's proof.
    await secondPage.goto(verificationURL);
    const otherSessionConfirm = secondPage.getByRole("button", {
      name: "Confirm email and continue",
      exact: true,
    });
    await otherSessionConfirm.focus();
    await otherSessionConfirm.press("Enter");
    await expect(secondPage).toHaveURL(/\/users\/sudo(?:\?|$)/);
    await expect(secondPage.getByRole("alert")).toContainText("no longer matches this session");
    await secondPage.goto("/users/settings");
    await assertPasswordlessSettings(secondPage, "second account session remains passwordless");
    await expect(secondPasswordSection.locator("form")).toHaveCount(0);

    await page.goto(verificationURL);
    const ownerConfirm = page.getByRole("button", {
      name: "Confirm email and continue",
      exact: true,
    });
    await ownerConfirm.focus();
    await ownerConfirm.press("Enter");
    await expect(page).toHaveURL(/\/users\/settings\/?$/);
    await waitForLiveViewReady(page, "after account-bound email step-up");
    await expect(page.getByRole("status")).toContainText("Email verified.");
    await expect(page.locator("section#password form")).toBeVisible();
    await expect(secondPage).not.toHaveURL(/\/users\/log_in(?:\?.*)?$/);
    await assertUniqueIds(page);
    await assertAuthAxe(page, "passwordless settings after email proof");
  } finally {
    await secondContext.close();
  }
});

test("@first-password eligible passwordless user sets a first password after fresh proof", async ({
  browser,
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_FIRST_PASSWORD_EMAIL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  if (!email || !runId || email !== `first-password-${runId}@example.test`) {
    throw new Error("the generated first-password journey requires its run-owned passwordless fixture");
  }

  await signInWithMagicLink(page, email);
  const { section: passwordSection, verifyEmail } = await assertPasswordlessSettings(
    page,
    "eligible passwordless account settings before first-password proof",
  );

  const secondContext = await browser.newContext();
  const secondPage = await secondContext.newPage();
  const newPassword = "FirstPasswordFromEmail123!";
  try {
    await signInWithMagicLink(secondPage, email);
    const { section: secondPasswordSection } = await assertPasswordlessSettings(
      secondPage,
      "second first-password account session before email proof",
    );
    await verifyEmail.focus();
    await verifyEmail.press("Enter");
    await expect(page).toHaveURL(/\/users\/sudo\?/);
    const sendLink = page.getByRole("button", { name: "Send verification link", exact: true });
    const previousVerificationURLs = await sudoEmailLinksInMailbox(page, email);
    await sendLink.focus();
    await sendLink.press("Enter");
    await expect(page.getByRole("status")).toContainText("We sent a verification link to your email.");
    const verificationURL = await sudoEmailLinkCredentialFromMailbox(
      page,
      email,
      previousVerificationURLs,
    );

    await page.goto(verificationURL);
    const confirmLink = page.getByRole("button", { name: "Confirm email and continue", exact: true });
    await confirmLink.focus();
    await confirmLink.press("Enter");
    await expect(page).toHaveURL(/\/users\/settings\/?$/);
    await waitForLiveViewReady(page, "after first-password email proof");
    await expect(passwordSection.locator("form")).toBeVisible();

    // The page was opened before proof. Revoking its session must prevent the
    // later password mutation even though its form and LiveView are still open.
    await secondPage.goto("/users/sessions");
    await waitForLiveViewReady(secondPage, "to revoke the previously verified session");
    const sessions = secondPage
      .locator("div.sigra-auth-section.sigra-auth-split")
      .filter({
        has: secondPage.getByRole("button", { name: "Revoke session", exact: true }),
      });
    const initialSessionCount = await sessions.count();
    expect(initialSessionCount).toBeGreaterThan(1);
    const ownerSession = sessions.filter({
      hasNot: secondPage.getByText("This device", { exact: true }),
    });
    await expect(ownerSession).toHaveCount(initialSessionCount - 1);
    const revokeOwnerSession = ownerSession
      .first()
      .getByRole("button", { name: "Revoke session", exact: true });
    await revokeOwnerSession.focus();
    await revokeOwnerSession.press("Enter");
    await expect(sessions).toHaveCount(initialSessionCount - 1);
    await expect(secondPage.getByRole("status")).toContainText("Session revoked.");

    const newPasswordInput = passwordSection.getByLabel("New password", { exact: true });
    const confirmationInput = passwordSection.getByLabel("Confirm new password", { exact: true });
    const setPassword = passwordSection.getByRole("button", { name: "Set a password", exact: true });
    await newPasswordInput.fill(newPassword);
    await confirmationInput.fill(newPassword);
    await setPassword.press("Enter");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.getByRole("alert")).toContainText("Your session has ended.");
    expect(await passwordSection.count()).toBe(0);

    // The surviving account session still sees an eligible passwordless user;
    // it must repeat email proof before making the first-password change.
    await secondPage.goto("/users/settings");
    const { section: survivingPasswordSection } = await assertPasswordlessSettings(
      secondPage,
      "after the first session was revoked",
    );
    await expect(survivingPasswordSection.locator("form")).toHaveCount(0);

    const secondVerifyEmail = survivingPasswordSection.getByRole("link", {
      name: "Verify email to set a password",
      exact: true,
    });
    await secondVerifyEmail.focus();
    await secondVerifyEmail.press("Enter");
    const secondSendLink = secondPage.getByRole("button", {
      name: "Send verification link",
      exact: true,
    });
    const previousSecondVerificationURLs = await sudoEmailLinksInMailbox(secondPage, email);
    await secondSendLink.focus();
    await secondSendLink.press("Enter");
    await expect(secondPage.getByRole("status")).toContainText("We sent a verification link to your email.");
    const secondVerificationURL = await sudoEmailLinkCredentialFromMailbox(
      secondPage,
      email,
      previousSecondVerificationURLs,
    );
    await secondPage.goto(secondVerificationURL);
    const secondConfirmLink = secondPage.getByRole("button", {
      name: "Confirm email and continue",
      exact: true,
    });
    await secondConfirmLink.focus();
    await secondConfirmLink.press("Enter");
    await expect(secondPage).toHaveURL(/\/users\/settings\/?$/);
    await waitForLiveViewReady(secondPage, "after re-verifying the active account session");

    const verifiedPasswordSection = secondPage.locator("section#password");
    const passwordForm = verifiedPasswordSection.locator("form");
    const firstPasswordInput = passwordForm.getByLabel("New password", { exact: true });
    const confirmPasswordInput = passwordForm.getByLabel("Confirm new password", { exact: true });
    const submitPassword = passwordForm.getByRole("button", { name: "Set a password", exact: true });
    await assertNativeLabels(secondPage, ["New password", "Confirm new password"], "section#password form");
    await submitPassword.focus();
    await submitPassword.press("Enter");
    await expect(firstPasswordInput).toBeFocused();
    expect(await firstPasswordInput.evaluate((input: HTMLInputElement) => input.validity.valueMissing)).toBe(true);
    await assertInputReferences(secondPage, "section#password form");
    await assertUniqueIds(secondPage);
    await assertAuthAxe(secondPage, "untouched first-password form");

    await firstPasswordInput.fill(newPassword);
    await confirmPasswordInput.fill("DifferentFirstPassword123!");
    await submitPassword.press("Enter");
    await expect(passwordForm).toContainText("does not match password");
    await assertInputReferences(secondPage, "section#password form");
    await assertUniqueIds(secondPage);
    await assertAuthAxe(secondPage, "correctable first-password confirmation");

    await confirmPasswordInput.fill(newPassword);
    await submitPassword.press("Enter");
    await expect(secondPage.getByRole("status")).toContainText("Password set successfully.");
    await expect(verifiedPasswordSection.getByLabel("New password", { exact: true })).toHaveValue("");
    await expect(
      verifiedPasswordSection.getByLabel("Confirm new password", { exact: true }),
    ).toHaveValue("");
    await expect(verifiedPasswordSection.getByLabel("Current password", { exact: true })).toBeVisible();
    await expect(verifiedPasswordSection.getByRole("link", { name: "Verify email to set a password" })).toHaveCount(0);
    await assertUniqueIds(secondPage);
    await assertAuthAxe(secondPage, "first password saved");

    const passwordContext = await browser.newContext();
    const passwordPage = await passwordContext.newPage();
    try {
      await signInWithPassword(passwordPage, email, newPassword);
      await passwordPage.goto("/users/settings");
      await waitForLiveViewReady(passwordPage, "after signing in with the new first password");
      const persistedPasswordSection = passwordPage.locator("section#password");
      await expect(persistedPasswordSection.getByLabel("Current password", { exact: true })).toBeVisible();
      await expect(persistedPasswordSection.getByRole("link", { name: "Verify email to set a password" })).toHaveCount(0);
      await assertUniqueIds(passwordPage);
      await assertAuthAxe(passwordPage, "ordinary sign-in after setting first password");
    } finally {
      await passwordContext.close();
    }
  } finally {
    await secondContext.close();
  }
});

test("@password-change visitor corrects the delivered reset form and signs in after credential and session revocation", async ({
  browser,
}, testInfo) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const email = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD;
  if (!baseURL || !endpointURL || !runId || !email || !password) {
    throw new Error("the generated password-change journey requires its run-owned confirmed fixture");
  }

  const preResetContext = await browser.newContext({ baseURL });
  const preResetPage = await preResetContext.newPage();
  const resetContext = await browser.newContext({ baseURL });
  const resetPage = await resetContext.newPage();
  const recoveryContext = await browser.newContext({ baseURL });
  const recoveryPage = await recoveryContext.newPage();
  const changedPassword = "A much stronger reset password 2026!";
  const trustedOrigin = new URL(endpointURL).origin;

  try {
    // This independent context deliberately owns a pre-reset session so the
    // journey can prove that a successful reset revokes sessions on other devices.
    await signInWithPassword(preResetPage, email, password);
    await preResetPage.goto("/users/sudo");
    await expect(
      preResetPage.getByRole("heading", { name: "Re-enter your password", exact: true }),
    ).toBeVisible();
    const resetRequestForm = await openResetRequest(resetPage, true, testInfo);
    await resetRequestForm.getByLabel("Email", { exact: true }).fill(email);
    await resetRequestForm
      .getByRole("button", { name: /Send reset instructions/ })
      .press("Enter");
    await expect(resetPage).toHaveURL(/\/users\/log_in\/?$/);
    await expect(resetPage.getByRole("status")).toContainText(GENERIC_RESET_RESPONSE);
    await assertAuthAxe(resetPage, "password-change request acknowledgement");
    await assertResetMail(resetPage, email);

    const resetURL = await resetCredentialFromMailbox(resetPage, email);
    expect(new URL(resetURL).origin).toBe(trustedOrigin);
    expect(new URL(resetURL).port).toBe(new URL(baseURL).port);
    const externalOrigins = watchExternalRequests(resetPage, trustedOrigin);
    const resetResponse = await resetPage.goto(resetURL);
    const resetResponsePath = resetResponse
      ? new URL(resetResponse.url()).pathname.replace(/\/[^/]+$/, "/<token>")
      : "no-response";
    expect(
      resetResponse?.headers()["referrer-policy"],
      `reset response status=${resetResponse?.status()}; path=${resetResponsePath}; final=${new URL(resetPage.url()).pathname}`,
    ).toBe("no-referrer");
    await expect(resetPage).toHaveURL(resetURL);
    expect(await resetPage.evaluate(() => document.referrer)).toBe("");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(resetPage);
    } else {
      await expect(resetPage.locator("[data-phx-session]")).toHaveCount(0);
    }

    const form = resetPage.locator("#reset_password_form");
    await expect(form).toBeVisible();
    const newPassword = form.getByLabel("New password", { exact: true });
    const confirmPassword = form.getByLabel("Confirm new password", { exact: true });
    const submit = form.getByRole("button", { name: /Reset password/ });
    await assertNativeLabels(
      resetPage,
      ["New password", "Confirm new password"],
      "#reset_password_form",
    );
    await assertUniqueIds(resetPage);
    await attachAuthScreenshot(testInfo, resetPage, "password-change-initial");

    // Keyboard submission of untouched required fields must keep the visitor
    // on this token page and focus the first field for correction.
    await submit.focus();
    await submit.press("Enter");
    await expect(newPassword).toBeFocused();
    expect(await newPassword.evaluate((element: HTMLInputElement) => element.validity.valueMissing)).toBe(true);

    await newPassword.fill("short");
    await confirmPassword.fill("short");
    await submit.press("Enter");
    await expect(resetPage).toHaveURL(resetURL);
    await expect(resetPage.locator("#reset_password_form")).toBeVisible();
    await expect(newPassword).toHaveValue("short");
    const passwordError = await newPassword.evaluate((element) => {
      const wrapper = element.closest(".fieldset") ?? element.closest("label")?.parentElement;
      return wrapper?.textContent?.trim().replace(/\s+/g, " ") ?? "";
    });
    expect(passwordError.toLowerCase()).toMatch(/password|characters|length|at least/);
    const describedBy = await newPassword.getAttribute("aria-describedby");
    if (describedBy) {
      await expect(resetPage.locator(`#${describedBy}`)).toContainText(/password|characters|length|at least/i);
    }
    await assertNativeLabels(
      resetPage,
      ["New password", "Confirm new password"],
      "#reset_password_form",
    );
    await assertUniqueIds(resetPage);
    await assertAuthAxe(resetPage, "rejected password reset");
    await assertPublicAuthReflow(
      resetPage,
      "#reset_password_form",
      "Confirm new password",
      "New password",
    );
    await attachAuthScreenshot(testInfo, resetPage, "password-change-rejection");

    // Correct the same form and token rather than issuing a second reset request.
    await newPassword.fill(changedPassword);
    await confirmPassword.fill(changedPassword);
    await submit.press("Enter");
    await expect(resetPage).toHaveURL(/\/users\/log_in\/?$/);
    await expect(resetPage.getByRole("status")).toContainText("Your password has been reset.");
    await assertAuthAxe(resetPage, "password-change success acknowledgement");
    await attachAuthScreenshot(testInfo, resetPage, "password-change-success");

    await preResetPage.goto("/users/sudo");
    await expect(preResetPage).toHaveURL(/\/users\/log_in\/?$/);
    await revealPasswordLoginForm(preResetPage);
    await assertAuthAxe(preResetPage, "revoked session sign-in recovery");

    await signInWithPassword(resetPage, email, changedPassword);
    await expect(resetPage).not.toHaveURL(/\/users\/log_in\/?$/);

    const replayURL = new URL(resetURL);
    replayURL.searchParams.set("replay", "1");
    const replayResponse = await recoveryPage.goto(replayURL.href);
    expect(replayResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(recoveryPage);
    }
    await expect(recoveryPage.locator("#reset_password_form")).toHaveCount(0);
    await expect(
      recoveryPage.getByRole("link", { name: "Request new reset email", exact: true }),
    ).toBeVisible();
    await assertAuthAxe(recoveryPage, "used reset-link recovery");

    const invalidURL = new URL("/users/reset-password/not-a-valid-token", baseURL).href;
    const invalidResponse = await recoveryPage.goto(invalidURL);
    expect(invalidResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    if (process.env.SIGRA_GENERATED_AUTH_CORE_MODE === "live") {
      await waitForLiveViewReady(recoveryPage);
    }
    await expect(recoveryPage.locator("#reset_password_form")).toHaveCount(0);
    await expect(
      recoveryPage.getByRole("link", { name: "Request new reset email", exact: true }),
    ).toBeVisible();
    await assertAuthAxe(recoveryPage, "invalid reset-link recovery");
    expect([...externalOrigins]).toEqual([]);
  } finally {
    await preResetContext.close();
    await resetContext.close();
    await recoveryContext.close();
  }
});

test("@invitation visitor copies the delivered address, corrects signup, and joins using only the invited identity", async ({
  browser,
}, testInfo) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const invitedEmail = process.env.SIGRA_GENERATED_AUTH_INVITATION_EMAIL;
  if (!baseURL || !endpointURL || !runId || !invitedEmail) {
    throw new Error("the generated invitation journey requires its run-owned host and invitee");
  }

  const context = await browser.newContext({ baseURL });
  const page = await context.newPage();
  const staleContext = await browser.newContext({ baseURL });
  const stalePage = await staleContext.newPage();
  const acceptedContext = await browser.newContext({ baseURL });
  const acceptedPage = await acceptedContext.newPage();
  const trustedOrigin = new URL(endpointURL).origin;

  try {
    await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    await page.goto("/users/log_in");
    const invitationURL = await invitationCredentialFromMailbox(page, invitedEmail);
    expect(new URL(invitationURL).origin).toBe(trustedOrigin);
    expect(new URL(invitationURL).port).toBe(new URL(baseURL).port);

    const externalOrigins = watchExternalRequests(page, trustedOrigin);
    const response = await page.goto(invitationURL);
    const responsePath = response
      ? new URL(response.url()).pathname.replace(/\/invitations\/[^/]+/, "/invitations/<token>")
      : "no-response";
    expect(
      response?.headers()["referrer-policy"],
      `invitation response status=${response?.status()}; path=${responsePath}`,
    ).toBe("no-referrer");
    await expect(page).toHaveURL(invitationURL);
    expect(await page.evaluate(() => document.referrer)).toBe("");
    await waitForLiveViewReady(page);
    await expect(page.getByRole("heading", { name: /Join Generated invitation/ })).toBeVisible();
    await expect(page.locator("#invitation-accept-signup")).toContainText(invitedEmail);
    const { form, emailInput, passwordInput } = await assertInvitationSignupBranch(page, invitedEmail);
    await assertAuthAxe(page, "invitation signup");

    const submit = form.getByRole("button", { name: /Create account & join/ });

    await emailInput.focus();
    await emailInput.press("ControlOrMeta+A");
    await emailInput.press("ControlOrMeta+C");
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(invitedEmail);

    const staleExternalOrigins = watchExternalRequests(stalePage, trustedOrigin);
    const staleResponse = await stalePage.goto(invitationURL);
    expect(staleResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    await waitForLiveViewReady(stalePage);
    await expect(stalePage.locator("#invitation-signup-form")).toBeVisible();

    await passwordInput.fill("short");
    await submit.press("Enter");
    await expect(page).toHaveURL(invitationURL);
    await expect(form).toBeVisible();
    await expect(emailInput).toHaveValue(invitedEmail);
    await expect(passwordInput).toHaveValue("short");
    const passwordError = await passwordInput.evaluate((element) => {
      const wrapper = element.closest(".fieldset") ?? element.closest("label")?.parentElement;
      return wrapper?.textContent?.trim().replace(/\s+/g, " ") ?? "";
    });
    expect(passwordError.toLowerCase()).toMatch(/password|characters|length|at least/);
    await assertAuthAxe(page, "rejected invitation password");
    await assertPublicAuthReflow(page, "#invitation-signup-form", "Password", "Email");
    await attachAuthScreenshot(testInfo, page, "invitation-signup-rejection");

    await emailInput.focus();
    await emailInput.press("ControlOrMeta+A");
    await emailInput.press("ControlOrMeta+C");
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(invitedEmail);

    await passwordInput.fill(PASSWORD);
    await submit.press("Enter");
    await expect(page).toHaveURL(/\/users\/log_in\/?$/);
    await expect(page.locator("[data-phx-session]")).toHaveCount(0);
    await expect(page.getByRole("status")).toContainText("Welcome to Generated invitation");
    await assertAuthAxe(page, "invitation signup success acknowledgement");
    await attachAuthScreenshot(testInfo, page, "invitation-signup-success");
    await signInWithPassword(page, invitedEmail, PASSWORD);
    await expect(page).not.toHaveURL(/\/users\/log_in\/?$/);

    // This page was still showing the original signup action when the first
    // browser accepted the invitation. Its rejected submit must re-read the
    // now-consumed row and replace the stale form with the terminal branch.
    const staleForm = stalePage.locator("#invitation-signup-form");
    await expect(staleForm.getByLabel("Email", { exact: true })).toHaveValue(invitedEmail);
    await staleForm.getByLabel("Password", { exact: true }).fill(PASSWORD);
    await staleForm.getByRole("button", { name: /Create account & join/ }).press("Enter");
    await expect(stalePage.locator("#invitation-accept-already")).toBeVisible();
    await expect(stalePage.locator("#invitation-signup-form")).toHaveCount(0);
    await expect(stalePage.locator("#accept-invitation-button")).toHaveCount(0);
    await expect(stalePage.locator("#invitation-accept-already")).toContainText(
      "This invitation has already been accepted. Sign in to continue.",
    );
    await expect(stalePage.getByRole("link", { name: "Sign in", exact: true })).toHaveAttribute(
      "href",
      "/users/log_in",
    );
    await assertAuthAxe(stalePage, "stale invitation action recovery");
    expect([...staleExternalOrigins]).toEqual([]);

    const acceptedExternalOrigins = watchExternalRequests(acceptedPage, trustedOrigin);
    const acceptedResponse = await acceptedPage.goto(invitationURL);
    expect(acceptedResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    await waitForLiveViewReady(acceptedPage);
    await expect(acceptedPage.locator("#invitation-accept-already")).toBeVisible();
    await expect(acceptedPage.locator("#accept-invitation-button")).toHaveCount(0);
    await assertAuthAxe(acceptedPage, "accepted invitation replay");
    expect([...acceptedExternalOrigins]).toEqual([]);

    expect([...externalOrigins]).toEqual([]);
  } finally {
    await context.close();
    await staleContext.close();
    await acceptedContext.close();
  }
});

test("@invitation independently accepted delivery renders terminal sign-in recovery", async ({
  page,
}) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const acceptedEmail = process.env.SIGRA_GENERATED_AUTH_ACCEPTED_INVITATION_EMAIL;
  if (!baseURL || !endpointURL || !acceptedEmail) {
    throw new Error("the accepted-invitation journey requires its run-owned delivered credential");
  }

  const trustedOrigin = new URL(endpointURL).origin;
  const externalOrigins = watchExternalRequests(page, trustedOrigin);
  await page.goto("/users/log_in");
  const invitationURL = await invitationCredentialFromMailbox(page, acceptedEmail);
  expect(new URL(invitationURL).origin).toBe(trustedOrigin);
  const response = await page.goto(invitationURL);
  expect(response?.headers()["referrer-policy"]).toBe("no-referrer");
  expect(await page.evaluate(() => document.referrer)).toBe("");
  await waitForLiveViewReady(page);

  const branch = page.locator("#invitation-accept-already");
  await expect(branch).toBeVisible();
  await expect(branch).toContainText("This invitation has already been accepted.");
  await expect(page.locator("#accept-invitation-button, #invitation-signup-form")).toHaveCount(0);
  const nextAction = branch.getByRole("link", { name: "Sign in", exact: true });
  await expect(nextAction).toHaveAttribute("href", "/users/log_in");
  await nextAction.focus();
  await expect(nextAction).toBeFocused();
  await assertAuthAxe(page, "already accepted invitation recovery");
  await assertUniqueIds(page);
  expect([...externalOrigins]).toEqual([]);
});

test("@invitation invalid link offers a new invitation without acceptance controls", async ({
  page,
}) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  if (!baseURL || !endpointURL) {
    throw new Error("the invalid-invitation journey requires its run-owned host");
  }

  const trustedOrigin = new URL(endpointURL).origin;
  const externalOrigins = watchExternalRequests(page, trustedOrigin);
  const invalidURL = new URL("/invitations/not-a-valid-token/accept", baseURL).href;
  const response = await page.goto(invalidURL);
  expect(response?.headers()["referrer-policy"]).toBe("no-referrer");
  await waitForLiveViewReady(page);
  const branch = page.locator("#invitation-accept-invalid");
  await expect(branch).toBeVisible();
  await expect(branch).toContainText("Ask the person who invited you to send a new invitation.");
  await expect(page.locator("#accept-invitation-button, #invitation-signup-form")).toHaveCount(0);
  const nextAction = branch.getByRole("link", { name: "Sign in", exact: true });
  await expect(nextAction).toHaveAttribute("href", "/users/log_in");
  await nextAction.focus();
  await expect(nextAction).toBeFocused();
  await assertAuthAxe(page, "invalid invitation recovery");
  await assertUniqueIds(page);
  expect([...externalOrigins]).toEqual([]);
});

test("@invitation existing account switches from a mismatched session and accepts the original delivered link", async ({
  browser,
}, testInfo) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const existingEmail = process.env.SIGRA_GENERATED_AUTH_EXISTING_INVITATION_EMAIL;
  const inviterEmail = process.env.SIGRA_GENERATED_AUTH_INVITER_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_INVITATION_PASSWORD;
  if (!baseURL || !endpointURL || !existingEmail || !inviterEmail || !password) {
    throw new Error("the existing-account invitation journey requires its run-owned identities");
  }

  const context = await browser.newContext({ baseURL });
  const page = await context.newPage();
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  const trustedOrigin = new URL(endpointURL).origin;
  const externalOrigins = watchExternalRequests(page, trustedOrigin);

  try {
    await page.goto("/users/log_in");
    const invitationURL = await invitationCredentialFromMailbox(page, existingEmail);
    expect(new URL(invitationURL).origin).toBe(trustedOrigin);
    expect(new URL(invitationURL).port).toBe(new URL(baseURL).port);

    await signInWithPassword(page, inviterEmail, password);
    const mismatchResponse = await page.goto(invitationURL);
    expect(mismatchResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    await expect(page).toHaveURL(invitationURL);
    expect(await page.evaluate(() => document.referrer)).toBe("");
    await waitForLiveViewReady(page);

    const mismatch = page.locator("#invitation-accept-mismatch");
    await expect(mismatch).toBeVisible();
    await expect(mismatch).toContainText(`This invitation was sent to ${existingEmail}.`);
    await expect(mismatch).toContainText(`You are signed in as ${inviterEmail}.`);
    await expect(page.locator("#accept-invitation-button")).toHaveCount(0);
    await expect(page.locator("#invitation-signup-form")).toHaveCount(0);
    await assertAuthAxe(page, "mismatched invitation account");
    await assertUniqueIds(page);

    const signOut = mismatch.getByRole("link", {
      name: "Sign out and switch account",
      exact: true,
    });
    await signOut.focus();
    await expect(signOut).toBeFocused();
    const logoutRequest = page.waitForRequest(
      (request) => new URL(request.url()).pathname === "/users/log_out",
    );
    await signOut.click();
    const logoutSubmission = await logoutRequest;
    expect(logoutSubmission.method()).toBe("POST");
    expect(new URLSearchParams(logoutSubmission.postData() ?? "").get("_method")).toBe("delete");
    await expect(page.locator("[data-phx-session]")).toHaveCount(0);

    // Reopening the same delivered URL anonymously must still show the
    // original invitation; the mismatched session did not consume it.
    const anonymousResponse = await page.goto(invitationURL);
    expect(anonymousResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    await waitForLiveViewReady(page);
    const anonymousBranch = await assertInvitationSignupBranch(page, existingEmail);
    await assertAuthAxe(page, "existing invitee anonymous recovery");
    await anonymousBranch.emailInput.focus();
    await anonymousBranch.emailInput.press("ControlOrMeta+A");
    await anonymousBranch.emailInput.press("ControlOrMeta+C");
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(existingEmail);
    await attachAuthScreenshot(testInfo, page, "existing-invitation-anonymous-recovery");

    await signInWithPassword(page, existingEmail, password);
    const acceptedResponse = await page.goto(invitationURL);
    expect(acceptedResponse?.headers()["referrer-policy"]).toBe("no-referrer");
    expect(await page.evaluate(() => document.referrer)).toBe("");
    await waitForLiveViewReady(page);
    const acceptBranch = page.locator("#invitation-accept-accept");
    await expect(acceptBranch).toBeVisible();
    await expect(acceptBranch).toContainText(`invited ${existingEmail}`);
    await expect(page.locator("#invitation-signup-form")).toHaveCount(0);
    await expect(page.locator("#accept-invitation-button")).toBeVisible();
    await assertAuthAxe(page, "existing invitee accept action");
    await assertUniqueIds(page);

    await page.getByRole("button", { name: /Accept & join Generated invitation/ }).click();
    await expect(page).toHaveURL(/\/organizations\/invite-proof\/members\/?$/);
    await expect(page.getByText(/Members \(/)).toBeVisible();
    await expect(page.getByText(existingEmail, { exact: true })).toBeVisible();
    expect([...externalOrigins]).toEqual([]);
  } finally {
    await context.close();
  }
});

test("@invitation expired link offers an accurate resend recovery", async ({
  page,
}) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const expiredEmail = process.env.SIGRA_GENERATED_AUTH_EXPIRED_INVITATION_EMAIL;
  if (!baseURL || !endpointURL || !expiredEmail) {
    throw new Error("the expired-invitation journey requires its run-owned state fixture");
  }

  const trustedOrigin = new URL(endpointURL).origin;
  const externalOrigins = watchExternalRequests(page, trustedOrigin);
  await page.goto("/users/log_in");

  const expiredURL = await invitationCredentialFromMailbox(page, expiredEmail);
  expect(new URL(expiredURL).origin).toBe(trustedOrigin);
  const expiredResponse = await page.goto(expiredURL);
  expect(expiredResponse?.headers()["referrer-policy"]).toBe("no-referrer");
  await waitForLiveViewReady(page);
  const expiredBranch = page.locator("#invitation-accept-expired");
  await expect(expiredBranch).toBeVisible();
  await expect(expiredBranch.getByRole("heading", { name: "Invitation expired", exact: true })).toBeVisible();
  await expect(expiredBranch).toContainText(
    "This invitation has expired. Ask the person who invited you to send a new one.",
  );
  await expect(page.locator("#accept-invitation-button, #invitation-signup-form")).toHaveCount(0);
  await expect(expiredBranch.locator("a, button")).toHaveCount(0);
  await assertAuthAxe(page, "expired invitation recovery");
  await assertUniqueIds(page);
  expect([...externalOrigins]).toEqual([]);
});

test("@invitation revoked link offers accurate recovery without acceptance controls", async ({
  page,
}) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const endpointURL = process.env.SIGRA_GENERATED_ENDPOINT_URL;
  const revokedEmail = process.env.SIGRA_GENERATED_AUTH_REVOKED_INVITATION_EMAIL;
  if (!baseURL || !endpointURL || !revokedEmail) {
    throw new Error("the revoked-invitation journey requires its run-owned state fixture");
  }

  const trustedOrigin = new URL(endpointURL).origin;
  const externalOrigins = watchExternalRequests(page, trustedOrigin);
  await page.goto("/users/log_in");
  const revokedURL = await invitationCredentialFromMailbox(page, revokedEmail);
  expect(new URL(revokedURL).origin).toBe(trustedOrigin);
  const revokedResponse = await page.goto(revokedURL);
  expect(revokedResponse?.headers()["referrer-policy"]).toBe("no-referrer");
  await waitForLiveViewReady(page);
  const revokedBranch = page.locator("#invitation-accept-revoked");
  await expect(revokedBranch).toBeVisible();
  await expect(
    revokedBranch.getByRole("heading", { name: "Invitation no longer valid", exact: true }),
  ).toBeVisible();
  await expect(revokedBranch).toContainText(
    "This invitation is no longer available. Ask the person who invited you whether you should receive a new invitation.",
  );
  await expect(revokedBranch).not.toContainText("has expired");
  await expect(page.locator("#accept-invitation-button, #invitation-signup-form")).toHaveCount(0);
  await expect(revokedBranch.locator("a, button")).toHaveCount(0);
  await assertAuthAxe(page, "revoked invitation recovery");
  await assertUniqueIds(page);
  expect([...externalOrigins]).toEqual([]);
});

test("@no-organizations disabled host returns an uncached 404 and keeps global admin available", async ({
  page,
}) => {
  if (
    process.env.SIGRA_GENERATED_AUTH_CORE_MODE !== "controller" ||
    process.env.SIGRA_GENERATED_AUTH_PASSKEYS !== "off" ||
    process.env.SIGRA_GENERATED_AUTH_ORGANIZATIONS !== "off" ||
    process.env.SIGRA_GENERATED_AUTH_INVITATION !== "disabled"
  ) {
    throw new Error("the no-organizations proof requires its controller/passkeys-off feature-off host");
  }

  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  if (!baseURL) {
    throw new Error("the no-organizations journey requires its run-owned host");
  }

  const externalOrigins = watchExternalRequests(page, new URL(baseURL).origin);
  await page.goto("/users/log_in");
  const absence = await page.evaluate(async () => {
    const response = await fetch("/invitations/not-a-valid-token/accept", {
      cache: "no-store",
      credentials: "same-origin",
      redirect: "manual",
    });
    return {
      status: response.status,
      responseType: response.type,
      url: response.url,
      body: await response.text(),
    };
  });

  expect(absence.status).toBe(404);
  expect(absence.responseType).toBe("basic");
  expect(new URL(absence.url).pathname).toBe("/invitations/not-a-valid-token/accept");
  expect(absence.body).not.toMatch(/invitation-accept-(signup|accept|mismatch|invalid|expired|revoked|already)/);
  expect(absence.body).not.toContain("Create your account to accept.");

  const email = process.env.SIGRA_GENERATED_AUTH_NO_ORG_ADMIN_EMAIL;
  const runId = process.env.SIGRA_GENERATED_AUTH_RUN_ID;
  const password = process.env.SIGRA_GENERATED_AUTH_PASSWORD;
  if (!email || !runId || email !== `platform-admin-${runId}@example.test` || !password) {
    throw new Error("the no-organizations journey requires its run-owned platform-admin fixture");
  }

  await signInWithPassword(page, email, password);
  await page.goto("/admin");
  await expectAuthRoute(page, /\/admin\/?$/, "Global admin without Organizations");
  await waitForLiveViewReady(page, "global admin without Organizations");
  await expect(
    page.getByRole("heading", { name: "What do you need to do?", exact: true }),
  ).toBeVisible();

  const organizationAdminResponse = await page.request.get(
    `${baseURL}/admin/organizations/no-org-proof/users`,
    { maxRedirects: 0 },
  );
  expect(organizationAdminResponse.status()).toBe(404);
  expect([...externalOrigins]).toEqual([]);
});

test("@reactivation returning account can keep its account from the scheduled notice", async ({
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_KEEP_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD;
  const scheduledDate = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_DATE;
  if (
    process.env.SIGRA_GENERATED_AUTH_CORE_MODE !== "live" ||
    !email ||
    !password ||
    !scheduledDate
  ) {
    throw new Error("the generated reactivation journey requires its LiveView fixture host");
  }

  await signInWithPassword(page, email, password);

  // Enter through the ordinary authenticated settings route so the test
  // proves the generated account-active guard, not a forced reactivation URL.
  await page.goto("/users/settings");
  await expectAuthRoute(
    page,
    /\/users\/reactivation\/?$/,
    "active-account guard redirects the scheduled account",
  );
  await waitForLiveViewReady(page);

  await expect(
    page.getByRole("heading", { name: "Your account is scheduled for deletion", exact: true }),
  ).toBeVisible();
  await expect(
    page.getByText(
      `Your account is scheduled for deletion on ${scheduledDate}. Finalization will follow the configured deletion strategy.`,
      { exact: true },
    ),
  ).toBeVisible();
  await expect(
    page.getByText("If you'd like to keep your account, you can cancel the deletion now.", {
      exact: true,
    }),
  ).toBeVisible();

  const keepAccount = page.getByRole("button", {
    name: "Cancel deletion and keep my account",
    exact: true,
  });
  const signOut = page.getByRole("link", {
    name: "I understand, sign me out",
    exact: true,
  });
  await expect(keepAccount).toBeVisible();
  await expect(signOut).toBeVisible();
  await expect(signOut).toHaveCSS("text-decoration-line", "none");
  await signOut.hover();
  await expect(signOut).toHaveCSS("text-decoration-line", "none");
  await keepAccount.focus();
  await expect(keepAccount).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(signOut).toBeFocused();
  await expect
    .poll(() => signOut.evaluate((element) => element.matches(":focus-visible")))
    .toBe(true);
  await assertUniqueIds(page);
  await assertAuthAxe(page, "scheduled reactivation notice");
  await assertReactivationPresentation(page, "scheduled reactivation notice", [
    { role: "button", name: "Cancel deletion and keep my account" },
    { role: "link", name: "I understand, sign me out" },
  ]);

  await keepAccount.focus();
  await keepAccount.press("Enter");
  await expect(page.getByRole("status")).toContainText(
    "Account deletion cancelled. Your account is active again.",
  );
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await expect(page.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
  await expect(page.getByText(/Your account is scheduled for deletion on/)).toHaveCount(0);
  await expect(page.getByRole("button", { name: "Delete my account", exact: true })).toBeVisible();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "reactivation success and active settings");
});

test("@reactivation keyboard sign-out ends the session without cancelling the schedule", async ({
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_SIGNOUT_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD;
  const scheduledDate = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_DATE;
  if (!email || !password || !scheduledDate) {
    throw new Error("the generated sign-out journey requires its run-owned fixture host");
  }

  await signInWithPassword(page, email, password);
  await page.goto("/users/settings");
  await expect(page).toHaveURL(/\/users\/reactivation\/?$/);
  await waitForLiveViewReady(page);
  await expect(
    page.getByText(`Your account is scheduled for deletion on ${scheduledDate}.`, {
      exact: false,
    }),
  ).toBeVisible();

  const signOut = page.getByRole("link", {
    name: "I understand, sign me out",
    exact: true,
  });
  await signOut.focus();
  await expect(signOut).toBeFocused();
  await expect
    .poll(() => signOut.evaluate((element) => element.matches(":focus-visible")))
    .toBe(true);

  const logoutRequest = page.waitForRequest(
    (request) => new URL(request.url()).pathname === "/users/log_out",
  );
  await signOut.press("Enter");
  const logoutSubmission = await logoutRequest;
  expect(logoutSubmission.method()).toBe("POST");
  expect(new URLSearchParams(logoutSubmission.postData() ?? "").get("_method")).toBe("delete");
  await expect(page).toHaveURL(/\/$/);
  await page.goto("/users/settings");
  await expect(page).toHaveURL(/\/users\/log_in\/?$/);
  await expect(page.getByRole("alert")).toContainText("You must log in to access this page.");
  await assertUniqueIds(page);
  await assertAuthAxe(page, "reactivation sign-out confirmation");

  await signInWithPassword(page, email, password);
  await page.goto("/users/settings");
  await expect(page).toHaveURL(/\/users\/reactivation\/?$/);
  await waitForLiveViewReady(page);
  await expect(
    page.getByText(`Your account is scheduled for deletion on ${scheduledDate}.`, {
      exact: false,
    }),
  ).toBeVisible();
  await assertUniqueIds(page);
  await assertAuthAxe(page, "scheduled reactivation after sign-out");
});

test("@reactivation active account recovery and deletion revoke the current settings session", async ({
  page,
}) => {
  const email = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_ACTIVE_EMAIL;
  const password = process.env.SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD;
  if (!email || !password) {
    throw new Error("the generated rejection journey requires its run-owned fixture host");
  }

  await signInWithPassword(page, email, password);
  // Direct entry is diagnostic here: the ordinary authenticated guard must
  // keep an active account on settings and avoid permitting a false cancel.
  const response = await page.goto("/users/reactivation");
  expect(
    response?.status(),
    "active-account recovery must render instead of returning a server error",
  ).toBe(200);
  await waitForLiveViewReady(page);
  await expect(
    page.getByRole("heading", { name: "Your account is active", exact: true }),
  ).toBeVisible();
  await expect(
    page.getByText("Your account is active. No deletion is scheduled.", { exact: true }),
  ).toBeVisible();
  await expect(page.getByRole("button", { name: "Cancel deletion and keep my account" })).toHaveCount(
    0,
  );
  await expect(page.getByText(/scheduled for deletion on unknown/)).toHaveCount(0);

  const settingsLink = page.getByRole("link", {
    name: "Continue to account settings",
    exact: true,
  });
  await assertUniqueIds(page);
  await assertAuthAxe(page, "active-account reactivation guidance");
  await assertReactivationPresentation(page, "active-account reactivation guidance", [
    { role: "link", name: "Continue to account settings" },
  ]);
  await settingsLink.focus();
  await settingsLink.press("Enter");
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await expect(page.getByRole("heading", { name: "Account Settings", exact: true })).toBeVisible();
  await expect(page.getByRole("button", { name: "Delete my account", exact: true })).toBeVisible();
  await expect(page.getByText(/Your account is scheduled for deletion on/)).toHaveCount(0);
  await assertUniqueIds(page);
  await assertAuthAxe(page, "active account settings after recovery guidance");

  const deleteButton = page.getByRole("button", { name: "Delete my account", exact: true });
  page.once("dialog", async (dialog) => {
    expect(dialog.message()).toContain("all sessions will be signed out");
    await dialog.accept();
  });
  await deleteButton.click();
  await expect(page).toHaveURL(/\/users\/sudo\?/);
  await expect(page.getByRole("heading", { name: "Re-enter your password", exact: true })).toBeVisible();
  const sudoPassword = page.getByLabel("Password", { exact: true });
  await sudoPassword.fill(password);
  await page.getByRole("button", { name: "Confirm password", exact: true }).press("Enter");
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await expect(page.getByRole("status")).toContainText("Password confirmed.");

  // Scheduling revokes every session. End this connected LiveView so it
  // cannot keep using its old assigns to cancel deletion.
  const confirmedDeleteButton = page.getByRole("button", {
    name: "Delete my account",
    exact: true,
  });
  page.once("dialog", async (dialog) => {
    expect(dialog.message()).toContain("all sessions will be signed out");
    await dialog.accept();
  });
  await confirmedDeleteButton.click();
  await expectAuthRoute(
    page,
    /\/users\/log_in\/?$/,
    "Scheduling account deletion ends the current settings session",
  );
  await expect(page.getByRole("status")).toContainText("Your account is scheduled for deletion");
  await page.goto("/users/settings");
  await expectAuthRoute(page, /\/users\/log_in\/?$/, "Scheduled account cannot reuse its old session");

  // A fresh login creates a new session, then the active-account guard sends
  // the scheduled user to the dedicated reactivation journey.
  await signInWithPassword(page, email, password);
  await page.goto("/users/settings");
  await expectAuthRoute(
    page,
    /\/users\/reactivation\/?$/,
    "fresh password sign-in to scheduled account reactivation",
  );
  await waitForLiveViewReady(page);
  await expect(
    page.getByRole("heading", { name: "Your account is scheduled for deletion", exact: true }),
  ).toBeVisible();

  await page.getByRole("button", { name: "Cancel deletion and keep my account" }).click();
  await expect(page).toHaveURL(/\/users\/settings\/?$/);
  await expect(page.getByRole("status")).toContainText(
    "Account deletion cancelled. Your account is active again.",
  );
});
