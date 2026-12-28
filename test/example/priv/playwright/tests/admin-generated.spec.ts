import { test, expect, type Page, type TestInfo } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";
import { captureAdminCheckpoint } from "../helpers/adminArtifacts";
import { adminUsersEmailLocator } from "../helpers/adminUsersIndex";
import { hexToRgbString, tokenValue } from "../helpers/brandSource";
import { TEST_PASSWORD } from "../helpers/fixtures";
import {
  assertGeneratedSignInFields,
  assertGeneratedSignInReflow,
} from "../helpers/generatedAuthSignIn";

// Generated-host admin and adopter-experience parity smoke.
//
// Per D-03, D-05, D-17, D-20, D-21, D-24, and D-25 this spec stays narrow and
// deterministic. It proves installer/template/runtime parity for the shipped
// admin seams ONLY:
//
//   * shell render on desktop and mobile,
//   * visible scope labels (Global + organization name),
//   * admin navigation presence (desktop sidebar + mobile bottom nav),
//   * allowed organization access (200 + scope label + org-scoped admin content),
//   * denied global admin access (403 + explicit copy),
//   * not-found out-of-scope organization access (404 + explicit copy).
//
// Broader negative-case matrices, sensitive-mutation guards, filter
// permutations, and example-app workflow depth stay outside this spec — they
// are owned by `test/sigra/**`, `test/example/test/**`, and the example-app
// Playwright behavior suite (D-06, D-07, D-15, D-18).

const platformAdminEmail =
  process.env.SIGRA_PLATFORM_ADMIN_EMAIL ?? "platform-admin@example.test";
const orgAdminEmail =
  process.env.SIGRA_ORG_ADMIN_EMAIL ?? "org-admin@example.test";
const adminPassword = process.env.SIGRA_ADMIN_PASSWORD ?? TEST_PASSWORD;
const allowedOrgSlug = process.env.SIGRA_ALLOWED_ORG_SLUG ?? "allowed-org";
const allowedOrgName = process.env.SIGRA_ALLOWED_ORG_NAME ?? "Allowed Org";
const otherOrgSlug = process.env.SIGRA_OTHER_ORG_SLUG ?? "other-scope";
const impersonationTargetEmail =
  process.env.SIGRA_IMPERSONATION_TARGET_EMAIL ??
  "impersonation-target@example.test";
const generatedAuthEmail =
  process.env.SIGRA_GENERATED_AUTH_EMAIL ?? "generated-passkey@example.test";
const generatedAuthPassword =
  process.env.SIGRA_GENERATED_AUTH_PASSWORD ?? TEST_PASSWORD;

const DESKTOP_VIEWPORT = { width: 1280, height: 900 };
const MOBILE_VIEWPORT = { width: 390, height: 844 };

type GeneratedCredentialOutcome =
  | "canceled"
  | "unsupported"
  | "timeout"
  | "generic"
  | "pending";

type GeneratedAuthTestWindow = Window & {
  __sigraCredentialEntry?: string;
  __sigraCancelCredential?: () => void;
};

async function installGeneratedCredentialOutcome(
  page: Page,
  outcome: GeneratedCredentialOutcome,
) {
  await page.addInitScript((kind: GeneratedCredentialOutcome) => {
    if (window.PublicKeyCredential) {
      Object.defineProperty(window.PublicKeyCredential, "isConditionalMediationAvailable", {
        configurable: true,
        value: async () => false,
      });
    }

    const testWindow = window as GeneratedAuthTestWindow;
    const credentialContainer = navigator.credentials as CredentialsContainer;
    if (kind === "pending") {
      Object.defineProperty(credentialContainer, "get", {
        configurable: true,
        value: () =>
          new Promise<never>((_resolve, reject) => {
            testWindow.__sigraCredentialEntry = "entered";
            testWindow.__sigraCancelCredential = () =>
              reject(
                new DOMException(
                  "The user canceled the request.",
                  "NotAllowedError",
                ),
              );
          }),
      });
      return;
    }

    const errors = {
      canceled: ["NotAllowedError", "The user canceled the request."],
      unsupported: ["NotSupportedError", "Passkeys are unavailable in this browser."],
      timeout: ["TimeoutError", "The passkey request timed out."],
      generic: ["Error", "The credential provider failed."],
    } as const;
    const [name, message] = errors[kind];
    Object.defineProperty(credentialContainer, "get", {
      configurable: true,
      value: async () => {
        if (kind === "generic") throw new Error(message);
        throw new DOMException(message, name);
      },
    });
  }, outcome);
}

async function assertGeneratedAuthAxe(page: Page, interaction: string) {
  const { violations } = await new AxeBuilder({ page })
    .include("main.sigra-auth")
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
    .analyze();
  expect(
    violations,
    `${interaction} generated auth axe violations: ${JSON.stringify(violations).slice(0, 2000)}`,
  ).toHaveLength(0);
}

async function assertConfiguredPasskeyAlternates(page: Page) {
  const fields = [
    {
      form: "#magic_link_form",
      label: "Email for sign-in link",
      id: "magic_link_email",
    },
    { form: "#login_form", label: "Email", id: "login_email" },
    { form: "#login_form", label: "Password", id: "login_form_password" },
    { form: "#login_form", label: "Keep me signed in" },
  ];
  const workForm = page.locator("#enterprise_login_form");
  const workFormCount = await workForm.count();
  expect(workFormCount, "generated work sign-in is either absent or one form").toBeLessThanOrEqual(1);

  if (workFormCount === 1) {
    fields.push({
      form: "#enterprise_login_form",
      label: "Work email",
      id: "enterprise_login_email",
    });
    const action = await workForm.getAttribute("action");
    expect(action).toBeTruthy();
    expect(new URL(action!, page.url()).origin).toBe(new URL(page.url()).origin);
    expect(new URL(action!, page.url()).pathname).toBe("/users/log_in");
  }

  await assertGeneratedSignInFields(page, fields);
  return workFormCount === 1;
}

async function waitForLiveViewReady(page: Page) {
  await page.waitForSelector("[data-phx-session].phx-connected", {
    state: "attached",
  });
}

async function confirmSudo(page: Page, password: string) {
  await expect(page).toHaveURL(/\/users\/sudo\?/);
  // Ratified copy per installer template sudo_html.ex and example sudo_html.ex.
  // The old heading was stale; reconciled to "Re-enter your password" (Phase 208.1-02).
  await expect(
    page.getByRole("heading", { name: "Re-enter your password" }),
  ).toBeVisible();
  await page.fill('input[name="sudo[password]"]', password);
  await page.getByRole("button", { name: "Confirm password" }).click();
}

/** Admin shell chrome (avoids inner LiveView `<header>` on nested admin pages). */
function adminShellHeader(page: Page) {
  return page.locator("section.sg-admin-shell > header.sg-admin-topbar");
}

