import { expect, type Page } from "@playwright/test";

export type GeneratedSignInField = {
  form: string;
  label: string;
  id?: string;
};

/** Assert that the expected generated sign-in fields are visible and correctly associated. */
export async function assertGeneratedSignInFields(
  page: Page,
  expectedFields: GeneratedSignInField[],
) {
  for (const field of expectedFields) {
    const form = page.locator(field.form);
    await expect(form, `expected one form for ${field.label}`).toHaveCount(1);

    const control = form.getByLabel(field.label, { exact: true });
    await expect(control, `expected one control labeled ${field.label}`).toHaveCount(1);
    await expect(control, `expected ${field.label} to be visible`).toBeVisible();

    const association = await form.evaluate((formElement, labelText) => {
      const labels = Array.from(formElement.querySelectorAll("label")).filter(
        (label) => label.textContent?.trim() === labelText,
      );
      const label = labels[0] as HTMLLabelElement | undefined;
      const associatedControl = label?.control ?? null;

      return {
        labelCount: labels.length,
        associated: associatedControl !== null,
        controlId: associatedControl?.id ?? null,
      };
    }, field.label);

    expect(association.labelCount, `expected one exact label for ${field.label}`).toBe(1);
    expect(association.associated, `expected native label association for ${field.label}`).toBe(true);

    if (field.id !== undefined) {
      expect(association.controlId, `expected stable id for ${field.label}`).toBe(field.id);
      await expect(
        form.locator(`#${field.id}`),
        `expected the ${field.label} selector to resolve once in its form`,
      ).toHaveCount(1);
    }
  }

  const duplicateIds = await page.locator("[id]").evaluateAll((elements) => {
    const seen = new Set<string>();
    const duplicates = new Set<string>();

    for (const element of elements) {
      const id = element.id;
      if (!id) continue;
      if (seen.has(id)) duplicates.add(id);
      seen.add(id);
    }

    return [...duplicates].sort();
  });

  expect(duplicateIds, "generated sign-in page must have unique IDs, including hidden descendants").toEqual([]);
}

/** Assert the generated sign-in surface remains readable at 320px and 200% text size. */
export async function assertGeneratedSignInReflow(page: Page) {
  await page.setViewportSize({ width: 320, height: 800 });
  await page.locator("html").evaluate((element) => {
    (element as HTMLElement).style.fontSize = "32px";
  });

  const layout = await page.evaluate(() => {
    const root = document.querySelector("main.sigra-auth");
    const panel = root?.querySelector(".sigra-auth__panel");
    const product = root?.querySelector(".sigra-auth__product");
    const status = root?.querySelector("[data-passkey-login-status]");

    const lineCount = (element: Element | null) => {
      if (!element) return 0;
      const range = document.createRange();
      range.selectNodeContents(element);
      return range.getClientRects().length;
    };

    const panelRect = panel?.getBoundingClientRect();
    const controls = Array.from(
      root?.querySelectorAll("summary, input:not([type='hidden']), button") ?? [],
    )
      .map((control) => {
        const rect = control.getBoundingClientRect();
        const style = getComputedStyle(control);
        const visible =
          rect.width > 0 &&
          rect.height > 0 &&
          style.visibility !== "hidden" &&
          style.display !== "none";

        return {
          visible,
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
      productLines: lineCount(product),
      statusLines: lineCount(status),
      controls,
      focusVisible: Boolean(active?.matches(":focus-visible")),
      focusRingVisible:
        activeStyle !== null &&
        (activeStyle.outlineStyle !== "none" || activeStyle.boxShadow !== "none"),
    };
  });

  expect(layout.documentWidth, JSON.stringify(layout)).toBeLessThanOrEqual(
    layout.viewportWidth,
  );
  expect(layout.rootScrollWidth, JSON.stringify(layout)).toBeLessThanOrEqual(
    layout.rootWidth,
  );
  expect(layout.productLines, JSON.stringify(layout)).toBeGreaterThan(1);
  expect(layout.statusLines, JSON.stringify(layout)).toBeGreaterThan(1);
  expect(layout.controls.length, JSON.stringify(layout)).toBeGreaterThan(0);
  expect(
    layout.controls.every(({ insideViewport, insidePanel }) => insideViewport && insidePanel),
    JSON.stringify(layout),
  ).toBe(true);
  expect(layout.focusVisible, JSON.stringify(layout)).toBe(true);
  expect(layout.focusRingVisible, JSON.stringify(layout)).toBe(true);
}
