import AxeBuilder from '@axe-core/playwright';
import { expect, test, type FrameLocator, type Locator, type Page } from '@playwright/test';
import { mkdir, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { loginDemoAdmin, loginDemoMorgan, waitForLiveViewReady } from '../helpers/adminFlows';


const supportFolderPath = '/storybook/user_flows/support_investigations';
const investigationPath = `${supportFolderPath}/sign_in_investigation`;
const statusMarkIframe = 'iframe[srcdoc]';

async function setColorMode(page: Page, mode: 'Light' | 'Dark' | 'System') {
  const picker = page.getByRole('group', { name: 'Color mode' });
  await picker.getByText(mode, { exact: true }).click();
  await expect(picker.getByRole('radio', { name: mode, exact: true })).toBeChecked();
  await expect(page.locator('#psb-colormode-dropdown')).toHaveAttribute('data-psb-selected-mode', mode.toLowerCase());
}

function headerWidthDifference(header: Locator) {
  return header.evaluate((el) => {
    const canvas = el.closest('[data-phx-parent-id]') as HTMLElement;
    const { paddingLeft, paddingRight } = getComputedStyle(canvas);
    const width = canvas.clientWidth - parseFloat(paddingLeft) - parseFloat(paddingRight);
    return Math.abs(el.getBoundingClientRect().width - width);
  });
}

async function openPreviewScope(frame: FrameLocator, keyboard = false) {
  await frame.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  const trigger = frame.locator('summary.sg-scope-pill');
  if (keyboard) await trigger.press('Enter');
  else await trigger.click();
}

type StorybookAsset = {
  path: string;
  contentType: string;
  bytes: number;
  status: number;
};

const TASKLANE_AUDIT_ORDER = [
  'auth.login.success',
  'security.suspicious_login',
  'auth.login.success',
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
  expect(paths.every((path) => typeof path === 'string' && path.startsWith('/storybook/assets/'))).toBe(true);
  return paths as string[];
}

test('review support flow: show each step with its production screen', async ({ page }) => {
  const investigation = page.getByTestId('tasklane-support-investigation');
  const storybookAssets: Promise<StorybookAsset>[] = [];
  const storybookAssetPaths = new Set<string>();
  const storybookAssetStatuses: Array<{ path: string; status: number }> = [];

  page.on('response', (response) => {
    const url = new URL(response.url());
    if (!url.pathname.startsWith('/storybook/assets/')) return;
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

  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(investigationPath);
  await waitForLiveViewReady(page);

  const steps = investigation.getByRole('list', { name: 'Support investigation steps', exact: true });
  await expect(steps.getByRole('listitem')).toHaveCount(4);
  const titles = [
    'Find Alice in Users',
    "Inspect Alice's account",
    'Review the audit history',
    'Return to the same Users search',
  ];
  await expect(
    page.getByText(/defined in guides\/reference\/admin-persona-jtbd-rubric\.md under Operator Flows/),
  ).toBeVisible();
  const summary = investigation.getByRole('list', { name: 'Step summary' });
  await expect(summary.getByRole('listitem')).toHaveText(titles);
  await expect(steps.getByRole('heading')).toHaveText(titles.map((title, i) => `${i + 1}. ${title}`));
  const supportStepIds = [
    'tasklane-step-find-user',
    'tasklane-step-account-detail',
    'tasklane-step-audit',
    'tasklane-step-return-search',
  ];
  for (const [i, stepId] of supportStepIds.entries()) {
    const headingLink = steps.getByRole('heading').nth(i).getByRole('link');
    await expect(headingLink).toHaveAccessibleName(`${i + 1}. ${titles[i]}`);
    await expect(headingLink).toHaveAttribute('href', `#${stepId}`);
  }
  await expect(investigation.locator(':scope > :last-child')).toHaveClass('tasklane-flow-steps');
  await expect(steps.locator('iframe.tasklane-flow-preview')).toHaveCount(4);
  await expect(steps.getByText(/Search for alice@demo\.tasklane\.test/)).toBeVisible();

  const usersFrameSelector = `iframe[title="Step 1: Alice's filtered Users screen"]`;
  const usersFrameElement = investigation.locator(usersFrameSelector);
  await usersFrameElement.scrollIntoViewIfNeeded();
  const users = page.frameLocator(usersFrameSelector);
  const userSearch = users.getByRole('search', { name: 'User search', exact: true });
  await expect(users.getByRole('link', { name: /Open Alice in Tasklane/ })).toHaveCount(0);
  await expect(userSearch).toBeVisible();
  await expect(userSearch).not.toHaveClass(/sg-filter-panel/);
  await expect(userSearch.locator('.sg-card')).toHaveCount(0);
  await expect(users.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(users.getByRole('navigation', { name: 'Breadcrumb', exact: true })).toHaveCount(0);
  await expect(users.getByRole('heading', { name: 'Find users', exact: true })).toHaveCount(0);
  await expect(users.getByRole('region', { name: 'User health summary' })).toBeVisible();
  await expect(users.locator('.sg-metric-grid--compact .sg-metric__subvalue')).toHaveCount(0);
  await expect(users.getByText('Showing all 1 user', { exact: true })).toHaveCount(0);
  await expect(users.getByRole('link', { name: 'Clear filters', exact: true })).toBeVisible();
  await expect(users.getByRole('link', { name: /Remove filter Search:/ })).toHaveCount(0);
  await expect(users.getByRole('link', { name: 'Clear all', exact: true })).toHaveCount(0);
  await expect(users.getByRole('checkbox', { name: 'Confirmed', exact: true })).toHaveCount(0);

  const aliceRow = users.getByTestId('admin-users-desktop-results').locator('tbody tr');
  await expect(aliceRow).toContainText('alice@demo.tasklane.test');
  await expect(aliceRow).toContainText('Acme Corp');
  await expect(aliceRow).toContainText('Active');

  const detailFrameSelector = `iframe[title="Step 2: Alice's User Detail screen"]`;
  await investigation.locator(detailFrameSelector).scrollIntoViewIfNeeded();
  const detail = page.frameLocator(detailFrameSelector);
  await expect(detail.getByRole('heading', { name: 'Alice', exact: true })).toBeVisible();
  await expect(detail.getByRole('heading', { name: 'Recent audit', exact: true })).toBeVisible();
  const detailBreadcrumb = detail.getByRole('navigation', { name: 'Breadcrumb', exact: true });
  await expect(detailBreadcrumb.locator('.sg-breadcrumb__item')).toHaveText([
    'Users',
    'alice@demo.tasklane.test',
  ]);
  const detailNavigation = detail.getByRole('navigation', { name: 'Admin navigation' });
  await expect(detailNavigation.getByRole('link', { name: 'Users', exact: true }))
    .toHaveAttribute('aria-current', 'page');

  const auditFrameSelector = `iframe[title="Step 3: Alice's User Audit screen"]`;
  const auditSummaryLink = summary.getByRole('link', { name: 'Review the audit history' });
  await auditSummaryLink.focus();
  await auditSummaryLink.press('Enter');
  await expect(page).toHaveURL(investigationPath + '#tasklane-step-audit');
  await expect(steps.getByRole('heading', { name: '3. Review the audit history' })).toBeInViewport();
  const audit = page.frameLocator(auditFrameSelector);
  await expect(audit.getByRole('heading', { name: 'Audit for Alice', exact: true })).toBeVisible();
  const auditBreadcrumb = audit.getByRole('navigation', { name: 'Breadcrumb', exact: true });
  await expect(auditBreadcrumb.locator('.sg-breadcrumb__item')).toHaveText([
    'Users',
    'alice@demo.tasklane.test',
    'Audit',
  ]);
  const auditNavigation = audit.getByRole('navigation', { name: 'Admin navigation' });
  await expect(auditNavigation.getByRole('link', { name: 'Audit', exact: true }))
    .toHaveAttribute('aria-current', 'page');
  const desktopAudit = audit.getByTestId('admin-audit-user-desktop-results');
  await expect(desktopAudit.getByText('Impersonation ended', { exact: true })).toHaveCount(1);
  await expect(desktopAudit.getByText('Impersonation started', { exact: true })).toHaveCount(1);

  const returnFrameSelector = `iframe[title="Step 4: Alice's restored Users search"]`;
  await investigation.locator(returnFrameSelector).scrollIntoViewIfNeeded();
  const restoredUsers = page.frameLocator(returnFrameSelector);
  await expect(restoredUsers.getByRole('textbox', { name: 'Search', exact: true }))
    .toHaveValue('alice@demo.tasklane.test');
  await expect(restoredUsers.getByTestId('admin-users-desktop-results'))
    .toContainText('alice@demo.tasklane.test');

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

test('review suspected compromise: scope the response and verify the sessions', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(`${supportFolderPath}/suspected_compromise`);
  await waitForLiveViewReady(page);

  const flow = page.getByTestId('tasklane-suspected-compromise');
  const steps = flow.getByRole('list', { name: 'Suspected compromise steps', exact: true });
  const titles = [
    'Find Alice and confirm the account',
    'Compare recent sign-ins with the report',
    'Review the active sessions',
    'Confirm the sessions that will end',
    'Verify which sessions remain',
  ];

  await expect(steps.getByRole('listitem')).toHaveCount(5);
  const summary = flow.getByRole('list', { name: 'Step summary' });
  await expect(summary.getByRole('listitem')).toHaveText(titles);
  await expect(steps.getByRole('heading')).toHaveText(titles.map((title, i) => `${i + 1}. ${title}`));
  const compromiseStepIds = [
    'tasklane-step-confirm-account',
    'tasklane-step-compare-sign-ins',
    'tasklane-step-review-sessions',
    'tasklane-step-confirm-revocation',
    'tasklane-step-verify-sessions',
  ];
  for (const [i, stepId] of compromiseStepIds.entries()) {
    const headingLink = steps.getByRole('heading').nth(i).getByRole('link');
    await expect(headingLink).toHaveAccessibleName(`${i + 1}. ${titles[i]}`);
    await expect(headingLink).toHaveAttribute('href', `#${stepId}`);
  }
  const compareHeading = steps.getByRole('heading', { name: '2. Compare recent sign-ins with the report' });
  await compareHeading.getByRole('link').click();
  await expect(page).toHaveURL(`${supportFolderPath}/suspected_compromise#tasklane-step-compare-sign-ins`);
  await expect(compareHeading).toBeInViewport();
  await expect(steps.locator('iframe.tasklane-flow-preview')).toHaveCount(5);

  const usersSelector = `iframe[title="Step 1: Alice's filtered Users screen"]`;
  await flow.locator(usersSelector).scrollIntoViewIfNeeded();
  const users = page.frameLocator(usersSelector);
  const aliceUsersRow = users.getByTestId('admin-users-desktop-results').locator('tbody tr');
  await expect(aliceUsersRow).toContainText('Last activity: 2026-05-14 09:07');
  await expect(users.locator('body')).not.toContainText('None recorded');

  const stepTwoAuditSelector = `iframe[title="Step 2: Alice's User Audit screen"]`;
  await flow.locator(stepTwoAuditSelector).scrollIntoViewIfNeeded();
  const stepTwoAudit = page.frameLocator(stepTwoAuditSelector);
  const stepTwoAuditResults = stepTwoAudit.getByTestId('admin-audit-user-desktop-results');
  await expect(stepTwoAuditResults).toBeVisible();
  await expect(stepTwoAuditResults).toContainText('2026-05-14 09:07:00');
  await expect(stepTwoAuditResults).toContainText('2026-05-14 07:10:12');
  await expect(stepTwoAuditResults).toContainText('Suspicious sign-in detected');

  const headerGround = await stepTwoAuditResults.locator('thead th').first().evaluate((th) => {
    const panel = th.closest('.sg-table-panel');
    if (!panel) throw new Error("audit header ground must reach the panel's left edge: no panel ancestor");
    return { thX: th.getBoundingClientRect().x, panelX: panel.getBoundingClientRect().x };
  });
  expect(
    Math.abs(headerGround.thX - headerGround.panelX),
    "audit header ground must reach the panel's left edge",
  ).toBeLessThan(0.5);

  const toneRow = stepTwoAuditResults.locator('tbody tr[data-tone]').first();
  await expect(toneRow).toBeVisible();
  const toneEdge = await toneRow.locator('td').first().evaluate((td) => {
    const style = getComputedStyle(td);
    return { borderLeftWidth: style.borderLeftWidth, boxShadow: style.boxShadow };
  });
  expect(toneEdge.borderLeftWidth, 'tone edge must not use a collapsed border').toBe('0px');
  expect(toneEdge.boxShadow, 'tone edge must be an inset shadow').toContain('inset');
  expect(toneEdge.boxShadow, 'tone edge must paint a 3px stripe').toContain('3px');

  const sessionsSelector = `iframe[title="Step 3: Alice's Sessions screen"]`;
  await flow.locator(sessionsSelector).scrollIntoViewIfNeeded();
  const sessions = page.frameLocator(sessionsSelector);
  await sessions.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  await expect(sessions.getByRole('heading', { name: 'Alice', exact: true })).toBeVisible();
  await expect(sessions.getByText('3 active sessions', { exact: true })).toBeVisible();
  await expect(sessions.getByText('198.51.100.24', { exact: true }).first()).toBeVisible();
  await expect(sessions.getByText('203.0.113.47', { exact: true })).toBeVisible();
  await expect(sessions.getByRole('button', { name: 'Revoke all sessions', exact: true })).toHaveCount(1);
  await expect(sessions.getByRole('button', { name: 'Revoke session', exact: true })).toHaveCount(3);

  const confirmSelector = `iframe[title="Step 4: Revoke all sessions confirmation"]`;
  await flow.locator(confirmSelector).scrollIntoViewIfNeeded();
  const confirmation = page.frameLocator(confirmSelector);
  await confirmation.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  const dialog = confirmation.getByRole('dialog');
  await expect(dialog).toBeVisible();
  await expect(dialog.getByText('Revoke all sessions?', { exact: true })).toBeVisible();
  await expect(dialog).toContainText('All active sessions for Alice across devices will end immediately.');
  await confirmation.getByRole('button', { name: 'Cancel', exact: true }).click();
  await expect(dialog).toHaveCount(0);
  await confirmation.getByRole('button', { name: 'Revoke all sessions', exact: true }).click();
  await expect(dialog).toBeVisible();
  await expect(dialog.getByText('Revoke all sessions?', { exact: true })).toBeVisible();

  const afterSelector = `iframe[title="Step 5: Alice's sessions after revocation"]`;
  await flow.locator(afterSelector).scrollIntoViewIfNeeded();
  const after = page.frameLocator(afterSelector);
  await after.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  await expect(after.getByText('No active sessions', { exact: true })).toBeVisible();
  await expect(after.getByRole('button', { name: 'Revoke session', exact: true })).toHaveCount(0);
});

test('review fidelity: preserve native shell and prove the production Users iframe', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/screens/users/filtered_results');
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
  await expect(story.locator('.sg-page-header--users h1')).toHaveText('Users');
  await expect(story.locator('.sg-page-header--users h1')).toBeVisible();
  await expect(story.getByRole('navigation', { name: 'Breadcrumb', exact: true })).toHaveCount(0);
  await expect(story.getByRole('region', { name: 'User health summary' })).toBeVisible();
  await expect(story.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(story.getByRole('button', { name: 'Search', exact: true })).toBeVisible();
  await expect(story.getByRole('link', { name: 'Open user', exact: true })).toHaveCount(1);
  await expect(
    story.getByTestId('admin-users-mobile-results').locator('.sg-status-mark[data-status="active"]'),
  ).toBeVisible();

  const iframeResponse = await page.request.get('/storybook/iframe/screens/users/filtered_results');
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
    story.locator('section.sg-admin-shell').evaluate((shell) => {
      const styles = getComputedStyle(shell);
      return {
        panel: styles.getPropertyValue('--sg-color-panel').trim().toLowerCase(),
        brand: styles.getPropertyValue('--sg-color-brand-strong').trim().toLowerCase(),
        ink: styles.getPropertyValue('--sg-color-ink').trim().toLowerCase(),
      };
    });

  await setColorMode(page, 'Light');
  await expect(story.locator('html')).toHaveAttribute('data-sg-admin-theme', 'light');
  const lightTokens = await readThemeTokens();
  expect(lightTokens.panel).toBe('#ffffff');
  expect(lightTokens.brand).toBe('#9a3412');
  expect(lightTokens.ink).toBe('#1f1a17');

  await setColorMode(page, 'Dark');
  await expect(story.locator('html')).toHaveAttribute('data-sg-admin-theme', 'dark');
  const darkTokens = await readThemeTokens();
  expect(darkTokens.panel).toBe('#221b17');
  expect(darkTokens.brand).toBe('#f08a55');
  expect(darkTokens.ink).toBe('#f3eee8');

  await page.emulateMedia({ colorScheme: 'light' });
  await setColorMode(page, 'System');
  await expect.poll(readThemeTokens).toEqual(lightTokens);

  await page.emulateMedia({ colorScheme: 'dark' });
  await expect.poll(readThemeTokens).toEqual(darkTokens);

  await page.emulateMedia({ colorScheme: 'light' });
  await expect.poll(readThemeTokens).toEqual(lightTokens);
  const chromeAfterThemeChanges = await page.evaluate(() => ({
    stylesheets: Array.from(document.querySelectorAll<HTMLLinkElement>('link[rel="stylesheet"]'))
      .map((link) => new URL(link.href).pathname),
    bodyColor: getComputedStyle(document.body).color,
    bodyBackground: getComputedStyle(document.body).backgroundColor,
    productShellCount: document.querySelectorAll('.sg-admin-shell').length,
  }));
  expect(chromeAfterThemeChanges).toEqual(catalogShell);

  await page.goto('/storybook/primitives/status_mark');
  await waitForLiveViewReady(page);
  await expect(page.frameLocator(statusMarkIframe).locator('.sg-status-mark[data-status="active"]')).toContainText('Active');

  await page.goto('/storybook/iframe/screens/users/filtered_results');
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-page-header--users h1')).toHaveText('Users');
  await expect(page.locator('.sg-page-header--users h1')).toHaveClass(/sg-visually-hidden/);
  await expect(page.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Search', exact: true })).toBeVisible();
  const openUserLink = page.getByRole('link', { name: 'Open user', exact: true });
  await expect(openUserLink).toHaveAttribute('href', /\/admin\/users\/[0-9a-f-]+\?return_to=/);

  const axe = await new AxeBuilder({ page }).include('section.sg-admin-shell').analyze();
  expect(axe.violations.flatMap(({ id, nodes }) =>
    nodes.map(({ target }) => `${id}: ${target.join(' ')}`),
  )).toEqual([]);

  const focusEvidence: { searchRing?: string; openUserFocused?: boolean } = {};
  let searchSeen = false;
  let openUserAfterSearch = false;
  for (let index = 0; index < 80 && !openUserAfterSearch; index += 1) {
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
      const expectedRing = await page.locator('section.sg-admin-shell').evaluate((shell) => {
        const probe = document.createElement('input');
        probe.style.boxShadow = 'var(--sg-focus-ring)';
        shell.appendChild(probe);
        const value = getComputedStyle(probe).boxShadow;
        probe.remove();
        return value;
      });
      const expectedRingToken = await page.locator('section.sg-admin-shell').evaluate((shell) =>
        getComputedStyle(shell).getPropertyValue('--sg-focus-ring').trim(),
      );
      const searchInput = page.locator('input.sg-input[name="q"]');
      await expect.poll(() => searchInput.evaluate((input) => getComputedStyle(input).boxShadow)).toBe(expectedRing);
      focusEvidence.searchRing = await searchInput.evaluate((input) => getComputedStyle(input).boxShadow);
      expect(focusEvidence.searchRing.match(/(?:rgba?|oklab)\([^)]*\)/g) ?? []).toHaveLength(2);
      expect(active.focusRingToken).toBe(expectedRingToken);
    }

    if (active?.tag === 'A' && active.name === 'Open user' && searchSeen) {
      focusEvidence.openUserFocused = active.focusVisible;
      openUserAfterSearch = true;
    }
  }

  expect(searchSeen).toBe(true);
  expect(focusEvidence.openUserFocused).toBe(true);
  await page.keyboard.press('Enter');
  await expect(page).toHaveURL(/\/users\/log_in$/);

  const widths = [
    { width: 1280, desktop: true },
    { width: 1024, desktop: true },
    { width: 1023, desktop: false },
    { width: 390, desktop: false },
  ];
  for (const { width, desktop } of widths) {
    await page.setViewportSize({ width, height: 900 });
    await page.goto('/storybook/iframe/screens/users/filtered_results');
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
      const aliceId = (await cards.getByRole('button', { name: /^Copy user ID / }).first().textContent())?.trim();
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

test.describe('review catalog time preference', () => {
  // A zone that differs from UTC, so a leaked Local preference would visibly
  // change the rendered timestamp text.
  test.use({ timezoneId: 'America/New_York' });

  test('pin previews to UTC despite a stored reviewer choice', async ({ page }) => {
    // A reviewer who prefers Local in the app must not change what the catalog
    // captures. Seed the stored preference before any frame loads.
    await page.addInitScript(() => {
      window.localStorage.setItem('sigra.admin.timestamps', 'local');
    });

    await page.goto('/storybook/screens/user_audit');
    const audit = page.frameLocator('iframe[title="Tasklane user audit preview"]');
    await audit.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });

    // The iframe root carries the layout's forced UTC pin, not the stored Local
    // preference: the shell's own bootstrap is gated off under storybook_preview
    // and admin_hooks.js never applies the stored preference at module load.
    await expect(audit.locator('html')).toHaveAttribute('data-sg-admin-time-preference', 'utc');

    // Both preference switches are hidden in the catalog; the in-app shell keeps
    // them (proven by the ExUnit render test).
    await expect(audit.locator('.sg-time-switch')).toHaveCount(0);
    await expect(audit.locator('.sg-theme-switch')).toHaveCount(0);

    const timestamps = audit.locator('[data-utc]');
    await expect.poll(() => timestamps.count()).toBeGreaterThan(0);
    await expect(timestamps.first()).toHaveAttribute('title', /^Local: /);

    // Every timestamp still shows the server-rendered UTC text. If the stored
    // Local preference had leaked through, the formatter would have written the
    // New York rendering here instead.
    const rows = await timestamps.evaluateAll((elements) =>
      elements.map((element) => {
        const iso = element.getAttribute('data-utc') ?? '';
        const date = new Date(iso);
        const pad = (value: number) => String(value).padStart(2, '0');
        const utc =
          `${date.getUTCFullYear()}-${pad(date.getUTCMonth() + 1)}-${pad(date.getUTCDate())}` +
          ` ${pad(date.getUTCHours())}:${pad(date.getUTCMinutes())}:${pad(date.getUTCSeconds())}`;
        const local =
          `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}` +
          ` ${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
        return {
          text: (element.querySelector('time') ?? element).textContent?.trim() ?? '',
          title: element.getAttribute('title'),
          local,
          utc,
        };
      }),
    );

    expect(rows.length).toBeGreaterThan(0);
    for (const row of rows) {
      expect(row.text).toMatch(/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/);
      expect(row.text).toBe(row.utc);
      expect(row.title).toMatch(new RegExp(`^Local: ${row.local} (EST|EDT)$`));
    }

    const first = timestamps.first();
    await first.evaluate((element) => {
      element.removeAttribute('title');
      element.removeAttribute('data-sg-time-formatted');
    });
    await expect(first).toHaveAttribute('title', rows[0].title!);
    await expect(first).toHaveAttribute('data-sg-time-formatted', '');
    await expect(first.locator('time')).toHaveText(rows[0].utc);
    await expect(audit.locator('.sg-time-switch, .sg-theme-switch')).toHaveCount(0);
  });
});

test('review navigation: browse the catalog and switch themes in one click', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.emulateMedia({ colorScheme: 'light' });
  await page.goto('/storybook/support_investigation');
  await expect(page).toHaveURL(investigationPath);
  await waitForLiveViewReady(page);

  const branches = page.locator('#psb-sidebar nav > ul > li');
  const names = ['User Flows', 'Screens', 'Areas', 'Patterns', 'Primitives'];
  await expect(branches).toHaveCount(names.length);
  for (const [index, name] of names.entries()) {
    await expect(branches.nth(index).locator(':scope > [phx-value-path]')).toHaveText(name);
  }
  const supportFolder = branches.nth(0).locator('li').filter({
    has: page.locator(`:scope > [phx-value-path="${supportFolderPath}"]`),
  });
  await expect(supportFolder.locator(':scope > [phx-value-path]')).toHaveText('Support Investigation');
  await expect(supportFolder.getByRole('link', { name: 'Sign-in Investigation', exact: true })).toBeVisible();
  await expect(branches.nth(3).getByRole('link', { name: 'Audit Activity' })).toBeVisible();
  await branches.nth(1).getByText('Users', { exact: true }).click();
  await expect(branches.nth(1).getByRole('link', { name: 'No Matches' })).toHaveAttribute(
    'href',
    '/storybook/screens/users/no_matches',
  );
  await branches.nth(2).getByText('Identity and Activity', { exact: true }).click();
  await expect(branches.nth(2).getByRole('link', { name: 'Dave · Locked and Unconfirmed' })).toBeVisible();

  const guide = page.getByTestId('tasklane-support-investigation');
  await expect(guide.getByRole('list', { name: 'Step summary' })).toBeVisible();
  await expect(guide.locator('[class^="sg-"], [class*=" sg-"]')).toHaveCount(0);
  await expect(guide.locator('iframe.tasklane-flow-preview')).toHaveCount(4);

  const picker = page.getByRole('group', { name: 'Color mode' });
  await expect(picker.getByRole('radio')).toHaveCount(3);
  await expect(page.locator('button').filter({ has: page.locator('#psb-colormode-dropdown') })).toBeHidden();
  await setColorMode(page, 'Light');
  await picker.getByRole('radio', { name: 'Light' }).focus();
  await page.keyboard.press('ArrowRight');
  await expect(picker.getByRole('radio', { name: 'Dark' })).toBeChecked();
  await expect(page.locator('#psb-colormode-dropdown')).toHaveAttribute('data-psb-selected-mode', 'dark');
  await setColorMode(page, 'System');
  await page.emulateMedia({ colorScheme: 'dark' });

  await branches.nth(4).getByRole('link', { name: 'Status Mark' }).click();
  const primitive = page.frameLocator(statusMarkIframe);
  await expect(primitive.locator('.sg-status-mark')).toHaveCSS('gap', '8px');
  await expect(primitive.locator('.sg-admin-shell')).toHaveAttribute('data-theme', 'dark');
});

test('review controls: inspect the top bar, filter flags, and select in isolation', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/areas/admin_top_bar/global');
  await expect(page).toHaveURL('/storybook/areas/admin_top_bar/global');
  await waitForLiveViewReady(page);
  const globalBar = page.frameLocator('iframe[title="Tasklane global top bar preview"]');

  const globalLogo = globalBar.getByRole('link', { name: 'Sigra admin overview', exact: true });
  await expect(globalLogo).toHaveText('');
  await expect(globalLogo).toHaveAttribute('href', '/admin');
  await expect(globalBar.locator('.sg-scope-pill')).toHaveText('Global');
  await expect(globalBar.locator('.sg-scope-pill')).toHaveCSS('padding-inline-start', '12px');
  await openPreviewScope(globalBar, true);
  await expect(globalBar.getByRole('link', { name: 'Acme Corp overview', exact: true }))
    .toHaveAttribute('href', '/admin/organizations/acme-corp');
  await expect(globalBar.getByRole('searchbox')).toHaveCount(0);
  await expect.poll(() => headerWidthDifference(globalBar.locator('.sg-admin-topbar'))).toBeLessThan(1);

  await page.locator('#psb-sidebar').getByRole('link', { name: 'Acme Corp', exact: true }).click();
  await expect(page).toHaveURL('/storybook/areas/admin_top_bar/acme');
  const acme = page.frameLocator('iframe[title="Tasklane Acme top bar preview"]');
  const acmeLogo = acme.getByRole('link', { name: 'Sigra admin overview', exact: true });
  await expect(acmeLogo).toHaveText('');
  await expect(acmeLogo).toHaveAttribute('href', '/admin/organizations/acme-corp');
  const scopeControl = acme.locator('.sg-scope-switch > summary');
  await expect(scopeControl).toHaveText('Org · Acme Corp');
  await expect(acme.getByRole('button', { name: 'Acme Corp', exact: true })).toHaveCount(0);
  await openPreviewScope(acme);
  await expect(acme.getByRole('link', { name: 'Global', exact: true })).toBeVisible();
  await setColorMode(page, 'Dark');
  await expect(acme.locator('.sg-brand-mark__image--dark')).toHaveCSS('opacity', '1');

  await page.setViewportSize({ width: 390, height: 844 });
  await expect.poll(() => headerWidthDifference(acme.locator('.sg-admin-topbar'))).toBeLessThan(1);
  const scopeMenu = acme.locator('.sg-scope-switch__menu');
  if (!(await scopeMenu.isVisible())) await openPreviewScope(acme);
  await expect(scopeMenu).toBeVisible();
  await expect.poll(() => scopeMenu.evaluate((el) => {
    const { bottom, right, left } = el.getBoundingClientRect();
    const viewport = el.ownerDocument.documentElement;
    return bottom <= viewport.clientHeight && left >= 0 && right <= viewport.clientWidth;
  })).toBe(true);
  await page.goto('/storybook/patterns/quick_filters');
  const flags = page.frameLocator('iframe[title="Tasklane quick filters preview"]');
  await expect(flags.getByRole('checkbox', { name: 'MFA', exact: true })).toBeChecked();
  await flags.getByRole('checkbox', { name: 'Confirmed', exact: true }).check();
  await expect(flags.getByRole('checkbox', { name: 'Confirmed', exact: true })).toBeChecked();

  await page.goto('/storybook/areas/audit_filter_panel/initial');
  const filters = page.frameLocator('iframe[title="Tasklane audit filter panel preview"]');
  await filters.getByText('More filters', { exact: true }).click();
  const outcome = filters.getByRole('combobox', { name: 'Outcome' });
  await expect(outcome).toHaveCSS('appearance', 'none');
  const caret = filters.locator('.sg-select-field__caret');
  await expect(caret).toHaveCSS('inset-inline-end', '12px');
  await outcome.selectOption('failure');
  await expect(outcome).toHaveValue('failure');
  await expect(page.getByRole('group', { name: 'Color mode' }).getByRole('radio', { name: 'Dark' })).toBeChecked();
});

test('review search actions: clear from either focus state with or without LiveView', async ({ page }) => {
  const actionsPath = '/storybook/patterns/search_actions';
  await page.route('**/assets/js/app.js*', (route) => route.abort());
  await page.goto(actionsPath);
  const actions = page.frameLocator('iframe[title="Tasklane search actions preview"]');
  const search = actions.getByRole('textbox', { name: 'Search', exact: true });
  const clear = actions.getByRole('button', { name: 'Clear', exact: true });
  await expect(search).toHaveValue('alice@demo.tasklane.test');
  await expect(search).not.toBeFocused();
  await clear.click();
  await expect(search).toHaveValue('');
  await search.fill('Alice');
  await search.press('Enter');
  await expect(search).toHaveValue('Alice');
  await expect(search).toBeFocused();
  await clear.click();
  await expect(search).toHaveValue('');
  await search.fill('Beta');
  await search.press('Tab');
  await expect(search).not.toBeFocused();
  await clear.press('Space');
  await expect(search).toHaveValue('');
  await expect(clear).toBeVisible();
  await expect(page).toHaveURL(actionsPath);

  await page.unroute('**/assets/js/app.js*');
  await page.reload();
  await actions.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  await expect(search).toHaveValue('alice@demo.tasklane.test');
  await expect(search).not.toBeFocused();
  await clear.click();
  await expect(search).toHaveValue('');
});

test('review search patterns: suggest organizations', async ({ page }) => {
  await page.goto('/storybook/patterns/organization_filter');
  const pattern = page.frameLocator('iframe[title="Tasklane organization filter preview"]');
  await pattern.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  const organization = pattern.getByRole('textbox', { name: 'Organization', exact: true });
  const choices = pattern.getByRole('list', { name: 'Organization suggestions' });
  await expect(choices).toHaveCount(0);
  await organization.focus();
  await expect(choices.getByRole('button')).toHaveCount(2);
  await expect(choices.getByRole('button', { name: /Acme Corp/ })).toHaveCSS('text-align', 'start');
  await expect(choices.getByText('acme-corp', { exact: true })).toHaveCSS('font-weight', '400');
  await organization.fill('Braemar');
  await expect(pattern.getByRole('status').filter({ hasText: 'No organizations match.' })).toBeVisible();
  await organization.fill('ACME');
  const acme = pattern.getByRole('button', { name: /Acme Corp/ });
  await expect(acme).toBeVisible();
  await organization.press('Tab');
  await expect(acme).toBeFocused();
  await acme.press('Enter');
  await expect(organization).toHaveValue('acme-corp');
  await expect(organization).toBeFocused();
  await expect(acme).toHaveCount(0);

  await page.goto('/storybook/screens/users/filtered_results');
  const users = page.frameLocator('iframe[title="Tasklane Users preview"]');
  await users.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  await users.getByRole('button', { name: 'More filters' }).click();
  const usersOrganization = users.getByRole('textbox', { name: 'Organization', exact: true });
  await usersOrganization.click();
  await expect(users.getByRole('list', { name: 'Organization suggestions' }).getByRole('button')).toHaveCount(2);
  await usersOrganization.fill('beta-lab');
  await expect(users.getByRole('button', { name: /Acme Corp/ })).toHaveCount(0);
  await users.getByRole('button', { name: /Beta Labs/ }).click();
  await expect(usersOrganization).toHaveValue('beta-labs');

  await loginDemoAdmin(page);
  await page.goto('/admin/users');
  await waitForLiveViewReady(page);
  await page.getByRole('button', { name: 'More filters' }).click();
  const mountedOrganization = page.getByRole('textbox', { name: 'Organization', exact: true });
  await mountedOrganization.fill('Acme');
  await page.getByRole('button', { name: /Acme Corp/ }).click();
  await page.getByRole('button', { name: 'Search', exact: true }).click();
  await expect(page).toHaveURL(/[?&]organization=acme-corp(&|$)/);
  const results = page.getByTestId('admin-users-desktop-results');
  await expect(results.getByText('alice@demo.tasklane.test', { exact: true })).toBeVisible();
  await expect(results.getByText('bob@demo.tasklane.test', { exact: true })).toHaveCount(0);

  await page.goto('/admin/organizations/acme-corp/users');
  await waitForLiveViewReady(page);
  await page.getByRole('button', { name: 'More filters' }).click();
  await mountedOrganization.fill('Beta');
  await expect(page.getByText('No organizations match.', { exact: true })).toBeVisible();
  await mountedOrganization.fill('Acme');
  await expect(page.getByRole('button', { name: /Acme Corp/ })).toBeVisible();
});

test('review scope cases: empty, search threshold, recent organizations, restricted access and outage', async ({ page }) => {
  await page.goto('/storybook/areas/admin_top_bar/empty');
  const peers = page.getByRole('navigation', { name: 'Stories in Admin Top Bar' });
  const empty = page.frameLocator('iframe[title="No organizations top bar"]');
  await expect(empty.getByText('No organizations available.')).toHaveCount(0);
  await expect(empty.getByText('Loading organizations…')).toHaveCount(0);
  await openPreviewScope(empty);
  await expect(empty.getByText('No organizations available.')).toBeVisible();
  await expect(empty.getByRole('searchbox')).toHaveCount(0);

  await peers.getByRole('link', { name: 'One Organization', exact: true }).click();
  const single = page.frameLocator('iframe[title="One organization top bar"]');
  await openPreviewScope(single);
  await expect(single.locator('.sg-scope-switch__results').getByRole('link')).toHaveText(['Acme Corp overview']);
  await expect(single.getByRole('searchbox')).toHaveCount(0);

  await peers.getByRole('link', { name: 'Five Organizations', exact: true }).click();
  const five = page.frameLocator('iframe[title="Five organizations top bar"]');
  await openPreviewScope(five);
  await expect(five.locator('.sg-scope-switch__results').getByRole('link')).toHaveCount(5);
  await expect(five.getByRole('searchbox')).toHaveCount(0);

  await peers.getByRole('link', { name: 'Six Organizations', exact: true }).click();
  const six = page.frameLocator('iframe[title="Six organizations top bar"]');
  await openPreviewScope(six);
  await expect(six.getByRole('searchbox')).toBeVisible();
  await expect(six.locator('.sg-scope-switch__results').getByRole('link')).toHaveCount(0);

  await peers.getByRole('link', { name: 'Many Organizations', exact: true }).click();
  const many = page.frameLocator('iframe[title="Many organizations top bar"]');
  await openPreviewScope(many);
  const search = many.getByRole('searchbox', { name: 'Find an organization' });
  await expect(search).toBeVisible();
  await expect(many.locator('.sg-scope-switch__results').getByRole('link')).toHaveCount(0);
  await expect(many.getByText('Showing the first 12.', { exact: false })).toHaveCount(0);
  await search.fill('Atlas');
  await expect(many.locator('.sg-scope-switch__results').getByRole('link')).toHaveText([
    'Atlas Cold Storage · Bristol overview', 'Atlas Cold Storage · Leeds overview',
  ]);
  await search.fill('Westgate');
  await expect(many.getByRole('link', { name: 'Westgate Packaging overview' })).toBeVisible();
  await search.fill('Woking Dispatch');
  await expect(many.getByText('No organizations match your search.')).toBeVisible();
  await expect(search).toBeVisible();

  await peers.getByRole('link', { name: 'Recent Organizations', exact: true }).click();
  const recent = page.frameLocator('iframe[title="Recent organizations top bar"]');
  await openPreviewScope(recent);
  await expect(recent.getByText('Recent organizations', { exact: true })).toBeVisible();
  await expect(recent.locator('.sg-scope-switch__results').getByRole('link')).toHaveText([
    'Beta Labs overview', 'Acme Corp overview', 'Atlas Cold Storage · Leeds overview',
  ]);
  const recentSearch = recent.getByRole('searchbox');
  await recentSearch.fill('Westgate');
  await expect(recent.getByRole('link', { name: 'Westgate Packaging overview' })).toBeVisible();
  await recentSearch.clear();
  await expect(recent.getByText('Recent organizations', { exact: true })).toBeVisible();

  await peers.getByRole('link', { name: 'Org Admin Only' }).click();
  const limited = page.frameLocator('iframe[title="Organization admin only top bar"]');
  await expect(limited.locator('span.sg-scope-pill')).toHaveText('Org · Acme Corp');
  await expect(limited.locator('.sg-scope-switch')).toHaveCount(0);
  await expect(limited.getByRole('link', { name: 'Exit to global' })).toHaveCount(0);

  await peers.getByRole('link', { name: 'Directory Unavailable' }).click();
  const outage = page.frameLocator('iframe[title="Organization directory unavailable top bar"]');
  await openPreviewScope(outage);
  await expect(outage.getByText('Couldn’t load organizations.')).toBeVisible();
  await expect(outage.getByRole('button', { name: 'Try again' })).toBeVisible();

  await page.setViewportSize({ width: 320, height: 780 });
  await setColorMode(page, 'Dark');
  await peers.getByRole('link', { name: 'Long Organization Name' }).click();
  const long = page.frameLocator('iframe[title="Long organization name top bar"]');
  const summary = long.locator('summary.sg-scope-pill');
  await expect(summary).toContainText('Rhein-Main Kühlkettenlogistik');
  await expect(long.locator('.sg-brand-mark__image--dark')).toHaveCSS('opacity', '1');
  await summary.evaluate((node) => { node.ownerDocument.documentElement.style.fontSize = '200%'; });
  await openPreviewScope(long, true);
  const menu = long.getByRole('navigation', { name: 'Admin scope' });
  await expect(menu.getByRole('searchbox')).toBeVisible();
  await expect.poll(() => menu.evaluate((node) => {
    const { left, right } = node.getBoundingClientRect();
    return left >= 0 && right <= node.ownerDocument.documentElement.clientWidth && node.scrollWidth <= node.clientWidth;
  })).toBe(true);
});

test('review mounted scope switcher: choose organizations and preserve the role boundary', async ({ page, browser }) => {
  await loginDemoAdmin(page);
  await page.goto('/admin');
  await waitForLiveViewReady(page);
  const trigger = page.locator('summary.sg-scope-pill');
  const picker = page.getByRole('navigation', { name: 'Admin scope' });
  await trigger.press('Enter');
  await picker.getByRole('link', { name: 'Acme Corp overview' }).click();
  await expect(page).toHaveURL('/admin/organizations/acme-corp');
  await waitForLiveViewReady(page);
  await expect(trigger).toHaveText('Org · Acme Corp');
  await trigger.click();
  await picker.getByRole('link', { name: 'Beta Labs overview' }).click();
  await expect(page).toHaveURL('/admin/organizations/beta-labs');
  await waitForLiveViewReady(page);
  await expect.poll(() => page.locator('[data-sg-scope-history-key]').evaluate((el) => {
    return JSON.parse(sessionStorage.getItem(el.getAttribute('data-sg-scope-history-key')!) ?? '[]');
  })).toEqual(['beta-labs', 'acme-corp']);
  await trigger.click();
  await picker.getByRole('link', { name: 'Global' }).click();
  await expect(page).toHaveURL('/admin');

  const restricted = await browser.newContext();
  try {
    const orgAdmin = await restricted.newPage();
    await loginDemoMorgan(orgAdmin);
    await orgAdmin.goto('/admin/organizations/acme-corp');
    await waitForLiveViewReady(orgAdmin);
    await expect(orgAdmin.locator('span.sg-scope-pill')).toHaveText('Org · Acme Corp');
    await expect(orgAdmin.getByRole('navigation', { name: 'Admin scope' })).toHaveCount(0);
    expect((await orgAdmin.goto('/admin/organizations/beta-labs'))?.status()).toBe(404);
  } finally {
    await restricted.close();
  }
});

test('review sidebar: show the current route and scope destinations with keyboard focus', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/areas/admin_sidebar/global');
  const sidebar = page.frameLocator('iframe[title="Admin sidebar · Global Users"]');
  const navigation = sidebar.getByRole('navigation', { name: 'Admin navigation' });
  await expect(navigation.getByRole('link')).toHaveText(['Overview', 'Users', 'Audit', 'Branding']);
  await expect(navigation.locator('.sg-nav-title')).toHaveCount(0);
  const overviewLink = navigation.getByRole('link', { name: 'Overview' });
  const users = navigation.getByRole('link', { name: 'Users', exact: true });
  await expect(users).toHaveAttribute('aria-current', 'page');
  await expect(users).toHaveCSS('background-color', 'rgb(234, 223, 210)');
  await overviewLink.press('Tab');
  await expect(users).toBeFocused();
  await expect(users).not.toHaveCSS('box-shadow', 'none');

  const peers = page.getByRole('navigation', { name: 'Stories in Admin Sidebar' });
  await peers.getByRole('link', { name: 'Acme Audit' }).click();
  await setColorMode(page, 'Dark');
  const acme = page.frameLocator('iframe[title="Admin sidebar · Acme Audit"]');
  await expect(acme.getByRole('link', { name: 'Audit' })).toHaveAttribute('aria-current', 'page');
  await expect(acme.getByRole('link', { name: 'Audit' })).toHaveCSS('background-color', 'rgb(51, 40, 31)');

  await peers.getByRole('link', { name: 'Acme-only Admin' }).click();
  const restricted = page.frameLocator('iframe[title="Admin sidebar · Acme-only Admin"]');
  await expect(restricted.getByRole('navigation', { name: 'Admin navigation' }).getByRole('link'))
    .toHaveText(['Overview', 'Users', 'Audit']);
});

test('review Users areas: isolate health, filters and results from the complete screen', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto('/storybook/areas/user_health/typical');
  const health = page.frameLocator('iframe[title="Tasklane user health preview"]');
  await expect(health.getByRole('heading', { name: 'User health' })).toBeVisible();
  await expect(health.getByRole('textbox')).toHaveCount(0);
  await expect(health.getByRole('table')).toHaveCount(0);

  await page.goto('/storybook/areas/users_filter_panel/initial');
  const filters = page.frameLocator('iframe[title="Tasklane users filter panel preview"]');
  await expect(filters.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(filters.getByRole('heading', { name: 'User health' })).toHaveCount(0);
  await expect(filters.getByRole('table')).toHaveCount(0);

  await page.goto('/storybook/areas/users_results/dense');
  const results = page.frameLocator('iframe[title="Tasklane users results preview"]');
  await expect(results.getByRole('table')).toBeVisible();
  await expect(results.getByTestId('admin-users-desktop-results').locator('tbody tr')).toHaveCount(9);
  await expect(results.getByRole('textbox')).toHaveCount(0);
  await expect(results.getByRole('heading', { name: 'User health' })).toHaveCount(0);

  await page.goto('/storybook/areas/support_controls');
  await expect(page).toHaveURL('/storybook/screens/users/dense_results');
  await expect(page.getByText(/long display name wraps at narrow widths/)).toBeVisible();
  const dense = page.frameLocator('iframe[title="Tasklane dense Users preview"]');
  await expect.poll(() => headerWidthDifference(dense.locator('.sg-admin-topbar'))).toBeLessThan(1);
  await expect(dense.getByRole('region', { name: 'User health summary' })).toBeVisible();
  await expect(dense.getByRole('textbox', { name: 'Search', exact: true })).toBeVisible();
  await expect(dense.getByTestId('admin-users-desktop-results').locator('tbody tr')).toHaveCount(9);
  await expect(dense.getByText(/longer display name|support controls and results/i)).toHaveCount(0);
});

test('review story browser: follow breadcrumbs and move between peer stories', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/areas/admin_top_bar/global');
  await waitForLiveViewReady(page);
  const crumb = page.getByRole('navigation', { name: 'Breadcrumb', exact: true });
  await expect(crumb.getByRole('listitem')).toHaveText(['Areas', 'Admin Top Bar', 'Global']);
  const peers = page.getByRole('navigation', { name: 'Stories in Admin Top Bar', exact: true });
  await expect(peers.getByRole('link')).toHaveText([
    'Global', 'Acme Corp', 'One Organization', 'No Organizations', 'Five Organizations',
    'Six Organizations', 'Many Organizations', 'Recent Organizations', 'Long Organization Name',
    'Org Admin Only', 'Directory Unavailable',
  ]);
  await expect(peers).toHaveCSS('border-top-width', '1px');
  await expect(peers.getByRole('link', { name: 'Acme Corp' })).toHaveCSS('border-top-width', '0px');
  await expect(peers.getByRole('link', { name: 'Global' })).toHaveAttribute('aria-current', 'page');

  await page.locator('#psb-sidebar [phx-value-path="/storybook/areas/admin_top_bar"]').click();
  await expect(page.locator('#psb-sidebar').getByRole('link', { name: 'Acme Corp' })).toHaveCount(0);
  await peers.getByRole('link', { name: 'Acme Corp' }).press('Enter');
  await expect(page).toHaveURL('/storybook/areas/admin_top_bar/acme');
  await expect(crumb.getByRole('listitem')).toHaveText(['Areas', 'Admin Top Bar', 'Acme Corp']);
  await expect(peers.getByRole('link', { name: 'Acme Corp' })).toHaveAttribute('aria-current', 'page');
  await page.goBack();
  await expect(peers.getByRole('link', { name: 'Global' })).toHaveAttribute('aria-current', 'page');

  await page.setViewportSize({ width: 320, height: 780 });
  await page.goto('/storybook/primitives/checkbox');
  const variations = page.getByRole('navigation', { name: 'Variations of Checkbox' });
  await expect(variations.getByRole('link')).toHaveText(['Unchecked', 'Checked']);
  await expect(variations.getByRole('link', { name: 'Unchecked', exact: true })).toHaveAttribute('aria-current', 'location');
  await variations.getByRole('link', { name: 'Checked', exact: true }).click();
  await expect(page).toHaveURL('/storybook/primitives/checkbox#checked');
  await expect(page.locator('#checked')).toBeInViewport();
  await expect(variations.getByRole('link', { name: 'Checked', exact: true })).toHaveAttribute('aria-current', 'location');
});

test('review folder indexes: browse folders from the page and follow ancestor breadcrumbs', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/storybook/primitives/');
  const list = page.getByRole('navigation', { name: 'Browse Primitives' });
  await expect(list.getByRole('link')).toHaveText([
    'Applied Filter', 'Button', 'Checkbox', 'Date Picker', 'Select', 'Status Mark', 'Text Field',
  ]);
  await waitForLiveViewReady(page);
  await list.getByRole('link', { name: 'Text Field', exact: true }).click();
  const breadcrumb = page.getByRole('navigation', { name: 'Breadcrumb', exact: true });
  await expect(breadcrumb.getByRole('listitem')).toHaveText(['Primitives', 'Text Field']);
  await breadcrumb.getByRole('link', { name: 'Primitives' }).click();
  await expect(list).toBeVisible();
  await list.getByRole('link', { name: 'Date Picker' }).click();
  await expect(page).toHaveURL('/storybook/primitives/date_picker');

  await page.goto('/storybook/areas/admin_top_bar/acme');
  await breadcrumb.getByRole('link', { name: 'Areas', exact: true }).click();
  const areas = page.getByRole('navigation', { name: 'Browse Areas', exact: true });
  await areas.getByRole('link', { name: /Admin Top Bar/ }).click();
  const topBar = page.getByRole('navigation', { name: 'Browse Admin Top Bar', exact: true });
  await topBar.getByRole('link', { name: 'Acme Corp', exact: true }).click();
  await expect(page).toHaveURL('/storybook/areas/admin_top_bar/acme');
  await expect(breadcrumb.getByRole('link', { name: 'Admin Top Bar' })).toHaveAttribute('href', '/storybook/areas/admin_top_bar');

  await page.goto('/storybook/user_flows/suspected_compromise');
  await expect(page).toHaveURL(`${supportFolderPath}/suspected_compromise`);
  await expect(breadcrumb.getByRole('listitem')).toHaveText([
    'User Flows', 'Support Investigation', 'Suspected Compromise',
  ]);
  await breadcrumb.getByRole('link', { name: 'Support Investigation', exact: true }).click();
  const support = page.getByRole('navigation', { name: 'Browse Support Investigation', exact: true });
  await expect(support.getByRole('link')).toHaveText([
    'Sign-in Investigation', 'Suspected Compromise', 'Blocked Sign-in', 'Organization Access',
    'Reproduce a User Issue', 'No Matching Account', 'Scheduled Deletion',
  ]);
  await breadcrumb.getByRole('link', { name: 'User Flows', exact: true }).click();
  const flows = page.getByRole('navigation', { name: 'Browse User Flows', exact: true });
  await flows.getByRole('link', { name: /Support Investigation/ }).click();
  await support.getByRole('link', { name: 'Sign-in Investigation', exact: true }).click();
  await expect(page).toHaveURL(investigationPath);
});

test('review primitive states: exercise search, date, select, button, and local chip removal', async ({ page }) => {
  await page.goto('/storybook/primitives/text_field#date');
  await expect(page).toHaveURL('/storybook/primitives/date_picker#date');
  const field = (id: string) => page.frameLocator(`#${id}-component iframe`);
  await expect(field('empty').locator('input[type="date"]')).toHaveValue('');
  await expect(field('date').locator('input[type="date"]')).toHaveValue('2026-11-20');
  await expect(field('leap-day').locator('input[type="date"]')).toHaveValue('2024-02-29');
  await expect(field('invalid-date').locator('input[type="date"]')).toHaveValue('');

  await page.goto('/storybook/primitives/text_field');
  await expect(field('empty').getByRole('textbox', { name: 'Search' })).toHaveValue('');
  await expect(field('search').getByRole('textbox', { name: 'Search' })).toHaveValue('alice@demo.tasklane.test');
  await expect(field('long-query').getByRole('textbox', { name: 'Search' })).toHaveValue(/northwind-logistics\.example\.com$/);
  await expect(field('pasted-whitespace').getByRole('textbox', { name: 'Search' })).toHaveValue('  alice@demo.tasklane.test  ');

  await page.goto('/storybook/primitives/select');
  await expect(field('provider').getByRole('combobox')).toHaveValue('github');
  await expect(field('empty').getByRole('combobox')).toBeDisabled();
  await expect(field('empty').getByRole('option')).toHaveText('No organizations available');
  await expect(field('disabled').getByRole('combobox')).toBeDisabled();
  const many = field('many-options').getByRole('combobox');
  await many.selectOption('atlas-leeds');
  await expect(many).toHaveValue('atlas-leeds');

  await page.goto('/storybook/primitives/button');
  const standard = field('search').getByRole('button', { name: 'Search' });
  await expect(field('disabled').getByRole('button')).toBeDisabled();
  await expect(field('pressed').getByRole('button')).toHaveCSS('transform', 'matrix(0.96, 0, 0, 0.96, 0, 0)');
  await standard.hover();
  await expect(field('hover').getByRole('button')).toHaveCSS('background-color', await standard.evaluate(node => getComputedStyle(node).backgroundColor));
  await expect(field('focus').getByRole('button')).toHaveCSS('box-shadow', /rgb.*rgb/);

  await page.goto('/storybook/primitives/applied_filter');
  const chip = field('selected');
  await expect(chip.locator('.sg-primitive-preview[style*="min-height"]')).toBeAttached();
  await chip.getByRole('link', { name: 'Remove filter Needs review' }).press('Enter');
  await expect(chip.getByRole('link')).toHaveCount(0);
  await expect(chip.locator('.sg-primitive-preview')).toBeAttached();
  await expect(page).toHaveURL('/storybook/primitives/applied_filter');
});

test('review primitive canvas: paint the full preview in Light, Dark, and System', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/primitives/button');
  const preview = page.locator('#search-component');
  const button = page.frameLocator('#search-component iframe');
  await expect(button.getByRole('button', { name: 'Search' })).toBeVisible();
  await expect(preview).toHaveCSS('background-color', 'rgb(247, 243, 238)');
  await expect(button.locator('html')).toHaveCSS('background-color', 'rgb(247, 243, 238)');
  await expect(button.locator('.sg-primitive-preview')).toHaveCSS('background-color', 'rgb(247, 243, 238)');
  await expect(button.locator('.sg-primitive-preview')).toHaveCSS('background-image', 'none');

  await setColorMode(page, 'Dark');
  await expect(preview).toHaveCSS('background-color', 'rgb(23, 18, 15)');
  await expect(button.locator('html')).toHaveCSS('background-color', 'rgb(23, 18, 15)');
  await setColorMode(page, 'System');
  await page.emulateMedia({ colorScheme: 'dark' });
  await expect(preview).toHaveCSS('background-color', 'rgb(23, 18, 15)');
  await page.emulateMedia({ colorScheme: 'light' });
  await expect(preview).toHaveCSS('background-color', 'rgb(247, 243, 238)');
});

test('review health scenarios: exercise empty, single-user and large counts', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto('/storybook/areas/user_health/typical');
  await expect(page).toHaveURL('/storybook/areas/user_health/typical');
  const peers = page.getByRole('navigation', { name: 'Stories in User Health' });
  await expect(peers.getByRole('link')).toHaveText([
    'Tasklane Directory', 'Empty Directory', 'One Locked User', 'Large Directory',
  ]);
  await peers.getByRole('link', { name: 'Empty Directory' }).click();
  const empty = page.frameLocator('iframe[title="Tasklane user health · Empty Directory"]');
  await expect(empty.getByText('No users to monitor yet')).toBeVisible();
  await expect(empty.getByRole('list', { name: 'User health summary' })).toHaveCount(0);
  await expect(empty.locator('.sg-metric__number')).toHaveCount(0);

  await peers.getByRole('link', { name: 'One Locked User' }).click();
  const single = page.frameLocator('iframe[title="Tasklane user health · One Locked User"]');
  await expect(single.locator('#users-metric-locked')).toContainText('100% of total users');

  await page.setViewportSize({ width: 320, height: 780 });
  await setColorMode(page, 'Dark');
  await peers.getByRole('link', { name: 'Large Directory' }).click();
  const large = page.frameLocator('iframe[title="Tasklane user health · Large Directory"]');
  await expect(large.locator('.sg-metric__number')).toHaveText(['1,284,693', '189', '2,614']);
  await expect(large.locator('#users-metric-locked')).toContainText('<0.1% of total users');
  await expect(large.locator('#users-metric-deletion')).toContainText('0.2% of total users');
});

test('review invalid Users link: keep health visible and reset the malformed search', async ({ page }) => {
  await page.goto('/storybook/areas/user_health/rejected_request');
  await expect(page).toHaveURL('/storybook/screens/users/invalid_link');
  const preview = page.frameLocator('iframe[title="Tasklane invalid Users link preview"]');
  await expect(preview.getByRole('alert')).toContainText('We couldn’t open this search.');
  await expect(preview.locator('#users-metric-total .sg-metric__number')).not.toHaveText('0');
  await expect(preview.getByText('No users yet', { exact: true })).toHaveCount(0);
  await expect(preview.getByRole('link', { name: 'Start a new search' })).toHaveAttribute('href', '/admin/users');

  await loginDemoAdmin(page);
  await page.goto('/admin/users');
  await waitForLiveViewReady(page);
  const metric = page.locator('#users-metric-total .sg-metric__number');
  const actual = await metric.innerText();
  await page.goto('/admin/users?page_size=101');
  await waitForLiveViewReady(page);
  await expect(metric).toHaveText(actual);
  await expect(page.getByRole('alert').filter({ hasText: 'We couldn’t open this search.' })).toBeVisible();
  await expect(page.getByText('No users yet', { exact: true })).toHaveCount(0);
  await page.getByRole('link', { name: 'Start a new search' }).click();
  await expect(page).toHaveURL('/admin/users');
  await expect(page.getByRole('link', { name: 'Open user' }).first()).toBeVisible();

  await page.goto('/admin/organizations/ghost-org/users');
  await expect(page.getByText('No users yet', { exact: true })).toBeVisible();
  await expect(page.getByText('Users appear here after they join this organization.')).toBeVisible();
  await expect(metric).toHaveCount(0);
});

test('review filter and result scenarios: distinguish empty, filtered, and pagination states', async ({ page }) => {
  await page.goto('/storybook/areas/users_results/single_match');
  const match = page.frameLocator('iframe[title="Tasklane users results · One Match"]');
  await expect(match.getByText('alice@demo.tasklane.test', { exact: true }).first()).toBeAttached();

  const results = page.getByRole('navigation', { name: 'Stories in Users Results' });
  await results.getByRole('link', { name: 'Empty Directory' }).click();
  const empty = page.frameLocator('iframe[title="Tasklane users results · Empty Directory"]');
  await expect(empty.getByText('No users yet', { exact: true })).toBeVisible();
  await results.getByRole('link', { name: 'No Matches' }).click();
  const noMatch = page.frameLocator('iframe[title="Tasklane users results · No Matches"]');
  await expect(noMatch.getByText('No users match this view', { exact: true })).toBeVisible();

  await results.getByRole('link', { name: 'Last Page · One Row' }).click();
  const lastPage = page.frameLocator('iframe[title="Tasklane users results · Last Page · One Row"]');
  await expect(lastPage.getByText(/Page 2 of 2/)).toBeVisible();
  await expect(lastPage.getByRole('link', { name: 'Next page' })).toHaveAttribute('aria-disabled', 'true');
  await results.getByRole('link', { name: 'Request Rejected' }).click();
  const rejectedResults = page.frameLocator('iframe[title="Tasklane users results · Request Rejected"]');
  await expect(rejectedResults.getByRole('alert')).toContainText('We couldn’t open this search.');

  await page.goto('/storybook/areas/users_filter_panel/initial');
  const initialFilters = page.frameLocator('iframe[title="Tasklane users filter panel preview"]');
  await initialFilters.locator('[data-phx-parent-id].phx-connected').waitFor({ state: 'attached' });
  const disclosure = initialFilters.getByRole('button', { name: 'More filters' });
  const caret = disclosure.locator('.sg-filter-disclosure__chevron');
  await expect(disclosure).toHaveAttribute('aria-expanded', 'false');
  await expect(caret).toHaveCSS('transform', 'none');
  await disclosure.press('Enter');
  await expect(disclosure).toHaveAttribute('aria-expanded', 'true');
  await expect(initialFilters.getByRole('checkbox', { name: 'Confirmed', exact: true })).toBeVisible();
  await expect(initialFilters.getByRole('textbox', { name: 'Organization' })).toBeVisible();
  await expect(caret).toHaveCSS('transform', 'matrix(-1, 0, 0, -1, 0, 0)');
  await disclosure.press('Space');
  await expect(disclosure).toHaveAttribute('aria-expanded', 'false');

  await page.goto('/storybook/areas/users_filter_panel/applied');
  const filters = page.frameLocator('iframe[title="Tasklane users filter panel · Several Filters Applied"]');
  await expect(filters.getByRole('checkbox', { name: 'Confirmed', exact: true })).toBeChecked();
  await expect(filters.getByRole('textbox', { name: 'Organization', exact: true })).toHaveValue('Acme Corp');
  await page.getByRole('navigation', { name: 'Stories in Users Filter Panel' })
    .getByRole('link', { name: 'Long Email Search' }).click();
  const long = page.frameLocator('iframe[title="Tasklane users filter panel · Long Email Search"]');
  await expect(long.getByRole('textbox', { name: 'Search', exact: true })).toHaveValue(/aleksandra/);
  await expect(long.getByRole('link', { name: /Remove filter Search:/ })).toHaveCount(0);
  await expect(long.getByRole('link', { name: 'Clear filters', exact: true })).toBeVisible();
  await page.goto('/storybook/areas/audit_filter_panel/applied');
  const audit = page.frameLocator('iframe[title="Tasklane audit filter panel · Actor, Outcome and Dates"]');
  await audit.getByText('More filters', { exact: true }).click();
  await expect(audit.getByRole('combobox', { name: 'Outcome' })).toHaveValue('success');
  await expect(audit.getByRole('textbox', { name: 'Actor' })).toHaveValue(/^[a-f0-9-]{36}$/);
  await page.getByRole('navigation', { name: 'Stories in Audit Filter Panel' })
    .getByRole('link', { name: 'Actor Email Rejected' }).click();
  const rejected = page.frameLocator('iframe[title="Tasklane audit filter panel · Actor Email Rejected"]');
  await rejected.getByText('More filters', { exact: true }).click();
  await expect(rejected.getByRole('textbox', { name: 'Actor' })).toHaveValue('');
  await expect(page.getByText(/email is rejected/)).toBeVisible();
});

test('review tasklane journey levels: production controls, detail, audit and return', async ({ page }) => {
  test.setTimeout(90_000);
  const aliceQuery = '/admin/users?q=alice%40demo.tasklane.test';
  const longName = 'Alexandria Penelope Octavia van der Montgomery Tasklane Operations Support';

  await page.setViewportSize({ width: 1440, height: 900 });
  await loginDemoAdmin(page);
  await page.goto('/storybook/primitives/status_mark');
  await waitForLiveViewReady(page);
  await expect(page.frameLocator(statusMarkIframe).locator('.sg-status-mark[data-status="active"]')).toBeVisible();

  await page.goto('/storybook/screens/users/dense_results');
  await waitForLiveViewReady(page);
  const results = page.frameLocator('iframe[title="Tasklane dense Users preview"]');
  await results.locator('[data-phx-parent-id][data-phx-session].phx-connected').waitFor({ state: 'attached' });
  const dense = results.getByRole('main');
  await expect(dense.locator('.sg-page-header--users h1')).toHaveText('Users');
  await expect(dense.getByRole('heading', { name: 'Users', exact: true })).toBeVisible();
  await expect(dense.getByText(/longer display name|fixture|allowlisted demo accounts/i)).toHaveCount(0);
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

  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto('/storybook/areas/user_detail/user_detail');
  await waitForLiveViewReady(page);
  const detailSelector = 'iframe[title="Tasklane identity and activity preview"]';
  const detail = page.frameLocator(detailSelector);
  const detailExcerpt = detail.getByTestId('tasklane-production-detail-excerpt');
  await expect(detailExcerpt.getByTestId('tasklane-subject-name')).toHaveText('Alice');
  await expect(detailExcerpt.getByTestId('tasklane-subject-email')).toHaveText('alice@demo.tasklane.test');
  await expect(detailExcerpt.locator('.sg-status-mark[data-status="active"]')).toBeVisible();
  await expect(detailExcerpt.getByText('Acme Corp', { exact: true })).toBeVisible();
  await expect(detailExcerpt.getByText('member', { exact: true })).toBeVisible();
  const aliceId = (await detailExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(aliceId).toMatch(/^[0-9a-f-]{36}$/);
  const axe = await new AxeBuilder({ page }).include([detailSelector, '#tasklane-production-detail-excerpt']).analyze();
  expect(axe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);

  const mountedDetail = detail.getByRole('link', { name: "Open Alice's mounted detail in Tasklane", exact: true });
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

  await page.goto('/storybook/patterns/audit_activity');
  await waitForLiveViewReady(page);
  const activity = page.frameLocator('iframe[title="Tasklane audit activity preview"]');
  await expect(activity.getByTestId('tasklane-story-audit-order').locator('li')).toHaveText(TASKLANE_AUDIT_ORDER);
  await expect(activity.getByTestId('tasklane-audit-time-basis')).toContainText('newest first');
  await expect(
    activity.getByTestId('tasklane-production-audit-excerpt').getByText('Admin (operator) acting as Alice').first(),
  ).toBeVisible();
  await activity.getByRole('link', { name: 'Open the User Audit screen preview' }).click();

  const audit = page.frameLocator('iframe[title="Tasklane user audit preview"]');
  await expect(audit.getByRole('heading', { name: 'Audit for Alice', exact: true })).toBeVisible();
  await expect(audit.getByTestId('admin-audit-user-desktop-results').locator('tbody tr')).toHaveCount(6);

  await page.goto('/storybook/areas/user_detail/user_detail');
  await waitForLiveViewReady(page);
  const detailStory = page.frameLocator('iframe[title="Tasklane identity and activity preview"]');
  const mountedAudit = detailStory.getByRole('link', { name: "Open Alice's mounted audit in Tasklane", exact: true });
  await expect(mountedAudit).toHaveAttribute(
    'href',
    new RegExp(`/admin/users/${aliceId}/audit\\?return_to=%2Fadmin%2Fusers%3Fq%3Dalice%2540demo\\.tasklane\\.test$`),
  );
  await mountedAudit.click();
  await expect(page).toHaveURL(
    new RegExp(`/admin/users/${aliceId}/audit\\?return_to=%2Fadmin%2Fusers%3Fq%3Dalice%2540demo\\.tasklane\\.test$`),
  );
  await waitForLiveViewReady(page);
  await expect(page.getByRole('heading', { name: 'Audit for Alice', exact: true })).toBeVisible();
  const mountedAuditRows = page.getByTestId('admin-audit-user-desktop-results').locator('tbody tr');
  expect(await mountedAuditRows.count()).toBeGreaterThan(0);

  const auditBreadcrumb = page.getByRole('navigation', { name: 'Breadcrumb' });
  const returnFromAudit = auditBreadcrumb.getByRole('link', { name: 'Users', exact: true });
  await expect(returnFromAudit).toHaveAttribute('href', aliceQuery);
  await returnFromAudit.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=alice%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);
  await expect(page.getByTestId('admin-users-desktop-results').getByText('alice@demo.tasklane.test')).toBeVisible();
});

test('review tasklane named cases: Dave, Frank, Zoe and no matches stay distinct', async ({ page }) => {
  test.setTimeout(90_000);
  await page.setViewportSize({ width: 1280, height: 900 });
  await loginDemoAdmin(page);

  const daveSelector = 'iframe[title="Tasklane locked account preview"]';
  const dave = page.frameLocator(daveSelector);
  await page.goto('/storybook/areas/user_detail/dave_locked');
  await waitForLiveViewReady(page);
  await expect(dave.getByRole('heading', { name: 'Dave: locked and unconfirmed', exact: true })).toBeVisible();
  const daveExcerpt = dave.getByTestId('tasklane-production-detail-excerpt');
  await expect(daveExcerpt.locator('.sg-status-mark[data-status="locked"]')).toBeVisible();
  await expect(daveExcerpt).toContainText('Unconfirmed');
  await expect(daveExcerpt).toContainText('Locked');
  const daveAxe = await new AxeBuilder({ page }).include([daveSelector, '#tasklane-production-detail-excerpt']).analyze();
  expect(daveAxe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);
  const daveId = (await daveExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(daveId).toMatch(/^[0-9a-f-]{36}$/);
  await dave.getByRole('link', { name: "Open Dave's mounted detail in Tasklane", exact: true }).click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${daveId}$`));
  await waitForLiveViewReady(page);
  const mountedDave = page.getByRole('main');
  await expect(mountedDave.getByRole('heading', { name: 'Dave', exact: true })).toBeVisible();
  await expect(mountedDave.getByRole('definition').filter({ hasText: 'dave@demo.tasklane.test' })).toBeVisible();
  await expect(mountedDave.getByRole('button', { name: `Copy user ID ${daveId}`, exact: true })).toBeVisible();
  await expect(mountedDave.locator('.sg-status-mark[data-status="unconfirmed"]')).toBeVisible();
  await expect(mountedDave.locator('.sg-status-mark[data-status="locked"]')).toHaveCount(0);

  const frankSelector = 'iframe[title="Tasklane scheduled deletion preview"]';
  const frank = page.frameLocator(frankSelector);
  await page.goto('/storybook/areas/user_detail/frank_scheduled');
  await waitForLiveViewReady(page);
  await expect(frank.getByRole('heading', { name: 'Frank: deletion scheduled', exact: true })).toBeVisible();
  const frankExcerpt = frank.getByTestId('tasklane-production-detail-excerpt');
  await expect(frankExcerpt.locator('.sg-status-mark[data-status="deleting"]')).toBeVisible();
  await expect(frankExcerpt).toContainText('Deletion scheduled');
  const frankId = (await frankExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(frankId).toMatch(/^[0-9a-f-]{36}$/);
  await frank.getByRole('link', { name: "Open Frank's mounted detail in Tasklane", exact: true }).click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${frankId}$`));
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-admin-shell .sg-status-mark[data-status="deleting"]')).toBeVisible();
  await expect(page.locator('.sg-admin-shell')).toContainText('Deletion scheduled');

  const zoeSelector = 'iframe[title="Tasklane empty user detail preview"]';
  const zoe = page.frameLocator(zoeSelector);
  await page.goto('/storybook/areas/user_detail/zoe_empty');
  await waitForLiveViewReady(page);
  await expect(zoe.getByRole('heading', { name: 'Zoe: empty detail', exact: true })).toBeVisible();
  const zoeExcerpt = zoe.getByTestId('tasklane-production-detail-excerpt');
  for (const heading of ['No active sessions', 'No linked identities', 'No organizations', 'No recent audit activity']) {
    await expect(zoeExcerpt.getByText(heading, { exact: true })).toBeVisible();
  }
  const zoeAxe = await new AxeBuilder({ page }).include([zoeSelector, '#tasklane-production-detail-excerpt']).analyze();
  expect(zoeAxe.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);
  const zoeId = (await zoeExcerpt.locator('code.sg-code').first().textContent())?.trim();
  expect(zoeId).toMatch(/^[0-9a-f-]{36}$/);
  const mountedZoe = zoe.getByRole('link', { name: "Open Zoe's mounted detail in Tasklane", exact: true });
  await mountedZoe.click();
  await expect(page).toHaveURL(new RegExp(`/admin/users/${zoeId}$`));
  await waitForLiveViewReady(page);
  for (const heading of ['No active sessions', 'No linked identities', 'No organizations', 'No recent audit activity']) {
    await expect(page.getByText(heading, { exact: true })).toBeVisible();
  }

  await page.goto('/storybook/screens/users/no_matches');
  const noMatchFrame = page.frameLocator('iframe[title="Tasklane no-match Users preview"]');
  await expect(noMatchFrame.getByTestId('tasklane-no-match-preview')).toBeVisible();
  await expect(noMatchFrame.getByText('No users match this view', { exact: true })).toBeVisible();
  await expect(noMatchFrame.getByText('Adjust or clear the filters above.', { exact: true })).toBeVisible();
  const noMatchLink = noMatchFrame.getByRole('link', { name: 'Open no-match search in Tasklane', exact: true });
  await expect(noMatchLink).toHaveAttribute('href', '/admin/users?q=no-such-user%40demo.tasklane.test');
  await noMatchLink.click();
  await expect(page).toHaveURL(/\/admin\/users\?q=no-such-user%40demo\.tasklane\.test$/);
  await waitForLiveViewReady(page);
  await expect(page.getByRole('main').getByText('No users match this view')).toBeVisible();
});

test('review access: guests can browse fixtures and assets while mounted admin stays protected', async ({ page }) => {
  const reviewPaths = ['/storybook', investigationPath, '/storybook/iframe/screens/users/filtered_results'];

  for (const path of reviewPaths) {
    const response = await page.goto(path);
    expect(response?.status(), `guest can open ${path}`).toBe(200);
    if (path === '/storybook') {
      await expect(page).toHaveURL(/\/storybook\/.+$/);
    } else {
      expect(new URL(page.url()).pathname).toBe(path);
    }
    await waitForLiveViewReady(page);
  }

  await expect(page.getByRole('search', { name: 'User search', exact: true })).toBeVisible();
  await expect(page.getByText('alice@demo.tasklane.test', { exact: true }).first()).toBeVisible();

  for (const path of enabledStorybookAssetPaths()) {
    const response = await page.request.get(path, { maxRedirects: 0 });
    expect(response.status(), `guest can load ${path}`).toBe(200);
    expect((await response.body()).byteLength).toBeGreaterThan(0);
  }

  const legacyRoute = await page.request.get('/admin/storybook', { maxRedirects: 0 });
  expect(legacyRoute.status()).toBe(404);

  await page.goto('/storybook/areas/user_detail/user_detail');
  await waitForLiveViewReady(page);
  const detail = page.frameLocator('iframe[title="Tasklane identity and activity preview"]');
  const mountedLinkIds = ['tasklane-detail-return', 'tasklane-detail-open-mounted', 'tasklane-detail-open-audit'];

  for (const id of mountedLinkIds) {
    const href = await detail.locator(`#${id}`).getAttribute('href');
    expect(href).toMatch(/^\/admin\//);
    const response = await page.request.get(href!, { maxRedirects: 0 });
    expect(response.status(), `mounted link ${id} requires login`).toBe(302);
    expect(new URL(response.headers().location, page.url()).pathname).toBe('/users/log_in');
  }

  await detail.locator('#tasklane-detail-return').click();
  await expect(page).toHaveURL(/\/users\/log_in$/);
});

test('review disabled: no review routes or assets, product LiveView still connects', async ({ page }) => {
  const assetPaths = enabledStorybookAssetPaths();
  const socketPaths: string[] = [];
  page.on('websocket', (socket) => socketPaths.push(new URL(socket.url()).pathname));
  const reviewPaths = [
    '/storybook',
    '/storybook/screens/users/filtered_results',
    '/storybook/iframe/screens/users/filtered_results',
    ...assetPaths,
  ];

  for (const path of reviewPaths) {
    const response = await page.request.get(path, { maxRedirects: 0 });
    expect(response.status(), `disabled launch does not serve ${path}`).toBe(404);
  }

  await loginDemoAdmin(page);
  await page.goto('/admin/users');
  await waitForLiveViewReady(page);
  await expect(page.locator('.sg-page-header--users h1')).toHaveText('Users');
  await expect(page.locator('.sg-page-header--users h1')).toHaveClass(/sg-visually-hidden/);
  await expect(page.getByTitle('Tasklane Users preview', { exact: true })).toHaveCount(0);
  await expect(page.getByText('PHOENIX STORYBOOK', { exact: true })).toHaveCount(0);
  expect(socketPaths).toContain('/live/websocket');

  const liveViewNames = await page.locator('[data-phx-view]').evaluateAll((nodes) =>
    nodes.map((node) => node.getAttribute('data-phx-view') ?? ''),
  );
  expect(liveViewNames.every((name) => !/storybook/i.test(name))).toBe(true);
});