async function logIn(
  page: Parameters<typeof test>[0]["page"],
  email: string,
  password: string,
) {
  await page.goto("/users/log_in");
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
  await page.locator("details.sigra-auth-disclosure > summary").click();
  const passwordForm = page.locator("#login_form");
  await passwordForm.getByLabel("Email", { exact: true }).fill(email);
  await passwordForm.getByLabel("Password", { exact: true }).fill(password);
  await passwordForm
    .getByRole("button", { name: "Sign in with password" })
    .click();
  await expect(page).not.toHaveURL(/\/users\/log_in(\?|$)/);
}

test.describe("@generated-passkeys-on", () => {
  test("generated passkey sign-in tries the untouched primary action", async ({
    page,
  }) => {
    await installGeneratedCredentialOutcome(page, "canceled");

    await page.goto("/users/log_in");
    await expect(page.getByRole("heading", { name: "Sign in", exact: true })).toBeVisible();

    const primaryAction = page.getByRole("button", {
      name: "Continue with a passkey",
      exact: true,
    });
    const alternatives = page.locator("details.sigra-auth-disclosure");
    const summary = alternatives.locator(":scope > summary");
    await expect(primaryAction).toBeVisible();
    await expect(summary).toBeVisible();
    await expect(summary).toHaveText("Other ways to sign in");
    await expect(alternatives).not.toHaveAttribute("open", "");
    await expect(page.locator("#login_email")).toHaveValue("");
    await expect(page.locator("#login_form input[type='password']")).toHaveValue("");
    await expect(page.locator("#magic_link_email")).toHaveValue("");

    const optionsPath = "/users/log_in/passkey/options";
    const origin = new URL(page.url()).origin;
    const isOptionsRequest = (request: { url(): string; method(): string }) => {
      const url = new URL(request.url());
      return (
        url.origin === origin &&
        url.pathname === optionsPath &&
        request.method() === "POST"
      );
    };
    const optionsRequests: string[] = [];
    page.on("request", (request) => {
      if (isOptionsRequest(request)) optionsRequests.push(request.url());
    });

    const [optionsRequest, optionsResponse] = await Promise.all([
      page.waitForRequest(isOptionsRequest),
      page.waitForResponse((response) => isOptionsRequest(response.request())),
      primaryAction.click(),
    ]);

    expect(optionsRequests).toHaveLength(1);
    expect(optionsRequest.postDataJSON()).toEqual({});
    expect(optionsResponse.status()).toBe(200);
    const body = await optionsResponse.json();
    expect(body.options.challenge).toEqual(expect.any(String));
    expect(body.options.challenge.length).toBeGreaterThan(0);
    expect(body.options.allowCredentials).toEqual([]);

    const status = page.locator("[data-passkey-login-status]");
    await expect(status).toBeVisible();
    await expect(status).toHaveAttribute("aria-live", "polite");
    await expect(status).toHaveAttribute("data-passkey-status", "canceled");
    await expect(status).toHaveText("Passkey sign-in was canceled.");
    await expect(page).toHaveURL(/\/users\/log_in$/);
    await expect(primaryAction).toBeVisible();
    await expect(page.getByText("Welcome!", { exact: true })).toHaveCount(0);

    const details = page.locator("details.sigra-auth-disclosure");
    await details.locator(":scope > summary").click();
    await expect(details).toHaveAttribute("open", "");
    await assertConfiguredPasskeyAlternates(page);
    await assertGeneratedAuthAxe(page, "canceled");

    const passwordForm = page.locator("#login_form");
    const email = passwordForm.getByLabel("Email", { exact: true });
    const password = passwordForm.getByLabel("Password", { exact: true });
    const submit = passwordForm.getByRole("button", {
      name: "Sign in with password",
      exact: true,
    });
    await submit.click();
    await expect(email).toBeFocused();
    await email.fill(generatedAuthEmail);
    await password.fill(generatedAuthPassword);
    const [loginResponse] = await Promise.all([
      page.waitForResponse(
        (response) =>
          response.request().method() === "POST" &&
          new URL(response.url()).pathname === "/users/log_in",
      ),
      submit.click(),
    ]);
    expect(loginResponse.status()).toBe(302);
    await expect(page).toHaveURL(/\/$/);
    await page.goto("/users/log_in");
    await expect(page).toHaveURL(/\/$/);
  });

  test("unavailable passkey sign-in can recover with the confirmed password account", async ({
    page,
  }) => {
    await installGeneratedCredentialOutcome(page, "unsupported");

    await page.goto("/users/log_in");
    const primaryAction = page.getByRole("button", {
      name: "Continue with a passkey",
      exact: true,
    });
    const [optionsResponse] = await Promise.all([
      page.waitForResponse((response) =>
        response.request().method() === "POST" &&
        new URL(response.url()).pathname === "/users/log_in/passkey/options",
      ),
      primaryAction.click(),
    ]);
    expect(optionsResponse.status()).toBe(200);

    const status = page.locator("[data-passkey-login-status]");
    await expect(status).toHaveAttribute("aria-live", "polite");
    await expect(status).toHaveAttribute("data-passkey-status", "unsupported");
    await expect(status).toHaveText("Passkeys aren't available in this browser.");

    const details = page.locator("details.sigra-auth-disclosure");
    const summary = details.locator(":scope > summary");
    await expect(details).not.toHaveAttribute("open", "");
    await summary.click();
    await expect(details).toHaveAttribute("open", "");
    await assertConfiguredPasskeyAlternates(page);
    await assertGeneratedAuthAxe(page, "unsupported");

    const passwordForm = page.locator("#login_form");
    const email = passwordForm.getByLabel("Email", { exact: true });
    const password = passwordForm.getByLabel("Password", { exact: true });
    const submit = passwordForm.getByRole("button", {
      name: "Sign in with password",
      exact: true,
    });

    await submit.click();
    await expect(email).toBeFocused();
    await email.fill(generatedAuthEmail);
    await password.fill("wrong-password-for-feedback-check");
    const [invalidLoginResponse] = await Promise.all([
      page.waitForResponse(
        (response) =>
          response.request().method() === "POST" &&
          new URL(response.url()).pathname === "/users/log_in",
      ),
      submit.click(),
    ]);
    expect(invalidLoginResponse.status()).toBe(302);
    await expect(page).toHaveURL(/\/users\/log_in$/);
    await expect(page.getByRole("alert")).toContainText("Invalid email or password");

    await summary.click();
    await expect(details).toHaveAttribute("open", "");
    const returnedPasswordForm = page.locator("#login_form");
    const returnedEmail = returnedPasswordForm.getByLabel("Email", { exact: true });
    const returnedPassword = returnedPasswordForm.getByLabel("Password", { exact: true });
    const returnedSubmit = returnedPasswordForm.getByRole("button", {
      name: "Sign in with password",
      exact: true,
    });
    await returnedEmail.fill(generatedAuthEmail);
    await returnedPassword.fill(generatedAuthPassword);
    const [loginResponse] = await Promise.all([
      page.waitForResponse(
        (response) =>
          response.request().method() === "POST" &&
          new URL(response.url()).pathname === "/users/log_in",
      ),
      returnedSubmit.click(),
    ]);
    expect(loginResponse.status()).toBe(302);

    await expect(page).toHaveURL(/\/$/);
    await page.goto("/users/log_in");
    await expect(page).toHaveURL(/\/$/);
  });

  test("keyboard disclosure order supports recovery after a canceled passkey", async ({
    page,
  }) => {
    await installGeneratedCredentialOutcome(page, "canceled");
    await page.goto("/users/log_in");

    const primaryAction = page.getByRole("button", {
      name: "Continue with a passkey",
      exact: true,
    });
    const details = page.locator("details.sigra-auth-disclosure");
    const summary = details.locator(":scope > summary");
    await expect(primaryAction).toBeVisible();
    await expect(details).not.toHaveAttribute("open", "");
    await assertGeneratedSignInFields(page, []);

    await page.keyboard.press("Tab");
    await expect(page.getByRole("link", { name: "Create an account", exact: true })).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(primaryAction).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(summary).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(details).toHaveAttribute("open", "");

    const hasWorkSignIn = await assertConfiguredPasskeyAlternates(page);
    const methodOrder = [
      page.getByLabel("Email for sign-in link", { exact: true }),
      page.getByRole("button", { name: "Email me a sign-in link", exact: true }),
      page.getByLabel("Email", { exact: true }),
      page.getByLabel("Password", { exact: true }),
      page.getByRole("checkbox", { name: "Keep me signed in", exact: true }),
      page.getByRole("button", { name: "Sign in with password", exact: true }),
    ];
    if (hasWorkSignIn) {
      methodOrder.push(
        page.getByLabel("Work email", { exact: true }),
        page.getByRole("button", { name: "Continue with work sign-in", exact: true }),
      );
    }

    for (const control of methodOrder) {
      await page.keyboard.press("Tab");
      await expect(details).toHaveAttribute("open", "");
      await expect(control).toBeFocused();
    }
    for (const control of methodOrder.slice(0, -1).reverse()) {
      await page.keyboard.press("Shift+Tab");
      await expect(control).toBeFocused();
    }
    await page.keyboard.press("Shift+Tab");
    await expect(summary).toBeFocused();
    await page.keyboard.press("Space");
    await expect(details).not.toHaveAttribute("open", "");
    await assertGeneratedSignInFields(page, []);

    await page.keyboard.press("Shift+Tab");
    await expect(primaryAction).toBeFocused();
    const [optionsResponse] = await Promise.all([
      page.waitForResponse((response) =>
        response.request().method() === "POST" &&
        new URL(response.url()).pathname === "/users/log_in/passkey/options",
      ),
      page.keyboard.press("Enter"),
    ]);
    expect(optionsResponse.status()).toBe(200);

    const status = page.locator("[data-passkey-login-status]");
    await expect(status).toHaveAttribute("data-passkey-status", "canceled");
    await expect(status).toHaveText("Passkey sign-in was canceled.");
    await assertGeneratedAuthAxe(page, "canceled");
    await assertGeneratedSignInReflow(page);

    await page.keyboard.press("Tab");
    await expect(summary).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(details).toHaveAttribute("open", "");
    await assertConfiguredPasskeyAlternates(page);

    const linkEmail = page.getByLabel("Email for sign-in link", { exact: true });
    const linkSubmit = page.getByRole("button", {
      name: "Email me a sign-in link",
      exact: true,
    });
    const passwordEmail = page.getByLabel("Email", { exact: true });
    const passwordField = page.getByLabel("Password", { exact: true });
    const passwordSubmit = page.getByRole("button", {
      name: "Sign in with password",
      exact: true,
    });

    await page.keyboard.press("Tab");
    await expect(linkEmail).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(linkSubmit).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(passwordEmail).toBeFocused();
    await page.keyboard.type(generatedAuthEmail);
    await page.keyboard.press("Tab");
    await expect(passwordField).toBeFocused();
    await page.keyboard.type(generatedAuthPassword);
    await page.keyboard.press("Tab");
    await page.keyboard.press("Tab");
    await expect(passwordSubmit).toBeFocused();

    const [loginResponse] = await Promise.all([
      page.waitForResponse(
        (response) =>
          response.request().method() === "POST" &&
          new URL(response.url()).pathname === "/users/log_in",
      ),
      page.keyboard.press("Enter"),
    ]);
    expect(loginResponse.status()).toBe(302);
    await expect(page).toHaveURL(/\/$/);
    await page.goto("/users/log_in");
    await expect(page).toHaveURL(/\/$/);
  });

  test("a pending passkey attempt leaves the native alternate disclosure usable", async ({
    page,
  }) => {
    await installGeneratedCredentialOutcome(page, "pending");
    await page.goto("/users/log_in");

    const primaryAction = page.getByRole("button", {
      name: "Continue with a passkey",
      exact: true,
    });
    const optionsResponse = page.waitForResponse(
      (response) =>
        response.request().method() === "POST" &&
        new URL(response.url()).pathname === "/users/log_in/passkey/options",
    );
    await primaryAction.click();
    expect((await optionsResponse).status()).toBe(200);
    await page.waitForFunction(
      () => (window as GeneratedAuthTestWindow).__sigraCredentialEntry === "entered",
    );

    const status = page.locator("[data-passkey-login-status]");
    await expect(status).toHaveAttribute("aria-live", "polite");
    await expect(status).toHaveText("");
    const details = page.locator("details.sigra-auth-disclosure");
    const summary = details.locator(":scope > summary");
    await expect(details).not.toHaveAttribute("open", "");
    await summary.click();
    await expect(details).toHaveAttribute("open", "");
    await assertConfiguredPasskeyAlternates(page);
    await page.evaluate(() => {
      (window as GeneratedAuthTestWindow).__sigraCancelCredential?.();
    });
    await expect(status).toHaveAttribute("data-passkey-status", "canceled");
    await expect(status).toHaveText("Passkey sign-in was canceled.");
  });

  test("timeout and generic passkey failures keep their established status copy", async ({
    browser,
  }) => {
    const failures = [
      {
        kind: "timeout" as const,
        status: "timeout",
        message: "That passkey request timed out.",
      },
      {
        kind: "generic" as const,
        status: "error",
        message: "We couldn't finish passkey sign-in. Try again or use another way to continue.",
      },
    ];

    for (const failure of failures) {
      const context = await browser.newContext();
      try {
        const page = await context.newPage();
        await installGeneratedCredentialOutcome(page, failure.kind);
        await page.goto("/users/log_in");
        const primaryAction = page.getByRole("button", {
          name: "Continue with a passkey",
          exact: true,
        });
        const [optionsResponse] = await Promise.all([
          page.waitForResponse(
            (response) =>
              response.request().method() === "POST" &&
              new URL(response.url()).pathname === "/users/log_in/passkey/options",
          ),
          primaryAction.click(),
        ]);
        expect(optionsResponse.status()).toBe(200);

        const status = page.locator("[data-passkey-login-status]");
        await expect(status).toHaveAttribute("aria-live", "polite");
        await expect(status).toHaveAttribute("data-passkey-status", failure.status);
        await expect(status).toHaveText(failure.message);
      } finally {
        await context.close();
      }
    }
  });

  test("passkey recovery stays readable with Light, Dark, and System themes", async ({
    browser,
  }) => {
    const themes = [
      { name: "light", colorScheme: "light" as const },
      { name: "dark", colorScheme: "dark" as const },
      { name: "system", colorScheme: "dark" as const },
    ];
    const foregrounds: Record<string, string> = {};

    for (const theme of themes) {
      const context = await browser.newContext({ colorScheme: theme.colorScheme });
      try {
        const page = await context.newPage();
        await installGeneratedCredentialOutcome(page, "generic");
        await page.goto("/users/log_in");
        const authRoot = page.locator("main.sigra-auth");
        await authRoot.evaluate((root, value) => root.setAttribute("data-theme", value), theme.name);
        await expect(authRoot).toHaveAttribute("data-theme", theme.name);

        await page.getByRole("button", {
          name: "Continue with a passkey",
          exact: true,
        }).click();
        const status = page.locator("[data-passkey-login-status]");
        await expect(status).toHaveAttribute("data-passkey-status", "error");
        await expect(status).toHaveText(
          "We couldn't finish passkey sign-in. Try again or use another way to continue.",
        );

        const foreground = await authRoot.evaluate(
          (root) => getComputedStyle(root).color,
        );
        foregrounds[theme.name] = foreground;
        await authRoot.locator(".sigra-auth__product").evaluate((product) => {
          product.textContent =
            "Northshore Cooperative Identity Service for Distributed Research and Community Access";
        });
        const details = authRoot.locator("details.sigra-auth-disclosure");
        await details.locator(":scope > summary").click();
        await expect(details).toHaveAttribute("open", "");
        await assertConfiguredPasskeyAlternates(page);
        await page.keyboard.press("Tab");
        await expect(page.getByLabel("Email for sign-in link", { exact: true })).toBeFocused();
        await assertGeneratedSignInReflow(page);
      } finally {
        await context.close();
      }
    }

    expect(foregrounds.light).not.toBe(foregrounds.dark);
    expect(foregrounds.system).toBe(foregrounds.dark);
  });
});

