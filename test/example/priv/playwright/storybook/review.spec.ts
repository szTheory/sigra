import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';
import { mkdir, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { loginDemoAdmin, loginDemoMorgan, loginDemoUser, waitForLiveViewReady } from '../helpers/adminFlows';

type StorybookAsset = {
  path: string;
  contentType: string;
  bytes: number;
  status: number;
};

const TASKLANE_AUDIT_ORDER = [
  'admin.impersonation.stop',
  'admin.impersonation.start',
  'auth.login.success',
];

function enabledStorybookAssetPaths(): string[] {
  const value = process.env.SIGRA_STORYBOOK_ASSET_PATHS;
  expect(value, 'SIGRA_STORYBOOK_ASSET_PATHS must contain paths captured from the enabled browser').toBeTruthy();

  const paths: unknown = JSON.parse(value!);
  expect(Array.isArray(paths), 'the enabled asset path record must be a JSON array').toBe(true);
  expect(paths.length, 'the enabled browser must observe package asset requests').toBeGreaterThan(0);
  expect(paths.every((path) => typeof path === 'string' && path.startsWith('/admin/storybook/assets/'))).toBe(true);
  return paths as string[];
}

async function expectReviewRedirect(
  request: { get: (url: string, options?: { maxRedirects?: number }) => Promise<{ status: () => number; headers: () => Record<string, string> }> },
  url: string,
  baseURL: string,
  expectedPath: string,
): Promise<void> {
  const response = await request.get(url, { maxRedirects: 0 });
  expect([302, 303]).toContain(response.status());
  const location = response.headers().location;
  expect(location).toBeTruthy();
  expect(new URL(location!, baseURL).pathname).toBe(expectedPath);
}

test('review tracer: render the Users catalog and open the mounted route', async ({ page }) => {
  const storybookAssets: Promise<StorybookAsset>[] = [];
  const storybookAssetPaths = new Set<string>();
  const storybookAssetStatuses: Array<{ path: string; status: number }> = [];

  page.on('response', (response) => {
    const url = new URL(response.url());
    if (!url.pathname.startsWith('/admin/storybook/assets/')) return;
    storybookAssetPaths.add(url.pathname);
    const status = response.status();
    storybookAssetStatuses.push({ path: url.pathname, status });

    // Cached (304) and failed/redirect responses have no readable body.
    if (status !== 200) return;

    storybookAssets.push(
      (async () => {
        const body = await response.body().catch(() => Buffer.alloc(0));
        return {
          path: url.pathname,
          contentType: (await response.headerValue('content-type')) ?? '',
          bytes: body.byteLength,
          status,
        };
      })(),
    );
  });

  await page.setViewportSize({ width: 1280, height: 900 });
  await loginDemoAdmin(page);
  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);

  await expect(page.getByRole('heading', { name: 'Tasklane support investigation', exact: true })).toBeVisible();
  await expect(page.getByRole('heading', { name: 'Ordinary case: Alice in Acme', exact: true })).toBeVisible();
  const auditOrder = page.getByTestId('tasklane-seeded-audit-order');
  await expect(auditOrder.locator('li')).toHaveText(TASKLANE_AUDIT_ORDER);

  const aliceQuery = '/admin/users?q=alice%40demo.tasklane.test';
  const mountedUsersLink = page.getByRole('link', { name: "Open Alice's filtered Users result in Tasklane", exact: true });
  await expect(mountedUsersLink).toHaveAttribute('href', aliceQuery);
  await expect(page.getByRole('link', { name: "Open Alice's real user detail", exact: true })).toHaveAttribute(
    'href',
    /\/admin\/users\/[0-9a-f-]+\?return_to=/,
  );
  await expect(page.getByRole('link', { name: "Open Alice's real audit with the same return search", exact: true })).toHaveAttribute(
    'href',
    /\/admin\/users\/[0-9a-f-]+\/audit\?return_to=/,
  );
  await page.getByRole('link', { name: 'Review Alice in the production Users preview', exact: true }).click();
  await waitForLiveViewReady(page);

  const story = page.frameLocator('iframe[src^="/admin/storybook/iframe/users"]');
  await story
    .locator('[data-phx-parent-id][data-phx-session].phx-connected')
    .waitFor({ state: 'attached' });
  await expect(story.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(story.getByRole('heading', { name: 'User health', exact: true })).toBeVisible();
  await expect(story.getByRole('heading', { name: 'Find users', exact: true })).toBeVisible();

  const results = story.getByTestId('admin-users-mobile-results');
  await expect(results).toBeVisible();
  const cards = results.getByRole('article');
  await expect(cards).toHaveCount(1);

  const aliceCard = cards.first();
  await expect(aliceCard).toContainText('alice@demo.tasklane.test');
  await expect(aliceCard).toContainText('Acme Corp');
  await expect(aliceCard).toContainText('Active');
  const previewId = (await aliceCard.locator('code.sg-code').textContent())?.trim();
  expect(previewId).toMatch(/^[0-9a-f-]{36}$/);
  expect(previewId).not.toBe('00000000-0000-4000-8000-000000000002');

  await story.getByRole('button', { name: 'More filters', exact: true }).click();
  await expect(story.getByLabel('Organization', { exact: true })).toBeVisible();
  await expect(story.locator('select[name="provider"]')).toBeVisible();

  const openUsers = story.getByRole('link', { name: 'Open Alice in Tasklane', exact: true });
  await expect(openUsers).toHaveAttribute('href', aliceQuery);
  await expect(openUsers).toHaveAttribute('target', '_top');
  await openUsers.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=alice%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);

  const mountedResults = page.getByTestId('admin-users-desktop-results');
  const mountedAlice = mountedResults.getByText('alice@demo.tasklane.test', { exact: true });
  await expect(mountedAlice).toBeVisible();
  const mountedRow = mountedAlice.locator('xpath=ancestor::tr');
  const mountedId = await mountedRow.locator('code.sg-code').textContent();
  expect(mountedId?.trim()).toBe(previewId);
  await expect(mountedRow).toContainText('Active');

  const assets = await Promise.all(storybookAssets);
  expect(assets.length).toBeGreaterThan(0);
  expect(assets.every((asset) => asset.status === 200)).toBe(true);
  expect(storybookAssetStatuses.filter(({ status }) => status !== 304)).toEqual(
    storybookAssetStatuses.filter(({ status }) => status === 200),
  );
  const cssBytes = assets
    .filter((asset) => asset.contentType.toLowerCase().includes('text/css'))
    .reduce((total, asset) => total + asset.bytes, 0);
  const jsBytes = assets
    .filter((asset) => asset.contentType.toLowerCase().includes('javascript'))
    .reduce((total, asset) => total + asset.bytes, 0);
  expect(cssBytes).toBeGreaterThan(0);
  expect(jsBytes).toBeGreaterThan(0);
  console.info(`Storybook response body bytes: CSS ${cssBytes}; JavaScript ${jsBytes}`);

  const assetPaths = [...storybookAssetPaths].sort();
  expect(assetPaths.some((path) => path.endsWith('.css'))).toBe(true);
  expect(assetPaths.some((path) => /\/assets\/(?:iframe)?js-[^/]+$/.test(path))).toBe(true);

  const assetJson = `${JSON.stringify(assetPaths, null, 2)}\n`;
  await test.info().attach('enabled-storybook-assets.json', {
    body: Buffer.from(assetJson),
    contentType: 'application/json',
  });

  const outputPath = process.env.SIGRA_STORYBOOK_ASSET_RECORD ??
    test.info().outputPath('enabled-storybook-assets.json');
  await mkdir(dirname(outputPath), { recursive: true });
  await writeFile(outputPath, assetJson, 'utf8');
  console.info(`Enabled Storybook asset paths recorded at ${outputPath}`);
});

