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