type ThemeAttribute = "light" | "dark" | null;

// Set (or remove) the attribute the shell's inline script maintains on <html>.
// Leaves data-sg-admin-theme-preference alone, so the active theme-switch
// segment stays the one the page loaded with.
async function setThemeAttribute(page: Page, value: ThemeAttribute) {
  await page.evaluate((next) => {
    if (next === null) {
      document.documentElement.removeAttribute("data-sg-admin-theme");
    } else {
      document.documentElement.setAttribute("data-sg-admin-theme", next);
    }
  }, value);
}

async function shellToken(page: Page, name: string) {
  return page.evaluate((token) => {
    const shell = document.querySelector(".sg-admin-shell");
    return shell
      ? getComputedStyle(shell).getPropertyValue(token).trim()
      : "";
  }, name);
}

// The active segment is the button whose data-theme-value equals the
// preference the shell loaded with. Its fill is --sg-logo-rail-accent, which is
// the same colour whichever theme is shown. Its text depends on the theme that
// is shown: --sg-color-ink when light is shown, and --sg-color-on-brand-solid
// (the dark ink) when dark is shown, whether dark comes from the explicit
// attribute or from the system scheme. Both are read from the shipped template
// stylesheet when the check runs, so this spec keeps no copy of a token value
// and a missing token fails the test instead of passing it.
function activeSwitchExpectation(state: string) {
  const darkShown = state.includes("dark");
  return {
    background: hexToRgbString(tokenValue("light", "--sg-logo-rail-accent")),
    text: darkShown
      ? hexToRgbString(tokenValue("dark", "--sg-color-on-brand-solid"))
      : hexToRgbString(tokenValue("light", "--sg-color-ink")),
  };
}