test('review fidelity: preserve native shell and prove the production Users iframe', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await loginDemoAdmin(page);
  await page.goto('/admin/storybook/users');
  await waitForLiveViewReady(page);

  const nativeIframe = page.getByTitle('Tasklane Users preview', { exact: true });
  await expect(nativeIframe).toBeVisible();
  const catalogShell = await page.evaluate(() => ({
    stylesheets: Array.from(document.querySelectorAll<HTMLLinkElement>('link[rel="stylesheet"]'))
      .map((link) => new URL(link.href).pathname),
    bodyColor: getComputedStyle(document.body).color,
    bodyBackground: getComputedStyle(document.body).backgroundColor,
    productShellCount: document.querySelectorAll('.sg-admin-shell').length,
  }));
  expect(catalogShell.productShellCount).toBe(0);
  expect(catalogShell.stylesheets.some((path) => path === '/assets/sigra_admin.css')).toBe(false);

  const story = page.frameLocator('iframe[title="Tasklane Users preview"]');
  await story.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  await expect(story.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(story.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(story.getByRole('button', { name: 'Search', exact: true })).toBeVisible();
  await expect(story.getByRole('link', { name: 'Open Alice in Tasklane', exact: true })).toBeVisible();
  await expect(story.getByRole('link', { name: 'Open user', exact: true })).toHaveCount(1);
  await expect(
    story.getByTestId('admin-users-mobile-results').locator('.sg-status-mark[data-status="active"]'),
  ).toBeVisible();

  const iframeResponse = await page.request.get('/admin/storybook/iframe/users');
  expect(iframeResponse.ok()).toBe(true);
  const stylesheetPaths = await story.locator('link[rel="stylesheet"]').evaluateAll((links) =>
    links.map((link) => new URL((link as HTMLLinkElement).href).pathname),
  );
  expect(stylesheetPaths).toEqual([
    '/assets/default.css',
    '/assets/sigra_admin.css',
    '/assets/css/app.css',
    '/assets/css/sigra_admin_brand.css',
  ]);

  const fonts = await story.locator('html').evaluate(async () => {
    await document.fonts.load('16px "Instrument Sans"');
    await document.fonts.load('13px "Red Hat Mono"');
    await document.fonts.ready;
    const faces: { family: string; status: string }[] = [];
    document.fonts.forEach((face) => faces.push({ family: face.family, status: face.status }));
    return faces;
  });
  for (const family of ['Instrument Sans', 'Red Hat Mono']) {
    expect(fonts.some((face) => face.family.includes(family) && face.status === 'loaded')).toBe(true);
  }
  const imageHealth = await story.locator('img.sg-brand-mark__image').evaluateAll((images) =>
    images.map((image) => {
      const element = image as HTMLImageElement;
      return { source: new URL(element.src).pathname, loaded: element.complete && element.naturalWidth > 0 };
    }),
  );
  expect(imageHealth).toHaveLength(2);
  expect(imageHealth.every((image) => image.loaded)).toBe(true);
  expect(imageHealth.map((image) => image.source)).toEqual([
    '/images/sigra-logo-primary.svg',
    '/images/sigra-logo-primary-dark.svg',
  ]);

  const readThemeTokens = async () =>
    story.locator('.sg-admin-shell').evaluate((shell) => {
      const styles = getComputedStyle(shell);
      return {
        panel: styles.getPropertyValue('--sg-color-panel').trim().toLowerCase(),
        brand: styles.getPropertyValue('--sg-color-brand-strong').trim().toLowerCase(),
        ink: styles.getPropertyValue('--sg-color-ink').trim().toLowerCase(),
      };
    });

  await story.getByRole('radio', { name: 'Light', exact: true }).click();
  await expect(story.locator('html')).toHaveAttribute('data-sg-admin-theme', 'light');
  await expect(story.getByRole('radio', { name: 'Light', exact: true })).toHaveAttribute('aria-checked', 'true');
  const lightTokens = await readThemeTokens();
  expect(lightTokens.panel).toBe('#ffffff');
  expect(lightTokens.brand).toBe('#9a3412');
  expect(lightTokens.ink).toBe('#1f1a17');

  await story.getByRole('radio', { name: 'Dark', exact: true }).click();
  await expect(story.locator('html')).toHaveAttribute('data-sg-admin-theme', 'dark');
  await expect(story.getByRole('radio', { name: 'Dark', exact: true })).toHaveAttribute('aria-checked', 'true');
  const darkTokens = await readThemeTokens();
  expect(darkTokens.panel).toBe('#221b17');
  expect(darkTokens.brand).toBe('#f08a55');
  expect(darkTokens.ink).toBe('#f3eee8');
  expect(darkTokens).not.toEqual(lightTokens);

  await page.emulateMedia({ colorScheme: 'light' });
  await story.getByRole('radio', { name: 'System', exact: true }).click();
  await expect(story.locator('html')).not.toHaveAttribute('data-sg-admin-theme');
  await expect(story.locator('html')).toHaveAttribute('data-sg-admin-theme-preference', 'system');
  await expect(story.getByRole('radio', { name: 'System', exact: true })).toHaveAttribute('aria-checked', 'true');
  expect(await readThemeTokens()).toEqual(lightTokens);

  await page.emulateMedia({ colorScheme: 'dark' });
  await expect.poll(readThemeTokens).toEqual(darkTokens);
  await expect(story.locator('html')).not.toHaveAttribute('data-sg-admin-theme');

  const chromeAfterThemeChanges = await page.evaluate(() => ({
    stylesheets: Array.from(document.querySelectorAll<HTMLLinkElement>('link[rel="stylesheet"]'))
      .map((link) => new URL(link.href).pathname),
    bodyColor: getComputedStyle(document.body).color,
    bodyBackground: getComputedStyle(document.body).backgroundColor,
    productShellCount: document.querySelectorAll('.sg-admin-shell').length,
  }));
  expect(chromeAfterThemeChanges).toEqual(catalogShell);

  await page.goto('/admin/storybook/status_mark');
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-status-mark[data-status="active"]')).toContainText('Active');

  await page.goto('/admin/storybook/iframe/users');
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(page.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Search', exact: true })).toBeVisible();
  const openUsersLink = page.getByTestId('storybook-open-users');
  await expect(openUsersLink).toHaveAttribute('target', '_top');
  await expect(openUsersLink).toHaveAttribute('href', '/admin/users?q=alice%40demo.tasklane.test');

  const axe = await new AxeBuilder({ page }).include('.sg-admin-shell').analyze();
  expect(axe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);

  const focusEvidence: { searchRing?: string; openUsersFocused?: boolean } = {};
  let searchSeen = false;
  let openUsersAfterSearch = false;
  for (let index = 0; index < 80 && !openUsersAfterSearch; index += 1) {
    await page.keyboard.press('Tab');
    const active = await page.evaluate(() => {
      const element = document.activeElement as HTMLElement | null;
      if (!element) return null;
      return {
        testId: element.dataset.testid ?? '',
        name: element.getAttribute('aria-label') ?? element.innerText.trim(),
        fieldLabel: Array.from(element.labels ?? []).map((label) => label.innerText.trim()).join(' '),
        tag: element.tagName,
        focusVisible: element.matches(':focus-visible'),
        boxShadow: getComputedStyle(element).boxShadow,
        focusRingToken: getComputedStyle(element).getPropertyValue('--sg-focus-ring'),
      };
    });

    if (active?.tag === 'INPUT' && active.fieldLabel === 'Search') {
      searchSeen = true;
      expect(active.focusVisible).toBe(true);
      const expectedRing = await page.locator('.sg-admin-shell').evaluate((shell) => {
        const probe = document.createElement('input');
        probe.style.boxShadow = 'var(--sg-focus-ring)';
        shell.appendChild(probe);
        const value = getComputedStyle(probe).boxShadow;
        probe.remove();
        return value;
      });
      const expectedRingToken = await page.locator('.sg-admin-shell').evaluate((shell) =>
        getComputedStyle(shell).getPropertyValue('--sg-focus-ring').trim(),
      );
      const searchInput = page.locator('input.sg-input[name="q"]');
      await expect.poll(() => searchInput.evaluate((input) => getComputedStyle(input).boxShadow)).toBe(expectedRing);
      focusEvidence.searchRing = await searchInput.evaluate((input) => getComputedStyle(input).boxShadow);
      expect(focusEvidence.searchRing.match(/(?:rgba?|oklab)\([^)]*\)/g) ?? []).toHaveLength(2);
      expect(active.focusRingToken).toBe(expectedRingToken);
    }

    if (active?.testId === 'storybook-open-users' && searchSeen) {
      focusEvidence.openUsersFocused = active.focusVisible;
      openUsersAfterSearch = true;
    }
  }

  expect(searchSeen).toBe(true);
  expect(focusEvidence.openUsersFocused).toBe(true);
  await page.keyboard.press('Enter');
  await expect(page).toHaveURL(/\/admin\/users\?q=alice%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);

  const widths = [
    { width: 1280, desktop: true },
    { width: 1024, desktop: true },
    { width: 1023, desktop: false },
    { width: 390, desktop: false },
  ];
  for (const { width, desktop } of widths) {
    await page.setViewportSize({ width, height: 900 });
    await page.goto('/admin/storybook/iframe/users');
    await waitForLiveViewReady(page);
    const table = page.getByTestId('admin-users-desktop-results');
    const cards = page.getByTestId('admin-users-mobile-results');
    if (desktop) {
      await expect(table).toBeVisible();
      await expect(cards).not.toBeVisible();
    } else {
      await expect(table).not.toBeVisible();
      await expect(cards).toBeVisible();
    }

    if (width === 390) {
      const email = cards.getByTitle('alice@demo.tasklane.test', { exact: true });
      await expect(email).toHaveAttribute('title', 'alice@demo.tasklane.test');
      const aliceId = (await cards.locator('code.sg-code').first().textContent())?.trim();
      expect(aliceId).toMatch(/^[0-9a-f-]{36}$/);
      expect(aliceId).not.toBe('00000000-0000-4000-8000-000000000002');
      const dimensions = await page.evaluate(() => ({
        clientWidth: document.documentElement.clientWidth,
        scrollWidth: document.documentElement.scrollWidth,
      }));
      expect(dimensions.scrollWidth).toBeLessThanOrEqual(dimensions.clientWidth);
    }
  }
});

test('review tasklane journey levels: production controls, detail, audit and return', async ({ page }) => {
  const aliceQuery = '/admin/users?q=alice%40demo.tasklane.test';
  const longName = 'Alexandria Penelope Octavia van der Montgomery Tasklane Operations Support';

  await page.setViewportSize({ width: 1280, height: 900 });
  await loginDemoAdmin(page);
  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);

  await expect(page.getByTestId('tasklane-level-primitive')).toHaveAttribute('href', '/admin/storybook/status_mark');
  await expect(page.getByTestId('tasklane-level-control')).toHaveAttribute('href', '/admin/storybook/support_controls');
  await expect(page.getByTestId('tasklane-level-results')).toHaveAttribute('href', '/admin/storybook/users');
  await expect(page.getByTestId('tasklane-level-detail')).toHaveAttribute('href', '/admin/storybook/user_detail');
  await expect(page.getByTestId('tasklane-level-audit')).toHaveAttribute('href', '/admin/storybook/user_audit');

  await page.getByTestId('tasklane-level-primitive').click();
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-status-mark[data-status="active"]')).toBeVisible();

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-level-control').click();
  await waitForLiveViewReady(page);
  const dense = page.getByTestId('tasklane-dense-results');
  const denseRows = dense.getByTestId('admin-users-desktop-results').locator('tbody tr');
  await expect(denseRows).toHaveCount(9);
  await expect(dense.getByTestId('admin-users-desktop-results').getByText(longName, { exact: true })).toBeVisible();

  await page.setViewportSize({ width: 390, height: 844 });
  const mobileResults = dense.getByTestId('admin-users-mobile-results');
  await expect(mobileResults).toBeVisible();
  const longCard = mobileResults.getByRole('article').filter({ hasText: longName });
  await expect(longCard).toHaveCount(1);
  const longText = longCard.getByText(longName, { exact: true });
  await expect(longText).toBeVisible();
  const containment = await longCard.evaluate((element) => ({
    scrollWidth: element.scrollWidth,
    clientWidth: element.clientWidth,
    right: element.getBoundingClientRect().right,
  }));
  expect(containment.scrollWidth).toBeLessThanOrEqual(containment.clientWidth);
  expect(containment.right).toBeLessThanOrEqual(390);
  await dense.getByRole('button', { name: 'More filters', exact: true }).click();
  await expect(dense.getByLabel('Organization', { exact: true })).toBeVisible();

  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-level-detail').click();
  await waitForLiveViewReady(page);
  const detailExcerpt = page.getByTestId('tasklane-production-detail-excerpt');
  await expect(detailExcerpt.getByTestId('tasklane-subject-name')).toHaveText('Alice');
  await expect(detailExcerpt.getByTestId('tasklane-subject-email')).toHaveText('alice@demo.tasklane.test');
  await expect(detailExcerpt.locator('.sg-status-mark[data-status="active"]')).toBeVisible();
  await expect(detailExcerpt.getByText('Acme Corp', { exact: true })).toBeVisible();
  await expect(detailExcerpt.getByText('member', { exact: true })).toBeVisible();
  const aliceId = (await detailExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(aliceId).toMatch(/^[0-9a-f-]{36}$/);
  const axe = await new AxeBuilder({ page }).include('#tasklane-production-detail-excerpt').analyze();
  expect(axe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);

  const mountedDetail = page.getByRole('link', { name: "Open Alice's mounted detail in Tasklane", exact: true });
  await expect(mountedDetail).toHaveAttribute('href', new RegExp(`/admin/users/${aliceId}\\?return_to=`));
  await mountedDetail.click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${aliceId}\\?return_to=`));
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Alice', exact: true })).toBeVisible();
  await expect(page.getByText('Acme Corp', { exact: true })).toBeVisible();
  const detailBreadcrumb = page.getByRole('navigation', { name: 'Breadcrumb' });
  const returnFromDetail = detailBreadcrumb.getByRole('link', { name: 'Users', exact: true });
  await expect(returnFromDetail).toHaveAttribute('href', aliceQuery);
  await returnFromDetail.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=alice%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);
  await expect(page.getByTestId('admin-users-desktop-results').getByText('alice@demo.tasklane.test')).toBeVisible();

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-level-audit').click();
  await waitForLiveViewReady(page);
  await expect(page.getByTestId('tasklane-story-audit-order').locator('li')).toHaveText(TASKLANE_AUDIT_ORDER);
  await expect(page.getByTestId('tasklane-audit-time-basis')).toContainText('login → start → stop');
  await expect(
    page.getByTestId('tasklane-production-audit-excerpt').getByText('Admin (operator) acting as Alice').first(),
  ).toBeVisible();

  const mountedAudit = page.getByRole('link', { name: "Open Alice's audit in Tasklane", exact: true });
  await expect(mountedAudit).toHaveAttribute(
    'href',
    new RegExp(`/admin/users/${aliceId}/audit\\?return_to=%2Fadmin%2Fusers%3Fq%3Dalice%2540demo\\.tasklane\\.test$`),
  );
  await mountedAudit.click();
  await expect(page).toHaveURL(
    new RegExp(`/admin/users/${aliceId}/audit\\?return_to=%2Fadmin%2Fusers%3Fq%3Dalice%2540demo\\.tasklane\\.test$`),
  );
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Alice', exact: true })).toBeVisible();
  const mountedCodes = await page.getByTestId('admin-audit-user-mobile-results').locator('code.sg-code').allTextContents();
  const mountedSeedActions = mountedCodes.map((code) => code.trim()).filter((code) => TASKLANE_AUDIT_ORDER.includes(code));
  expect(mountedSeedActions).toEqual(TASKLANE_AUDIT_ORDER);

  const auditBreadcrumb = page.getByRole('navigation', { name: 'Breadcrumb' });
  const returnFromAudit = auditBreadcrumb.getByRole('link', { name: 'Users', exact: true });
  await expect(returnFromAudit).toHaveAttribute('href', aliceQuery);
  await returnFromAudit.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=alice%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);
  await expect(page.getByTestId('admin-users-desktop-results').getByText('alice@demo.tasklane.test')).toBeVisible();
});

test('review tasklane named cases: Dave, Frank, Zoe and no matches stay distinct', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await loginDemoAdmin(page);
  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);

  await page.getByTestId('tasklane-level-control').click();
  await waitForLiveViewReady(page);
  const longIdentityLink = page.getByRole('link', { name: 'Long identity', exact: true });
  await expect(longIdentityLink).toHaveAttribute('href', '#tasklane-long-identity');
  await longIdentityLink.click();
  await expect(page).toHaveURL(/\/admin\/storybook\/support_controls#tasklane-long-identity$/);
  await expect(page.getByRole('heading', { name: 'Long identity', exact: true })).toBeVisible();

  const sparseActivityLink = page.getByRole('link', { name: 'Sparse activity', exact: true });
  await expect(sparseActivityLink).toHaveAttribute('href', '/admin/storybook/zoe_empty');
  await sparseActivityLink.click();
  await waitForLiveViewReady(page);
  await expect(page).toHaveURL(/\/admin\/storybook\/zoe_empty$/);
  await expect(page.getByRole('heading', { name: 'Zoe: empty detail', exact: true })).toBeVisible();

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);

  await page.getByTestId('tasklane-case-dave').click();
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Dave: locked and unconfirmed', exact: true })).toBeVisible();
  const daveExcerpt = page.getByTestId('tasklane-production-detail-excerpt');
  await expect(daveExcerpt.locator('.sg-status-mark[data-status="locked"]')).toBeVisible();
  await expect(daveExcerpt).toContainText('Unconfirmed');
  await expect(daveExcerpt).toContainText('Locked');
  const daveAxe = await new AxeBuilder({ page }).include('#tasklane-production-detail-excerpt').analyze();
  expect(daveAxe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);
  const daveId = (await daveExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(daveId).toMatch(/^[0-9a-f-]{36}$/);
  await page.getByRole('link', { name: "Open Dave's mounted detail in Tasklane", exact: true }).click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${daveId}$`));
  await waitForLiveViewReady(page);
  const mountedDave = page.getByRole('main');
  await expect(mountedDave.getByRole('heading', { name: 'Dave', exact: true })).toBeVisible();
  await expect(mountedDave.getByText('dave@demo.tasklane.test', { exact: true })).toBeVisible();
  await expect(mountedDave.locator('code.sg-code').filter({ hasText: daveId })).toBeVisible();
  await expect(mountedDave.locator('.sg-status-mark[data-status="unconfirmed"]')).toBeVisible();
  await expect(mountedDave.locator('.sg-status-pill').filter({ hasText: 'Unconfirmed' })).toBeVisible();
  await expect(mountedDave.locator('.sg-status-pill').filter({ hasText: 'Locked' })).toHaveCount(0);

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-case-frank').click();
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Frank: deletion scheduled', exact: true })).toBeVisible();
  const frankExcerpt = page.getByTestId('tasklane-production-detail-excerpt');
  await expect(frankExcerpt.locator('.sg-status-mark[data-status="deleting"]')).toBeVisible();
  await expect(frankExcerpt).toContainText('Deletion scheduled');
  const frankId = (await frankExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(frankId).toMatch(/^[0-9a-f-]{36}$/);
  await page.getByRole('link', { name: "Open Frank's mounted detail in Tasklane", exact: true }).click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${frankId}$`));
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-admin-shell .sg-status-mark[data-status="deleting"]')).toBeVisible();
  await expect(page.locator('.sg-admin-shell')).toContainText('Deletion scheduled');

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-case-zoe').click();
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Zoe: empty detail', exact: true })).toBeVisible();
  const zoeExcerpt = page.getByTestId('tasklane-production-detail-excerpt');
  for (const heading of ['No active sessions', 'No linked identities', 'No organizations', 'No recent audit activity']) {
    await expect(zoeExcerpt.getByText(heading, { exact: true })).toBeVisible();
  }
  const zoeAxe = await new AxeBuilder({ page }).include('#tasklane-production-detail-excerpt').analyze();
  expect(zoeAxe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);
  const zoeId = (await zoeExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(zoeId).toMatch(/^[0-9a-f-]{36}$/);
  const mountedZoe = page.getByRole('link', { name: "Open Zoe's mounted detail in Tasklane", exact: true });
  await mountedZoe.click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${zoeId}$`));
  await waitForLiveViewReady(page);
  for (const heading of ['No active sessions', 'No linked identities', 'No organizations', 'No recent audit activity']) {
    await expect(page.getByText(heading, { exact: true })).toBeVisible();
  }

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await page.getByTestId('tasklane-case-no-matches').click();
  const noMatchFrame = page.frameLocator('iframe[title="Tasklane no-match Users preview"]');
  await expect(noMatchFrame.getByTestId('tasklane-no-match-preview')).toBeVisible();
  await expect(noMatchFrame.getByText('No users match this view', { exact: true })).toBeVisible();
  await expect(noMatchFrame.getByText('No users match the active filters.', { exact: false })).toBeVisible();
  const noMatchLink = noMatchFrame.getByRole('link', { name: 'Open no-match search in Tasklane', exact: true });
  await expect(noMatchLink).toHaveAttribute('href', '/admin/users?q=no-such-user%40demo.tasklane.test');
  await noMatchLink.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=no-such-user%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);
  await expect(page.getByRole('main').getByText('No users match this view')).toBeVisible();

  await page.goto('/admin/storybook/support_investigation');
  await waitForLiveViewReady(page);
  await expect(page.getByTestId('tasklane-morgan-scope')).toHaveAttribute(
    'href',
    /\/admin\/organizations\/acme-corp\/users\/[0-9a-f-]+$/,
  );
});

