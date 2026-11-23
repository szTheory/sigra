import { randomUUID } from "node:crypto";
import { expect, test, type Page } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

const GENERIC_REGISTRATION_RESPONSE =
  "If an account can be created for this email, check for any confirmation instructions, then sign in.";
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

async function assertNativeLabels(page: Page, labels: string[]) {
  const form = page.locator("#registration_form");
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