// The lockup fade and the switch tone change are 140ms transitions, so three
// seconds is generous for a pass and keeps a red run (every soft assertion
// timing out) inside the test timeout.
const THEME_RULE_TIMEOUT = { timeout: 3_000 };

async function expectLockups(
  page: Page,
  light: "0" | "1",
  dark: "0" | "1",
  state: string,
) {
  await expect
    .soft(
      page.locator(".sg-brand-mark__image--light"),
      `${state}: light lockup opacity`,
    )
    .toHaveCSS("opacity", light, THEME_RULE_TIMEOUT);
  await expect
    .soft(
      page.locator(".sg-brand-mark__image--dark"),
      `${state}: dark lockup opacity`,
    )
    .toHaveCSS("opacity", dark, THEME_RULE_TIMEOUT);
}

async function expectActiveSwitchColours(page: Page, state: string) {
  const preference = await page.evaluate(() =>
    document.documentElement.getAttribute("data-sg-admin-theme-preference"),
  );
  expect(preference, "shell inline script set a theme preference").toBeTruthy();
  const active = page.locator(
    `.sg-theme-switch__button[data-theme-value="${preference}"]`,
  );
  const expected = activeSwitchExpectation(state);
  await expect
    .soft(active, `${state}: active theme-switch background`)
    .toHaveCSS("background-color", expected.background, THEME_RULE_TIMEOUT);
  await expect
    .soft(active, `${state}: active theme-switch text`)
    .toHaveCSS("color", expected.text, THEME_RULE_TIMEOUT);
}

async function expectShellSurfaceTokens(page: Page, state: string) {
  const surface = await page.locator(".sg-admin-shell").evaluate((shell) => {
    const shellStyle = getComputedStyle(shell);
    const probe = document.createElement("div");
    probe.style.position = "fixed";
    probe.style.opacity = "0";
    probe.style.backgroundColor = shellStyle.getPropertyValue("--sg-color-subtle").trim();
    probe.style.color = shellStyle.getPropertyValue("--sg-color-ink").trim();
    document.body.append(probe);

    const actualBackground = shellStyle.backgroundColor;
    const actualColor = shellStyle.color;
    const expectedBackground = getComputedStyle(probe).backgroundColor;
    const expectedColor = getComputedStyle(probe).color;
    probe.remove();

    return { actualBackground, actualColor, expectedBackground, expectedColor };
  });

  expect.soft(surface.actualBackground, state + ": shell background matches --sg-color-subtle").toBe(
    surface.expectedBackground,
  );
  expect.soft(surface.actualColor, state + ": shell foreground matches --sg-color-ink").toBe(
    surface.expectedColor,
  );
}