test('review access: real roles, protected assets, and a revoked LiveView session', async ({ browser }) => {
  const baseURL = process.env.SIGRA_EXAMPLE_URL ?? 'http://127.0.0.1:4389';
  const assetPaths = enabledStorybookAssetPaths();
  const reviewPaths = [
    '/admin/storybook',
    '/admin/storybook/users',
    '/admin/storybook/iframe/users',
  ];
  const protectedPaths = [...reviewPaths, ...assetPaths];
  const adminContext = await browser.newContext({ baseURL });
  const adminPage = await adminContext.newPage();

  await loginDemoAdmin(adminPage);
  for (const path of reviewPaths) {
    await adminPage.goto(path);
    await waitForLiveViewReady(adminPage);
  }
  for (const path of assetPaths) {
    const response = await adminContext.request.get(path);
    expect(response.status(), `platform admin can load ${path}`).toBe(200);
    expect((await response.body()).byteLength).toBeGreaterThan(0);
  }

  await adminPage.goto('/admin/users');
  await waitForLiveViewReady(adminPage);
  await expect(adminPage.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();

  const actors = [
    {
      name: 'guest',
      expectedPath: '/users/log_in',
      login: undefined as ((page: import('@playwright/test').Page) => Promise<void>) | undefined,
    },
    {
      name: 'organization admin',
      expectedPath: '/app',
      login: loginDemoMorgan,
    },
    {
      name: 'ordinary user',
      expectedPath: '/app',
      login: (page: import('@playwright/test').Page) => loginDemoUser(page, 'alice@demo.tasklane.test', 'AliceDemoPass1!'),
    },
  ];

  for (const actor of actors) {
    const context = await browser.newContext({ baseURL });
    const page = await context.newPage();
    if (actor.login) await actor.login(page);

    for (const path of protectedPaths) {
      await expectReviewRedirect(context.request, path, baseURL, actor.expectedPath);
    }

    await page.goto('/admin/storybook/users');
    await expect.poll(() => new URL(page.url()).pathname).toBe(actor.expectedPath);
    await expect(page.getByTitle('Tasklane Users preview', { exact: true })).toHaveCount(0);
    await expect(page.getByText('PHOENIX STORYBOOK', { exact: true })).toHaveCount(0);
    await context.close();
  }

  let logoutDisconnectedLiveView = false;
  adminPage.on('websocket', (socket) => {
    if (new URL(socket.url()).pathname === '/live/websocket') {
      socket.on('close', () => {
        logoutDisconnectedLiveView = true;
      });
    }
  });
  await adminPage.goto('/admin/storybook/users');
  await waitForLiveViewReady(adminPage);
  expect(await adminPage.locator('[data-phx-session].phx-connected').count()).toBeGreaterThan(0);

  const logoutPage = await adminContext.newPage();
  await logoutPage.goto('/');
  await logoutPage.getByTestId('home-log-out').click();
  await expect(logoutPage).toHaveURL(/\/$/);
  await expect(logoutPage.getByText('Logged out successfully.', { exact: true })).toBeVisible();

  await expect.poll(() => logoutDisconnectedLiveView).toBe(true);
  await expect(adminPage.locator('[data-phx-session].phx-connected')).toHaveCount(0);
  await adminPage.goto('/admin/storybook/iframe/users');
  await expect.poll(() => new URL(adminPage.url()).pathname).toBe('/users/log_in');
  await expect(adminPage.locator('[data-phx-session].phx-connected')).toHaveCount(0);

  const catalogJsPath = assetPaths.find((path) => /\/js-[^/]+$/.test(path));
  expect(catalogJsPath, 'the positive control must include the regular catalog JavaScript bundle').toBeTruthy();
  await loginDemoAdmin(adminPage);

  let notifyCatalogJsFetched!: () => void;
  const catalogJsFetched = new Promise<void>((resolve) => {
    notifyCatalogJsFetched = resolve;
  });
  let releaseCatalogJs!: () => void;
  const catalogJsRelease = new Promise<void>((resolve) => {
    releaseCatalogJs = resolve;
  });
  let notifyCatalogJsFulfilled!: () => void;
  const catalogJsFulfilled = new Promise<void>((resolve) => {
    notifyCatalogJsFulfilled = resolve;
  });
  let catalogJsStatus = 0;
  let catalogJsBytes = 0;
  let liveSocketAttempts = 0;
  let liveSocketCloses = 0;
  let catalogJsRouteStarted = false;

  const catalogJsUrl = new URL(catalogJsPath!, baseURL).toString();
  await adminPage.route(catalogJsUrl, async (route) => {
    catalogJsRouteStarted = true;
    try {
      const response = await route.fetch();
      catalogJsStatus = response.status();
      catalogJsBytes = (await response.body()).byteLength;
      notifyCatalogJsFetched();
      await catalogJsRelease;
      await route.fulfill({ response });
    } finally {
      notifyCatalogJsFulfilled();
    }
  });

  try {
    const staticResponse = await adminPage.goto('/admin/storybook/users', { waitUntil: 'commit' });
    expect(staticResponse?.status(), 'the pre-logout catalog document must be authorized').toBe(200);
    await catalogJsFetched;
    expect(catalogJsStatus, 'the regular catalog bundle must be fetched before logout').toBe(200);
    expect(catalogJsBytes, 'the held bundle must contain the real stock client').toBeGreaterThan(0);

    adminPage.on('websocket', (socket) => {
      if (new URL(socket.url()).pathname !== '/live/websocket') return;
      liveSocketAttempts += 1;
      socket.on('close', () => {
        liveSocketCloses += 1;
      });
    });

    const staticDocument = await staticResponse!.text();
    expect(staticDocument).toContain('data-phx-session');
    await expect(adminPage.locator('[data-phx-session].phx-connected')).toHaveCount(0);
    expect(liveSocketAttempts, 'the held stock client must not connect before release').toBe(0);

    const delayedLogoutPage = await adminContext.newPage();
    await delayedLogoutPage.goto('/');
    await delayedLogoutPage.getByTestId('home-log-out').click();
    await expect(delayedLogoutPage).toHaveURL(/\/$/);
    await expect(delayedLogoutPage.getByText('Logged out successfully.', { exact: true })).toBeVisible();
    await expectReviewRedirect(
      adminContext.request,
      '/admin/storybook/iframe/users',
      baseURL,
      '/users/log_in',
    );

    releaseCatalogJs();
    await catalogJsFulfilled;
    await adminPage.waitForLoadState('load');
    await expect.poll(() => liveSocketAttempts).toBeGreaterThan(0);
    await expect.poll(async () => {
      const pathname = new URL(adminPage.url()).pathname;
      const connected = await adminPage.locator('[data-phx-session].phx-connected').count();
      return pathname === '/users/log_in' || liveSocketCloses > 0 || connected > 0;
    }).toBe(true);

    const redirectedAfterJoin = new URL(adminPage.url()).pathname === '/users/log_in';
    const rejectedSocketClosed = liveSocketCloses > 0;
    const denialOutcome = redirectedAfterJoin ? 'login_redirect' : 'socket_closed';
    expect(
      redirectedAfterJoin || rejectedSocketClosed,
      'the delayed ordinary client must observe the revoked session, not remain ambiguously pending',
    ).toBe(true);
    await expect(adminPage.locator('[data-phx-session].phx-connected')).toHaveCount(0);
    console.log(
      'STORYBOOK_DELAYED_START_OUTCOME=' +
        denialOutcome +
        ' websocket_attempts=' +
        liveSocketAttempts +
        ' protected_connected=0',
    );
  } finally {
    releaseCatalogJs();
    if (catalogJsRouteStarted) await catalogJsFulfilled;
    await adminPage.unroute(catalogJsUrl);
  }

  await adminContext.close();
});

test('review disabled: no review routes or assets, product LiveView still connects', async ({ page }) => {
  const assetPaths = enabledStorybookAssetPaths();
  const socketPaths: string[] = [];
  page.on('websocket', (socket) => socketPaths.push(new URL(socket.url()).pathname));
  const reviewPaths = [
    '/admin/storybook',
    '/admin/storybook/users',
    '/admin/storybook/iframe/users',
    ...assetPaths,
  ];

  await loginDemoAdmin(page);
  for (const path of reviewPaths) {
    const response = await page.request.get(path);
    expect(response.status(), `disabled launch does not serve ${path}`).toBe(404);
  }

  await page.goto('/admin/users');
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(page.getByTitle('Tasklane Users preview', { exact: true })).toHaveCount(0);
  await expect(page.getByText('PHOENIX STORYBOOK', { exact: true })).toHaveCount(0);
  expect(socketPaths).toContain('/live/websocket');

  const liveViewNames = await page.locator('[data-phx-view]').evaluateAll((nodes) =>
    nodes.map((node) => node.getAttribute('data-phx-view') ?? ''),
  );
  expect(liveViewNames.every((name) => !/storybook/i.test(name))).toBe(true);
});
