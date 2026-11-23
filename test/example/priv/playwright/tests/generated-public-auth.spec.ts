import { randomUUID } from "node:crypto";
import { expect, test, type Page } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

const GENERIC_REGISTRATION_RESPONSE =
  "If an account can be created for this email, check for any confirmation instructions, then sign in.";
const GENERIC_RESET_RESPONSE =
  "If your email is in our system, you will receive reset instructions shortly.";
const PASSWORD = "CorrectHorseBatteryStaple123!";

async function waitForLiveViewReady(page: Page) {
  await page.locator("[data-phx-session].phx-connected").waitFor({
    state: "attached",
  });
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

async function assertAuthAxe(page: Page, state: string) {
  const { violations } = await new AxeBuilder({ page })
    .include("main")
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
    .analyze();
  expect(
    violations,
    `generated public auth ${state} axe violations: ${JSON.stringify(violations).slice(0, 2000)}`,
  ).toHaveLength(0);
}

async function assertPublicAuthReflow(
  page: Page,
  formSelector: string,
  nextLabel: string | null,
) {
  await page.setViewportSize({ width: 320, height: 800 });
  await page.locator("html").evaluate((element) => {
    (element as HTMLElement).style.fontSize = "32px";
  });

  const form = page.locator(formSelector);
  const email = form.getByLabel("Email", { exact: true });
  const nextControl = nextLabel
    ? form.getByLabel(nextLabel, { exact: true })
    : form.getByRole("button", { name: /Send reset instructions/ });

  for (const theme of ["light", "dark", "system"] as const) {
    const colorSchemes =
      theme === "system" ? (["light", "dark"] as const) : (["light"] as const);
    for (const colorScheme of colorSchemes) {
      await page.emulateMedia({ colorScheme });
      await page.locator("main.sigra-auth").evaluate((root, value) => {
        root.setAttribute("data-theme", value);
      }, theme);

      await email.focus();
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
        const active = document.activeElement;
        const activeStyle = active ? getComputedStyle(active) : null;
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

async function signInWithPassword(page: Page, email: string, password: string) {
  await page.goto("/users/log_in");
  await expect(page.locator("[data-phx-session]")).toHaveCount(0);

  const form = page.locator("#login_form");
  if (!(await form.isVisible())) {
    const disclosure = page
      .locator("details.sigra-auth-disclosure")
      .filter({ has: form });
    await expect(disclosure).toHaveCount(1);
    const summary = disclosure.locator(":scope > summary");
    await summary.focus();
    await summary.press("Enter");
    await expect(disclosure).toHaveAttribute("open", "");
  }

  await expect(form).toBeVisible();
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
  await expect(page).not.toHaveURL(/\/users\/log_in(?:\?.*)?$/);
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

async function openResetRequest(page: Page, keyboardActivation: boolean) {
  await page.goto("/users/log_in");
  // Login is deliberately emitted as SessionController in both Core modes;
  // only the subsequent reset route is a LiveView in the default install.
  await expect(page.locator("[data-phx-session]")).toHaveCount(0);

  const disclosure = page.locator("details.sigra-auth-disclosure");
  const otherWays = disclosure.locator(":scope > summary");
  await expect(disclosure).toHaveCount(1);
  await expect(otherWays).toBeVisible();
  await otherWays.focus();
  await otherWays.press("Enter");
  await expect(disclosure).toHaveAttribute("open", "");

  const resetLink = page.getByRole("link", {
    name: "Forgot your password?",
    exact: true,
  });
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
  return form;
}

async function resetOutcome(page: Page) {
  const status = await page.getByRole("status").innerText();
  return {
    path: new URL(page.url()).pathname,
    status: status.trim().replace(/\s+/g, " "),
  };
}

test("@registration first-time visitor recovers from a rejected submission and receives confirmation instructions", async ({
  page,
}) => {
  const email = `public-auth-${randomUUID()}@example.test`;

  // Rehearse the first visible action with untouched sign-in fields.
  await page.goto("/users/log_in");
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
  await expect(
    page.getByText("We couldn't create your account. Check the highlighted fields and try again.", {
      exact: true,
    }),
  ).toBeVisible();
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
}) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL;
  const knownEmail = process.env.SIGRA_GENERATED_AUTH_EMAIL;
  if (!baseURL || !knownEmail) {
    throw new Error("the generated reset journey requires its run-owned host and fixture email");
  }
  const knownContext = await browser.newContext({ baseURL });
  const unknownContext = await browser.newContext({ baseURL });
  const knownPage = await knownContext.newPage();
  const unknownPage = await unknownContext.newPage();
  const unknownEmail = `unknown-${randomUUID()}@example.test`;

  try {
    const knownForm = await openResetRequest(knownPage, true);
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

    const unknownForm = await openResetRequest(unknownPage, false);
    const unknownEmailInput = unknownForm.getByLabel("Email", { exact: true });
    const unknownSubmit = unknownForm.getByRole("button", {
      name: /Send reset instructions/,
    });

    await knownEmailInput.fill(knownEmail);
    await knownSubmit.click();
    await expect(knownPage).toHaveURL(/\/users\/log_in\/?$/);
    await expect(knownPage.getByRole("status")).toContainText(GENERIC_RESET_RESPONSE);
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
  await expect(page).toHaveURL(/\/users\/reactivation\/?$/);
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

test("@reactivation active account receives accurate recovery guidance without a schedule", async ({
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
});