async function assertShippedThemeRules(page: Page, testInfo: TestInfo) {
  // System scheme: light, no explicit attribute (the first-visit default).
  await page.emulateMedia({ colorScheme: "light" });
  await setThemeAttribute(page, null);
  await expectLockups(page, "1", "0", "system light");
  await expectActiveSwitchColours(page, "system light");
  await expectShellSurfaceTokens(page, "system light");

  // Explicit Light attribute.
  await setThemeAttribute(page, "light");
  await expectLockups(page, "1", "0", "explicit light");
  await expectActiveSwitchColours(page, "explicit light");
  await expectShellSurfaceTokens(page, "explicit light");
  const lightPanel = await shellToken(page, "--sg-color-panel");
  await page.screenshot({ path: testInfo.outputPath("admin-light.png") });

  // Explicit Dark attribute flips the lockups and resolves different tokens.
  await setThemeAttribute(page, "dark");
  await expectLockups(page, "0", "1", "explicit dark");
  await expectActiveSwitchColours(page, "explicit dark");
  await expectShellSurfaceTokens(page, "explicit dark");
  const darkPanel = await shellToken(page, "--sg-color-panel");
  expect
    .soft(lightPanel, "explicit light resolves --sg-color-panel")
    .not.toBe("");
  expect
    .soft(darkPanel, "explicit dark resolves --sg-color-panel")
    .not.toBe("");
  expect
    .soft(
      darkPanel,
      "explicit dark and explicit light resolve different --sg-color-panel",
    )
    .not.toBe(lightPanel);
  await page.screenshot({ path: testInfo.outputPath("admin-dark.png") });

  // No attribute under a dark system scheme: the prefers-color-scheme pair.
  await setThemeAttribute(page, null);
  await page.emulateMedia({ colorScheme: "dark" });
  await expectLockups(page, "0", "1", "system dark");
  await expectActiveSwitchColours(page, "system dark");
  await expectShellSurfaceTokens(page, "system dark");
  await expect(page.locator(".sg-admin-shell")).toBeVisible();
  await expect(page.locator(".sg-admin-content")).toBeVisible();
  await expect(
    page.getByRole("heading", { name: "What do you need to do?" }),
  ).toBeVisible();
  await page.evaluate(
    () => new Promise<void>((resolve) => requestAnimationFrame(() => requestAnimationFrame(() => resolve()))),
  );
  await page.screenshot({
    path: testInfo.outputPath("admin-system-dark.png"),
    animations: "disabled",
  });

  // Leave the page as it was loaded for the checks that follow.
  await page.emulateMedia({ colorScheme: null });
  await setThemeAttribute(page, null);
}

test("generated auth shell communicates hierarchy and survives theme and reflow states", async ({
  page,
}, testInfo) => {
  await page.setViewportSize(DESKTOP_VIEWPORT);
  await page.goto("/users/log_in");

  await expect(page.getByRole("heading", { name: "Sign in", exact: true })).toBeVisible();
  await expect(page.locator("body")).not.toContainText(/\b(?:Sigra|Kiln)\b/i);
  const primaryEmail = page.getByLabel("Email for sign-in link", { exact: true });
  const primaryAction = page.getByRole("button", {
    name: "Email me a sign-in link",
    exact: true,
  });
  await expect(primaryEmail).toBeVisible();
  await expect(primaryEmail).toHaveValue("");
  await expect(primaryAction).toBeVisible();
  await expect(
    page.getByRole("button", { name: "Continue with a passkey", exact: true }),
  ).toHaveCount(0);

  const alternatives = page.locator("details.sigra-auth-disclosure");
  await expect(alternatives).not.toHaveAttribute("open", "");
  const alternativesSummary = alternatives.locator(":scope > summary");
  await expect(alternativesSummary).toHaveText("Other ways to sign in");
  const primaryFields = [
    { form: "#magic_link_form", label: "Email for sign-in link", id: "magic_link_email" },
  ];
  await assertGeneratedSignInFields(page, primaryFields);
  await expect(page.locator("#login_form")).toBeHidden();
  await expect(page.locator("#enterprise_login_form")).toBeHidden();

  const firstTimeTabOrder = [
    page.getByRole("link", { name: "Create an account", exact: true }),
    primaryEmail,
    primaryAction,
    alternativesSummary,
  ];
  for (const control of firstTimeTabOrder) {
    await page.keyboard.press("Tab");
    await expect(control).toBeFocused();
  }
  await expect(alternativesSummary).toBeFocused();
  await expect(alternativesSummary).not.toHaveCSS("box-shadow", "none");
  await page.keyboard.press("Enter");
  await expect(alternatives).toHaveAttribute("open", "");
  await expect(alternativesSummary).toBeFocused();

  const alternateFields = [
    ...primaryFields,
    { form: "#login_form", label: "Email", id: "login_email" },
    { form: "#login_form", label: "Password", id: "login_form_password" },
    { form: "#login_form", label: "Keep me signed in" },
    { form: "#enterprise_login_form", label: "Work email", id: "enterprise_login_email" },
  ];
  await assertGeneratedSignInFields(page, alternateFields);
  await expect(
    page.getByRole("button", { name: "Sign in with password" }),
  ).toBeVisible();
  await expect(
    page.getByRole("heading", { name: "Work sign-in" }),
  ).toBeVisible();

  const disclosedTabOrder = [
    page.getByLabel("Email", { exact: true }),
    page.getByLabel("Password", { exact: true }),
    page.getByRole("checkbox", { name: "Keep me signed in", exact: true }),
    page.getByRole("button", { name: "Sign in with password", exact: true }),
    page.getByLabel("Work email", { exact: true }),
    page.getByRole("button", { name: "Continue with work sign-in", exact: true }),
  ];
  for (const control of disclosedTabOrder) {
    await page.keyboard.press("Tab");
    await expect(alternatives).toHaveAttribute("open", "");
    await expect(control).toBeFocused();
  }
  for (const control of disclosedTabOrder.slice(0, -1).reverse()) {
    await page.keyboard.press("Shift+Tab");
    await expect(control).toBeFocused();
  }
  await page.keyboard.press("Shift+Tab");
  await expect(alternativesSummary).toBeFocused();
  await page.keyboard.press("Space");
  await expect(alternatives).not.toHaveAttribute("open", "");
  await expect(alternativesSummary).toBeFocused();
  await assertGeneratedSignInFields(page, primaryFields);
  await expect(page.getByLabel("Email", { exact: true })).toBeHidden();
  await expect(page.getByLabel("Password", { exact: true })).toBeHidden();
  await expect(page.getByLabel("Work email", { exact: true })).toBeHidden();

  // Reopen for the retained theme, reflow, screenshot, and post-disclosure axe checks.
  await expect(page).toHaveURL(/\/users\/log_in$/);
  await expect(alternativesSummary).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(alternatives).toHaveAttribute("open", "");

  const authAssetBudget = await page.evaluate(() => {
    const entries = performance
      .getEntriesByType("resource")
      .filter((entry) => new URL(entry.name).pathname.endsWith("/sigra_auth.css")) as PerformanceResourceTiming[];

    return {
      count: entries.length,
      decodedBytes: entries.reduce((sum, entry) => sum + entry.decodedBodySize, 0),
    };
  });
  expect(authAssetBudget.count).toBe(1);
  expect(authAssetBudget.decodedBytes).toBeLessThanOrEqual(35_000);

  const authRoot = page.locator("main.sigra-auth");
  await expect(authRoot).toHaveAttribute("data-theme", "system");
  await page.emulateMedia({ reducedMotion: "reduce" });

  const themeSnapshot = async (theme: "light" | "dark" | "system") => {
    await authRoot.evaluate((element, value) => {
      element.setAttribute("data-theme", value);
    }, theme);

    return authRoot.evaluate((element) => {
      const style = getComputedStyle(element);
      return {
        background: style.getPropertyValue("--sigra-auth-bg").trim(),
        colorScheme: style.colorScheme,
      };
    });
  };

  const light = await themeSnapshot("light");
  await captureAdminCheckpoint(page, testInfo, {
    name: "auth-login-light-desktop",
    prefix: "auth",
  });
  const dark = await themeSnapshot("dark");
  expect(light.colorScheme).toBe("light");
  expect(dark.colorScheme).toBe("dark");
  expect(dark.background).not.toBe(light.background);

  await page.emulateMedia({ colorScheme: "dark", reducedMotion: "reduce" });
  const systemDark = await themeSnapshot("system");
  expect(systemDark.colorScheme).toBe("dark");
  await captureAdminCheckpoint(page, testInfo, {
    name: "auth-login-system-dark-desktop",
    prefix: "auth",
  });
  const reducedTransitionSeconds = await page
    .getByRole("button", { name: "Email me a sign-in link" })
    .evaluate((element) => parseFloat(getComputedStyle(element).transitionDuration));
  expect(reducedTransitionSeconds).toBeLessThanOrEqual(0.001);

  const { violations } = await new AxeBuilder({ page })
    .include("main.sigra-auth")
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
    .analyze();
  expect(
    violations,
    `generated auth post-disclosure axe violations: ${JSON.stringify(violations).slice(0, 2000)}`,
  ).toHaveLength(0);

  await page.setViewportSize({ width: 320, height: 800 });
  await page.locator("html").evaluate((element) => {
    element.style.fontSize = "32px";
  });
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();

  // GATE-02 / D-09: instrumented in place of the bare boolean assertion so a
  // future red is self-diagnosing. The diagnostic dispatch that named this
  // gate's offenders is recorded in 231-02-DIAGNOSIS.md; the unconditional
  // per-run log line used to gather that evidence is removed now that the
  // diagnosis is recorded -- the structured payload lives on in the
  // assertion's own failure message. offenders is capped at 15 entries so a
  // pathological page cannot flood the job log; classList is used (not
  // className) because className is an SVGAnimatedString on SVG elements and
  // string methods throw on it (the same defect class plan 231-04 fixes in
  // probes.ts).
  //
  // GATE-02 gap-closure (231-GAP-GATE02-SUMMARY.md): the structural
  // min-width: 0 fix explains the overflow *mechanism* but not why only a
  // fraction of runs on the identical commit fail. Leading unconfirmed
  // hypothesis: sans-serif fallback resolution varies across runners
  // (sigra_auth.css ships no webfont, resolving `ui-sans-serif, system-ui,
  // ..., sans-serif` through whatever fontconfig the runner has), shifting a
  // text-metric-driven min-content floor across the 320px boundary. The
  // first offender's resolved fontFamily, its own resolved min-width, and
  // the root element's resolved font-size are captured here so the next
  // red/green pair either confirms or kills that hypothesis with real
  // evidence -- same discipline 231-02 applied to H1/H2.
  const reflowPayload = await page.evaluate(() => {
    const offenders: Array<{
      tag: string;
      cls: string;
      right: number;
      fontFamily?: string;
      minWidth?: string;
    }> = [];
    for (const element of Array.from(document.querySelectorAll("*"))) {
      const rect = element.getBoundingClientRect();
      if (rect.right > window.innerWidth + 1) {
        const offender: {
          tag: string;
          cls: string;
          right: number;
          fontFamily?: string;
          minWidth?: string;
        } = {
          tag: element.tagName,
          cls: Array.from(element.classList).join(" "),
          right: rect.right,
        };
        if (offenders.length === 0) {
          const computed = getComputedStyle(element);
          offender.fontFamily = computed.fontFamily;
          offender.minWidth = computed.minWidth;
        }
        offenders.push(offender);
        if (offenders.length >= 15) break;
      }
    }
    return {
      innerWidth: window.innerWidth,
      scrollWidth: document.documentElement.scrollWidth,
      clientWidth: document.documentElement.clientWidth,
      rootFontSize: getComputedStyle(document.documentElement).fontSize,
      offenders,
    };
  });
  expect(
    reflowPayload.scrollWidth,
    `320px reflow: ${JSON.stringify(reflowPayload)}`,
  ).toBeLessThanOrEqual(reflowPayload.innerWidth);

  await captureAdminCheckpoint(page, testInfo, {
    name: "auth-login-system-dark-320-reflow",
    prefix: "auth",
  });
});

test("generated host admin shell renders on desktop and mobile", async ({
  page,
}, testInfo) => {
  await logIn(page, platformAdminEmail, adminPassword);

  // Desktop shell: Global scope label and admin sidebar navigation.
  await page.setViewportSize(DESKTOP_VIEWPORT);
  await page.goto("/admin");
  await waitForLiveViewReady(page);
  await expect(
    adminShellHeader(page).getByRole("link", { name: "Sigra admin overview" }),
  ).toBeVisible();
  await expect(adminShellHeader(page)).toContainText("Global");
  await expect(
    page.locator('nav[aria-label="Admin navigation"]'),
  ).toBeVisible();
  await expect(
    page.locator('nav[aria-label="Admin navigation"]'),
  ).toContainText("Branding");
  // DIST-06: proves sigra_admin.css :root token block loaded
  // (the brand token is defined only in sigra_admin.css, not in default.css or app.css)
  // The expected value is the light --sg-color-brand declared in the template
  // stylesheet itself, read when the check runs; custom properties keep the
  // case they were written in, so the comparison ignores case.
  const brandColor = await page.evaluate(
    () =>
      getComputedStyle(document.documentElement)
        .getPropertyValue("--sg-color-brand")
        .trim(),
  );
  expect(brandColor.toLowerCase()).toBe(
    tokenValue("light", "--sg-color-brand").toLowerCase(),
  );

  // BGEN-04 (L1): the brand mark lockup swap, the explicit Light/Dark theme
  // attribute and the theme-switch active colours must come from the shipped
  // sigra_admin.css alone (the example-only app.css is not loaded here).
  // Computed-style assertions only. toHaveCSS retries, which matters: the
  // lockup swap is an opacity transition, so an immediate getComputedStyle
  // read can land mid-fade. expect.soft reports every drifted rule at once.
  await assertShippedThemeRules(page, testInfo);

  await captureAdminCheckpoint(page, testInfo, {
    name: "shell-global-desktop",
  });

  // Auth branding customizer: generated-host route, form, and previews.
  await page
    .locator('nav[aria-label="Admin navigation"]')
    .getByText("Branding")
    .click();
  await waitForLiveViewReady(page);
  await expect(
    page.getByRole("heading", { name: "Auth forms and emails" }),
  ).toBeVisible();
  await expect(
    page.locator('[data-testid="admin-auth-branding-form"]'),
  ).toBeVisible();
  await expect(
    page.locator('[data-testid="admin-auth-preview"]'),
  ).toBeVisible();
  await expect(
    page.locator('[data-testid="admin-email-preview"]'),
  ).toBeVisible();

  // Desktop organization scope: header + main reflect the scoped org.
  await page.goto(`/admin/organizations/${allowedOrgSlug}`);
  await expect(adminShellHeader(page)).toContainText(allowedOrgName);
  await expect(page.locator("main")).toContainText(allowedOrgName);
  await captureAdminCheckpoint(page, testInfo, {
    name: "allowed-org-desktop",
  });

  // Mobile shell: bottom navigation and Global scope still reachable.
  await page.setViewportSize(MOBILE_VIEWPORT);
  await page.goto("/admin");
  await expect(
    adminShellHeader(page).getByRole("link", { name: "Sigra admin overview" }),
  ).toBeVisible();
  await expect(
    page.locator('nav[aria-label="Admin bottom nav"]'),
  ).toBeVisible();
  await expect(
    page.locator('nav[aria-label="Admin bottom nav"]'),
  ).toContainText("Global");
  await expect(
    page.locator('nav[aria-label="Admin bottom nav"]'),
  ).toContainText("Brand");
  await captureAdminCheckpoint(page, testInfo, { name: "shell-global-mobile" });

  // Mobile organization scope: bottom nav stays, header reflects the org.
  await page.goto(`/admin/organizations/${allowedOrgSlug}`);
  await expect(
    page.locator('nav[aria-label="Admin bottom nav"]'),
  ).toBeVisible();
  await expect(adminShellHeader(page)).toContainText(allowedOrgName);
  await captureAdminCheckpoint(page, testInfo, {
    name: "allowed-org-mobile",
  });
});

test("generated host admin hooks execute and a theme choice survives a reload", async ({
  page,
}) => {
  await logIn(page, platformAdminEmail, adminPassword);
  await page.goto("/admin");
  await waitForLiveViewReady(page);

  // The bootstrap attribute alone proves nothing: the inline script sets it
  // before any bundle runs. Assert the hooks module actually executed and
  // installed its delegates. A LiveView hook is an object with lifecycle
  // callbacks, so a callable `mounted` is the proof the hook is wired.
  const hooks = await page.evaluate(() => {
    const testWindow = window as unknown as {
      SigraAdminHooks?: Record<string, { mounted?: unknown }>;
      __sigraCopyDelegateInstalled?: boolean;
    };
    const namespace = testWindow.SigraAdminHooks ?? {};
    return {
      namespace: typeof testWindow.SigraAdminHooks,
      themeSwitchMounted: typeof namespace.ThemeSwitch?.mounted,
      timeSwitchMounted: typeof namespace.TimeSwitch?.mounted,
      copyDelegate: testWindow.__sigraCopyDelegateInstalled === true,
    };
  });
  expect(hooks.namespace).toBe("object");
  expect(hooks.themeSwitchMounted).toBe("function");
  expect(hooks.timeSwitchMounted).toBe("function");
  expect(hooks.copyDelegate).toBe(true);

  // A real click must change the rendered theme, not only localStorage. Light
  // then Dark guarantees the attribute changes regardless of the system scheme.
  await page.getByRole("radio", { name: "Light", exact: true }).click();
  await expect(page.locator("html")).toHaveAttribute("data-sg-admin-theme", "light");
  await page.getByRole("radio", { name: "Dark", exact: true }).click();
  await expect(page.locator("html")).toHaveAttribute("data-sg-admin-theme", "dark");
  await expect(page.locator("html")).toHaveAttribute(
    "data-sg-admin-theme-preference",
    "dark",
  );
  expect(
    await page.evaluate(() => window.localStorage.getItem("sigra.admin.theme")),
  ).toBe("dark");

  // ROADMAP SC1: the choice survives a reload — the inline bootstrap resolves
  // the stored preference before paint and the switch reflects it.
  await page.reload();
  await waitForLiveViewReady(page);
  await expect(page.locator("html")).toHaveAttribute("data-sg-admin-theme", "dark");
  await expect(page.locator("html")).toHaveAttribute(
    "data-sg-admin-theme-preference",
    "dark",
  );
  await expect(
    page.getByRole("radio", { name: "Dark", exact: true }),
  ).toHaveAttribute("aria-checked", "true");
});

test("generated host admin denial responses show explicit copy", async ({
  browser,
}) => {
  // Failure diagnostics are owned by the selective `video: retain-on-failure`
  // policy on the admin-generated project (see playwright.config.ts). This
  // spec intentionally does not attach curated screenshots for the denial
  // paths — green runs already prove shell parity, and denial responses
  // remain reviewable from HTTP status + body copy assertions plus the
  // failure-time screenshot + retained video on regressions (D-21, D-24).
  const context = await browser.newContext();
  const page = await context.newPage();

  try {
    await logIn(page, orgAdminEmail, adminPassword);

    // Allowed organization access: org admin can reach its own org scope.
    const allowedResponse = await page.goto(
      `/admin/organizations/${allowedOrgSlug}`,
    );
    expect(allowedResponse?.status()).toBe(200);
    await expect(adminShellHeader(page)).toContainText(allowedOrgName);

    // Denied global admin access: org admin is blocked at /admin with
    // explicit insufficient-scope copy (not a blank body).
    const forbiddenResponse = await page.goto("/admin");
    expect(forbiddenResponse?.status()).toBe(403);
    await expect(page.locator("body")).toContainText(
      "Access denied. You do not have access to this admin scope.",
    );
    await expect(page.locator("body")).not.toHaveText(/^\s*$/);

    // Not-found out-of-scope organization: org admin hits 404 with explicit
    // not-found copy, never a 403 that would leak org existence.
    const notFoundResponse = await page.goto(
      `/admin/organizations/${otherOrgSlug}`,
    );
    expect(notFoundResponse?.status()).toBe(404);
    await expect(page.locator("body")).toContainText(
      "Not found. This organization admin scope is unavailable.",
    );
    await expect(page.locator("body")).not.toHaveText(/^\s*$/);
  } finally {
    await context.close();
  }
});

test.describe("VFY-01 generated host global users index", () => {
  test("lists users for platform admin", async ({ page }) => {
    await logIn(page, platformAdminEmail, adminPassword);
    const response = await page.goto("/admin/users");
    expect(response?.status()).toBe(200);
    await waitForLiveViewReady(page);
    await expect(page.locator(".sg-page-header--users h1")).toHaveText("Users");
    await expect(page.locator(".sg-page-header--users h1")).toHaveClass(/sg-visually-hidden/);
    await expect(page.locator(".sg-admin-topbar")).toContainText("Global");
    await expect(page.getByText("Global user operations", { exact: true })).toHaveCount(0);
    await expect(page.getByRole("search", { name: "User search" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Search" })).toBeVisible();
  });
});

test.describe("OPS-01 bounded enterprise surface", () => {
  test("organization settings render stage-based enterprise guidance", async ({
    page,
  }) => {
    await logIn(page, orgAdminEmail, adminPassword);
    const response = await page.goto(
      `/organizations/${allowedOrgSlug}/settings`,
    );
    expect(response?.status()).toBe(200);
    await waitForLiveViewReady(page);
    await expect(page.locator("main")).toContainText("Allowed Org");
    await expect(page.locator("main")).toContainText("Enterprise SSO");
    await expect(page.locator("main")).toContainText("Setup");
    await expect(page.locator("main")).toContainText("Routing");
    await expect(page.locator("main")).toContainText("Reconciliation");
    await expect(page.locator("main")).toContainText("Enforcement");
    await expect(page.locator("main")).toContainText("SSO-only");
  });
});

test.describe("VFY-01 generated host audit CSV export", () => {
  test("returns CSV with stable audit header columns", async ({ page }) => {
    await logIn(page, platformAdminEmail, adminPassword);
    const res = await page.request.get("/admin/audit/export.csv");
    expect(res.status()).toBe(200);
    const contentType = res.headers()["content-type"] ?? "";
    expect(contentType).toMatch(/csv/i);
    const body = await res.text();
    const firstLine =
      body.split(/\r?\n/).find((line) => line.trim().length > 0) ?? "";
    expect(firstLine).toContain("occurred_at");
    expect(firstLine).toContain("impersonation_state");
  });
});

test("generated audit presets expose one effective filter value and visible applied state", async ({
  page,
}) => {
  await logIn(page, platformAdminEmail, adminPassword);
  await page.goto("/admin/audit");
  await waitForLiveViewReady(page);

  const presets = page.getByRole("navigation", {
    name: "Audit filter presets",
  });
  await presets.getByRole("link", { name: "Failures" }).click();
  await expect(page).toHaveURL(/(?:\?|&)outcome=failure(?:&|$)/);
  await expect(
    page.getByRole("heading", { name: "Active filters" }),
  ).toBeVisible();
  await expect(page.getByText("Outcome: Failure", { exact: true })).toBeVisible();
  await expect(page.locator('[name="outcome"]')).toHaveCount(1);
  await expect(page.locator('[name="action_prefix"]')).toHaveCount(1);
  await expect(page.locator('select[name="outcome"]')).toHaveValue("failure");

  await presets.getByRole("link", { name: "Impersonation" }).click();
  await expect(page).toHaveURL(/action_prefix=admin(?:\.|%2E)impersonation/);
  await expect(
    page.getByText("Action: admin.impersonation", { exact: true }),
  ).toBeVisible();

  const actorId = "00000000-0000-0000-0000-000000000001";
  await page.getByText("More filters", { exact: true }).click();
  const actorFilter = page.getByLabel("Actor", { exact: true });
  await actorFilter.fill(actorId);
  await expect(actorFilter).toHaveValue(actorId);
  await actorFilter.press("Enter");
  await expect(page).toHaveURL(new RegExp(`(?:\\?|&)actor=${actorId}(?:&|$)`));
  await expect(page.getByText(`Actor: ${actorId}`, { exact: true })).toBeVisible();
  await expect(actorFilter).toHaveValue(actorId);
  await expect(page.getByText("No audit events match the active filters. Clear one or more to widen the timeline.", { exact: true })).toBeVisible();
});

test("revoked platform admin is denied on the next authorization check", async ({
  page,
}) => {
  test.skip(
    process.env.SIGRA_EXPECT_PLATFORM_DENIED !== "1",
    "Run by the generated-host smoke after the revoke task.",
  );

  await logIn(page, platformAdminEmail, adminPassword);
  const response = await page.goto("/admin");
  expect(response?.status()).toBe(403);
  await expect(page.locator("body")).toContainText(
    "Access denied. You do not have access to this admin scope.",
  );
});

test.describe("VFY-01 generated host impersonation start", () => {
  test("starts impersonation after fresh sudo for seeded non-admin user", async ({
    page,
  }) => {
    await logIn(page, platformAdminEmail, adminPassword);
    await page.goto(
      `/admin/users?q=${encodeURIComponent(impersonationTargetEmail)}`,
    );
    await waitForLiveViewReady(page);
    await expect(
      adminUsersEmailLocator(page, impersonationTargetEmail),
    ).toBeVisible();
    await page.getByRole("link", { name: "Open user" }).first().click();
    await waitForLiveViewReady(page);
    await expect(page).toHaveURL(/\/admin\/users\/[^?]+/);
    const detailUrl = new URL(page.url());
    const detailPath = `${detailUrl.pathname}${detailUrl.search}`;
    await page.goto(`/users/sudo?return_to=${encodeURIComponent(detailPath)}`);
    await confirmSudo(page, adminPassword);
    await expect(page).toHaveURL(
      new RegExp(`${detailUrl.pathname.replaceAll("/", "\\/")}\\?`),
    );
    await waitForLiveViewReady(page);
    await page.getByRole("button", { name: "Start impersonation" }).click();
    await expect(page).toHaveURL("/");
  });
});
