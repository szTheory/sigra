import AxeBuilder from '@axe-core/playwright';
import { test, expect, type Locator, type Page, type TestInfo } from '@playwright/test';
import { randomUUID } from 'node:crypto';
import { writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { contrastRatio } from '../helpers/brandContrast';
import { assertBrandFontsLoaded } from '../helpers/brandFonts';
import { hexToRgbString } from '../helpers/brandSource';

type AxeDiagnosticCheck = {
  group: 'any' | 'all' | 'none';
  id: string;
  message: string | null;
  data?: unknown;
  detail?: string;
};

type AxeIncompleteDiagnostic = {
  rule: string;
  target: AxeSelector;
  reason: {
    category: 'axe_could_not_determine';
    checks: AxeDiagnosticCheck[];
  };
};

type AxeSelector = string | string[];

type AxeIncompleteInput = {
  id: string;
  nodes: Array<{
    target: AxeSelector[];
    any?: Array<{ id: string; message?: string; data?: unknown }>;
    all?: Array<{ id: string; message?: string; data?: unknown }>;
    none?: Array<{ id: string; message?: string; data?: unknown }>;
  }>;
};

function mapAxeIncompleteNodes(rules: AxeIncompleteInput[]): AxeIncompleteDiagnostic[] {
  return rules.flatMap((rule) => rule.nodes.flatMap((node) => {
    const checks: AxeDiagnosticCheck[] = (['any', 'all', 'none'] as const).flatMap((group) =>
      (node[group] ?? []).map((check) => {
        let data: unknown;
        if (check.data !== undefined) {
          try {
            data = JSON.parse(JSON.stringify(check.data));
          } catch {
            data = undefined;
          }
        }
        const message = check.message ?? null;
        return {
          group,
          id: check.id,
          message,
          ...(data === undefined ? {} : { data }),
          ...(message === null && data === undefined
            ? { detail: 'axe supplied no check detail' }
            : {}),
        };
      }),
    );

    return node.target.map((target) => ({
      rule: rule.id,
      target,
      reason: { category: 'axe_could_not_determine', checks },
    }));
  }));
}

test('Phase 264 axe incomplete mapper contract', () => {
  const records = mapAxeIncompleteNodes([{
    id: 'color-contrast',
    nodes: [{
      target: ['#branding-link', '.active-branding'],
      any: [
        { id: 'foreground', message: 'Text contrast could not be determined', data: { fgColor: '#777777' } },
        { id: 'background', data: { bgColor: '#ffffff' } },
      ],
      all: [{ id: 'visible-text', message: 'Text was not visible' }],
      none: [{ id: 'non-text-contrast' }],
    }],
  }]);

  expect(records).toEqual([
    {
      rule: 'color-contrast',
      target: '#branding-link',
      reason: {
        category: 'axe_could_not_determine',
        checks: [
          { group: 'any', id: 'foreground', message: 'Text contrast could not be determined', data: { fgColor: '#777777' } },
          { group: 'any', id: 'background', message: null, data: { bgColor: '#ffffff' } },
          { group: 'all', id: 'visible-text', message: 'Text was not visible' },
          { group: 'none', id: 'non-text-contrast', message: null, detail: 'axe supplied no check detail' },
        ],
      },
    },
    {
      rule: 'color-contrast',
      target: '.active-branding',
      reason: {
        category: 'axe_could_not_determine',
        checks: [
          { group: 'any', id: 'foreground', message: 'Text contrast could not be determined', data: { fgColor: '#777777' } },
          { group: 'any', id: 'background', message: null, data: { bgColor: '#ffffff' } },
          { group: 'all', id: 'visible-text', message: 'Text was not visible' },
          { group: 'none', id: 'non-text-contrast', message: null, detail: 'axe supplied no check detail' },
        ],
      },
    },
  ]);

  const nestedTargetRecords = mapAxeIncompleteNodes([{
    id: 'aria-prohibited-attr',
    nodes: [{ target: [['iframe#admin-preview', 'body', '.nested-branding']] }],
  }]);

  expect(nestedTargetRecords).toEqual([{
    rule: 'aria-prohibited-attr',
    target: ['iframe#admin-preview', 'body', '.nested-branding'],
    reason: { category: 'axe_could_not_determine', checks: [] },
  }]);
});

// Phase 185 (AUDIT-INFRA): admin-design board-snapshot spec.
//
// Captures every Sigra.Admin.Components board from the design gallery
// (/admin/_design) as an element-scoped PNG baseline (board-level, not
// full-page).
//
// Phase 230 (FAST-02 / D-01): the ~84 per-board axe scans were full-document
// duplicates of each other (the axe builder below carries no `.include()`),
// so they collapsed to one full-page WCAG 2.1/2.2 AA scan per design
// project — see the `axe: full-page WCAG 2.1/2.2 AA on the design gallery`
// test declared after the board loop. The PNG capture stays element-scoped
// (board locator); only the axe scan is full-document. What is lost:
// per-board axe failure attribution in the test name — a violation still
// names the offending DOM selector, so the board is identifiable from axe's
// own output.
//
// Runs in three partitioned projects (admin-design-chromium, -mobile, -dark)
// so regressions surface per project without replaying the full behavior suite.
// Only the 28 `@snapshot`-tagged board tests are event-gated off the PR path;
// the axe test and every other test in this file stay untagged and run on
// every lane.

async function waitForLiveViewReady(page: Page) {
  await page.waitForSelector('[data-phx-session].phx-connected', {
    state: 'attached',
  });
  // D-08: wait for the brand web fonts so element heights are font-stable before
  // capture. fonts.ready alone resolves instantly if a face is never requested
  // (Pitfall 7), and fonts.check() is vacuously true for a face that was never
  // declared. So this guard forces the load of the two self-hosted book faces
  // (Instrument Sans and Red Hat Mono) and fails loudly, naming the face, unless
  // each has a FontFace entry with status "loaded" (T-197-06).
  await assertBrandFontsLoaded(page);
}

async function createOrganization(page: Page, longLabel: boolean) {
  const id = randomUUID().slice(0, 8);
  const slug = `phase-264-${id}`;
  const prefix = `Phase 264 ${id} `;
  const name = longLabel
    ? prefix + '🚀'.repeat(255 - Array.from(prefix).length)
    : prefix.trimEnd();
  if (longLabel) expect(Array.from(name).length).toBe(255);

  await page.goto('/organizations');
  await waitForLiveViewReady(page);
  const nameInput = page.locator('input[name="organization[name]"]');
  if ((await nameInput.count()) === 0) {
    const newOrganization = page.getByRole('link', { name: 'New organization' });
    if ((await newOrganization.count()) === 1) {
      await newOrganization.click();
      await waitForLiveViewReady(page);
    } else {
      const createDisclosure = page.getByText('Or create your own organization →', { exact: true });
      await createDisclosure.click();
    }
  }
  await expect(nameInput).toHaveCount(1);
  await nameInput.fill(name);
  await expect(page.locator('#slug-preview')).toHaveText(slug);
  await page.getByRole('button', { name: 'Create organization' }).click();
  await expect(page).toHaveURL(new RegExp(`/organizations/${slug}/members$`));
  await waitForLiveViewReady(page);
  await page.goto(`/admin/organizations/${slug}`);
  await waitForLiveViewReady(page);
  return { id, slug, name };
}

async function createLongOrganization(page: Page) {
  return createOrganization(page, true);
}

async function measureAdminGeometry(page: Page) {
  return page.evaluate(() => {
    const read = (node: Element | null) => {
      if (!node) return null;
      const rect = node.getBoundingClientRect();
      return {
        clientWidth: node.clientWidth,
        scrollWidth: node.scrollWidth,
        rectWidth: Math.round(rect.width),
      };
    };
    const shell = document.querySelector('.sg-admin-shell');
    const nav = document.querySelector('.sg-admin-sidebar')?.clientWidth
      ? document.querySelector('.sg-admin-sidebar')
      : document.querySelector('.sg-bottom-nav');
    const dialog = document.querySelector('.sg-cmdk__dialog');
    const list = document.querySelector('.sg-cmdk__list');
    return {
      document: { clientWidth: document.documentElement.clientWidth, scrollWidth: document.documentElement.scrollWidth },
      shell: read(shell),
      navigation: read(nav),
      scopeSwitch: read(document.querySelector('.sg-scope-switch')),
      dialog: read(dialog),
      list: read(list),
    };
  });
}

async function attachStateCoverage(
  testInfo: TestInfo,
  id: string,
  observation: Record<string, unknown>,
) {
  const evidence = {
    id,
    test_ref: `test/example/priv/playwright/tests/admin-design.spec.ts#${testInfo.title}`,
    project: testInfo.project.name,
    viewport: testInfo.project.name === 'admin-design-mobile' ? 'mobile' : 'desktop',
    ...observation,
  };
  await testInfo.attach(`phase264-coverage-${id}.json`, {
    body: JSON.stringify(evidence, null, 2),
    contentType: 'application/json',
  });
}

function assertNoHorizontalOverflow(geometry: Awaited<ReturnType<typeof measureAdminGeometry>>) {
  for (const [surface, measurement] of Object.entries(geometry)) {
    if (!measurement) continue;
    expect(measurement.scrollWidth, `${surface} horizontal overflow`).toBeLessThanOrEqual(
      measurement.clientWidth + 1,
    );
  }
}

/**
 * Phase 35: axe a11y gate.
 * Phase 230 (FAST-02 / D-01): called once per design project from the
 * dedicated axe test declared after the board loop, not once per board.
 * Every board test used to call this helper from `assertBoardScreenshot` and
 * reached it in the same page state (beforeEach -> `/admin/_design` ->
 * nothing else), so the ~84 calls carried the rule coverage of one.
 */
async function assertNoAxeViolations(page: Page, label: string, testInfo?: TestInfo) {
  // Scope to the full WCAG 2.1/2.2 AA tag set (EN 301 549 legal floor) so the
  // gate is literally defensible against modern accessibility standards (D-07).
  // This is a full-document scan: `new AxeBuilder({ page })` below carries no
  // `.include()`, so it scans the whole page rather than a single board
  // element. (The PNG capture in `assertBoardScreenshot` stays element-scoped
  // to the board locator — only this axe scan is full-document.) The axe
  // `best_practice` tag-group is intentionally excluded (D-09): rules like
  // `region` (full-page landmark wrapping) would fail on the admin shell's
  // `<header>` layout, which is intentional Phoenix/LiveView structure rather
  // than a shipped WCAG regression signal for this lane.
  const { violations, incomplete } = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'])
    .analyze();
  // `incomplete` is axe saying "could not decide" (for example a translucent or
  // backdrop-filtered ground). It is recorded from this same analyze() result so
  // the unknowns are visible per project, and it is never asserted, subtracted
  // from the violations or read as a pass.
  // test.info() is the running test's TestInfo, so the call site and the declaration line
  // of the axe test (which contract tests pin verbatim) stay unchanged.
  const incompleteDiagnostics = mapAxeIncompleteNodes(incomplete);
  test.info().annotations.push({
    type: 'axe-incomplete',
    description: JSON.stringify(incompleteDiagnostics),
  });
  if (testInfo) {
    const project = testInfo.project.name;
    const theme = project.includes('dark') ? 'Dark' : project.includes('mobile') ? 'System' : 'Light';
    const diagnosticEvidence = {
      evidence: 'axe-incomplete-current-state-diagnostics; not a pass',
      project,
      theme,
      surface: label,
      state: 'rendered',
      diagnostics: incompleteDiagnostics.map((diagnostic) => ({
        project,
        theme,
        surface: label,
        control: diagnostic.target,
        state: 'rendered',
        axe: diagnostic,
      })),
    };
    const diagnosticsPath = testInfo.outputPath(`phase264-${project}-${theme.toLowerCase()}-admin-design-gallery-rendered-axe-incomplete.json`);
    await writeFile(diagnosticsPath, JSON.stringify(diagnosticEvidence, null, 2));
    await testInfo.attach('phase264-axe-incomplete-diagnostics.json', {
      path: diagnosticsPath,
      contentType: 'application/json',
    });
    const screenshotPath = testInfo.outputPath(`phase264-${project}-${theme.toLowerCase()}-admin-design-gallery-rendered.png`);
    await page.screenshot({ path: screenshotPath });
    await testInfo.attach('phase264-admin-design-gallery-current-state.png', {
      path: screenshotPath,
      contentType: 'image/png',
    });
  }
  const detail =
    violations.length === 0 ? '' : JSON.stringify(violations).slice(0, 2000);
  expect(violations, `${label}: axe violations\n${detail}`).toHaveLength(0);
}

// BGEN-06: the 28 `@snapshot` board PNG compares are parked on pull_request/push/
// schedule runs and run on workflow_dispatch and in the recapture jobs. `1` makes
// each board test `test.skip(...)` so Playwright reports skipped, not silently
// green; unset (or any other value) compares. The untagged axe test is unaffected.
const skipPngCompare = process.env.SIGRA_PNG_COMPARE_SKIP === '1';

/**
 * Element-scoped board screenshot helper.
 * Captures the board element (#boardId) rather than the full page so each
 * board's PNG baseline is independent and stable across admin shell changes.
 * Phase 230 (FAST-02 / D-01): asserts a screenshot only. The WCAG axe scan
 * that used to run here on every board now runs once per design project from
 * the dedicated axe test declared after the board loop.
 */
async function assertBoardScreenshot(page: Page, testInfo: TestInfo, boardId: string) {
  const dark = testInfo.project.name.includes('dark');
  const mobile = testInfo.project.name.includes('mobile');
  const ci = process.env.CI === 'true';
  // CONFIG_BOARDS are full-page composites with more surface area than isolated MG boards.
  // Apply a higher maxDiffPixels/maxDiffPixelRatio budget to absorb rendering variance (D-10).
  const isCfgBoard = boardId.startsWith('board-cfg-');
  const locator = page.locator(`#${boardId}`);
  // A locator capture scrolls the board into view. Keep the shell in flow
  // so neither sticky edge can paint over the board during capture.
  await expect(locator).toHaveScreenshot(`${boardId}.png`, {
    stylePath: join(__dirname, '../helpers/board-capture.css'),
    maxDiffPixels: isCfgBoard
      ? (ci ? 300_000 : dark ? 120_000 : mobile ? 80_000 : 50_000)
      : (ci ? 200_000 : dark ? 75_000 : mobile ? 45_000 : 30_000),
    maxDiffPixelRatio: isCfgBoard
      ? (ci ? 0.30 : dark ? 0.15 : mobile ? 0.12 : 0.09)
      : (ci ? 0.22 : dark ? 0.1 : mobile ? 0.08 : 0.06),
  });
}

const RESPONSIVE_WIDTHS = [320, 375, 768, 1024, 1440] as const;

const COMPONENT_BOARDS = [
  'board-stat', 'board-stat_link', 'board-task_card', 'board-summary_chip',
  'board-applied_chip', 'board-empty_state', 'board-page_back', 'board-scope_ribbon',
  'board-notice',       // designated canary (D-10)
  'board-notice_link', 'board-field_help', 'board-skeleton', 'board-audit_row',
];
const GROUP_BOARDS = [
  'board-mg-1',
  'board-mg-2',
  'board-mg-3',
  'board-mg-4',
  'board-mg-5',
  'board-mg-6',
  'board-mg-7',
  'board-mg-8',
  'board-mg-9',
  'board-mg-10',
  'board-mg-11',
] as const;

const CONFIG_BOARDS = ['board-cfg-overview', 'board-cfg-users-list', 'board-cfg-user-detail', 'board-cfg-audit'] as const;

const GROUP_STATE_MARKERS: Record<(typeof GROUP_BOARDS)[number], string[]> = {
  'board-mg-1': ['mg-1-populated', 'mg-1-zero', 'mg-1-loading', 'mg-1-error'],
  'board-mg-2': ['mg-2-populated', 'mg-2-zero', 'mg-2-loading', 'mg-2-error'],
  'board-mg-3': ['mg-3-populated', 'mg-3-zero-note', 'mg-3-loading-note', 'mg-3-error'],
  'board-mg-4': ['mg-4-populated', 'mg-4-zero', 'mg-4-loading', 'mg-4-error'],
  'board-mg-5': ['mg-5-populated', 'mg-5-zero', 'mg-5-loading', 'mg-5-error'],
  'board-mg-6': ['mg-6-populated', 'mg-6-zero', 'mg-6-loading', 'mg-6-error'],
  'board-mg-7': ['mg-7-populated', 'mg-7-zero', 'mg-7-loading', 'mg-7-error'],
  'board-mg-8': ['mg-8-populated', 'mg-8-zero', 'mg-8-loading', 'mg-8-error'],
  'board-mg-9': ['mg-9-populated', 'mg-9-zero', 'mg-9-loading', 'mg-9-error'],
  'board-mg-10': ['mg-10-populated', 'mg-10-zero', 'mg-10-loading', 'mg-10-error'],
  'board-mg-11': ['mg-11-populated', 'mg-11-zero', 'mg-11-loading', 'mg-11-error'],
};

const normalizeText = (value: string | null) => (value ?? '').replace(/\s+/g, ' ').trim();

async function expectTokensInBothContainers(
  desktop: Locator,
  mobile: Locator,
  tokens: string[],
  label: string,
) {
  const desktopText = normalizeText(await desktop.textContent());
  const mobileText = normalizeText(await mobile.textContent());

  for (const token of tokens) {
    expect(desktopText, `${label}: desktop should include ${token}`).toContain(token);
    expect(mobileText, `${label}: mobile should include ${token}`).toContain(token);
  }
}

async function firstTexts(root: Locator, selector: string, limit = 1) {
  return (await root.locator(selector).evaluateAll(
    (elements, max) =>
      elements
        .slice(0, max as number)
        .map((element) => element.textContent?.replace(/\s+/g, ' ').trim() ?? '')
        .filter(Boolean),
    limit,
  )) as string[];
}

async function assertUserResultEquivalence(desktop: Locator, mobile: Locator, label: string) {
  // The gallery uses static code specimens. Mounted users expose copy buttons.
  const idChip = 'code.sg-code, button.sg-code[data-copy]';
  const id = normalizeText(await desktop.locator(idChip).first().textContent());
  expect(id, `${label}: desktop should expose a user ID`).not.toBe('');
  await expect(mobile.locator(idChip).first()).toHaveText(id);

  const tokens = [
    ...(await firstTexts(desktop, '.sg-strong', 1)),
    id,
    ...(await firstTexts(desktop, '.sg-status-pill', 2)),
    ...(await firstTexts(desktop, 'td:nth-child(3) span', 2)),
    ...(await firstTexts(desktop, 'td:nth-child(4) span', 2)),
    'Open user',
  ];

  await expectTokensInBothContainers(desktop, mobile, tokens, label);
}

async function assertAuditResultEquivalence(desktop: Locator, mobile: Locator, label: string) {
  // Strict guard on the un-sliced desktop locator: the FIRST row inside the desktop
  // container must expose exactly 2 code.sg-code nodes (one event-id code + one action
  // code, both inside the Event-cell <details>).
  //
  // Fails LOUDLY on under-extraction (<2: codes left the Event <td>, became data-attrs,
  // or are hidden from the DOM rather than just visually collapsed by <details>) AND on
  // over-extraction (>2: a stray code node leaked into the first row's cell).
  //
  // Scoped to tbody tr:first-child so the same guard works for both:
  //   • gallery MG-6 (1 static row in [data-testid="mg-6-desktop-results"])
  //   • live /admin/audit and per-user audit (N rows; we assert the per-row count)
  //
  // Do NOT assert on firstTexts(…).length — that helper already .slice(0,2) and filters
  // falsy, so its return is capped at 2 and can never reveal a 3rd stray node (over-
  // extraction silently passes). The raw first-row locator count closes that gap.
  expect(
    await desktop.locator('tbody tr').first().locator('code.sg-code').count(),
    `${label}: desktop must expose exactly 2 audit codes`,
  ).toBe(2);

  const tokens = [
    ...(await firstTexts(desktop, 'code.sg-code', 2)),
    ...(await firstTexts(desktop, '.sg-status-pill', 2)),
    ...(await firstTexts(desktop, 'td:nth-child(3) span', 3)),
  ];

  await expectTokensInBothContainers(desktop, mobile, tokens, label);

  const desktopTone = await desktop.locator('tbody tr, article.sg-list-row').first().getAttribute('data-tone');
  const mobileTone = await mobile.locator('article.sg-list-row').first().getAttribute('data-tone');
  expect(mobileTone, `${label}: mobile tone should match desktop outcome tone`).toBe(desktopTone);
}

async function normalizedInnerHTML(locator: Locator) {
  return locator.evaluate((element) => {
    const clone = element.cloneNode(true) as HTMLElement;
    const comments = document.createTreeWalker(clone, NodeFilter.SHOW_COMMENT);
    const staleComments: Comment[] = [];

    while (comments.nextNode()) {
      staleComments.push(comments.currentNode as Comment);
    }

    staleComments.forEach((comment) => comment.remove());

    clone.querySelectorAll('*').forEach((node) => {
      for (const attribute of Array.from(node.attributes)) {
        if (attribute.name.startsWith('data-phx-') || attribute.name === 'data-phx-id') {
          node.removeAttribute(attribute.name);
        }
      }

      const id = node.getAttribute('id');
      if (id?.startsWith('mg-11-confirm-title-')) {
        node.setAttribute('id', 'mg-11-confirm-title');
      }

      const labelledBy = node.getAttribute('aria-labelledby');
      if (labelledBy?.startsWith('mg-11-confirm-title-')) {
        node.setAttribute('aria-labelledby', 'mg-11-confirm-title');
      }
    });

    return clone.innerHTML.replace(/\s+/g, ' ').trim();
  });
}

test.describe('Design gallery board snapshots', () => {
  // Each design project supplies an authenticated storageState from its matching
  // setup project. The gallery remains deterministic because its literal assigns
  // do not render the setup identity into board screenshots.
  test.beforeEach(async ({ page }) => {
    await page.goto('/admin/_design');
    await waitForLiveViewReady(page);
  });

  test('Phase 264 UI state coverage: route loading and error stay shell-owned', async ({ page }, testInfo) => {
    await createLongOrganization(page);
    const mobile = testInfo.project.name === 'admin-design-mobile';
    const navigation = page.getByRole('navigation', {
      name: mobile ? 'Admin bottom nav' : 'Admin navigation',
    });
    const navigationLink = navigation.getByRole('link').first();
    const scopeSummary = page.locator('.sg-scope-switch > summary');
    const shell = page.locator('.sg-admin-shell');

    await page.evaluate(() => window.dispatchEvent(
      new CustomEvent('phx:page-loading-start', { detail: { kind: 'redirect' } }),
    ));
    await expect.poll(() => shell.getAttribute('aria-busy')).toBe('true');
    await expect.poll(() => page.locator('html').getAttribute('data-sg-admin-page-loading'))
      .toBe('true');
    await expect(navigationLink).toBeVisible();
    await expect(scopeSummary).toBeVisible();
    expect(await navigationLink.getAttribute('aria-busy')).toBeNull();
    expect(await scopeSummary.evaluate((node) => node.tagName.toLowerCase())).toBe('summary');
    await attachStateCoverage(testInfo, 'UI-01', {
      state: 'route-loading',
      shell_busy: await shell.getAttribute('aria-busy'),
      loading_root: await page.locator('html').getAttribute('data-sg-admin-page-loading'),
      loading_rail_count: await page.locator('[data-sg-admin-loading-bar]').count(),
      navigation_control: await navigationLink.innerText(),
    });
    await attachStateCoverage(testInfo, 'UI-05', {
      state: 'route-loading',
      shell_busy: await shell.getAttribute('aria-busy'),
      scope_control: await scopeSummary.innerText(),
      scope_control_role: 'summary',
    });

    await page.evaluate(() => window.dispatchEvent(
      new CustomEvent('phx:page-loading-stop', { detail: { kind: 'patch' } }),
    ));
    await expect.poll(() => shell.getAttribute('aria-busy')).toBeNull();
    await page.evaluate(() => window.dispatchEvent(
      new CustomEvent('phx:page-loading-start', { detail: { kind: 'patch' } }),
    ));
    await expect.poll(() => shell.getAttribute('aria-busy')).toBe('true');
    await page.evaluate(() => window.dispatchEvent(
      new CustomEvent('phx:page-loading-stop', { detail: { kind: 'error' } }),
    ));
    await expect.poll(() => shell.getAttribute('aria-busy')).toBeNull();
    await expect.poll(() => page.locator('html').getAttribute('data-sg-admin-page-loading'))
      .toBeNull();
    await expect(navigationLink).toBeVisible();
    await expect(scopeSummary).toBeVisible();
    expect(await navigationLink.isEnabled()).toBe(true);
    expect(await scopeSummary.evaluate((node) => node.tagName.toLowerCase())).toBe('summary');
    const scopeMenu = page.locator('.sg-scope-switch__menu');
    await expect(scopeMenu).toBeHidden();
    await attachStateCoverage(testInfo, 'UI-02', {
      state: 'route-error-reset',
      shell_busy: await shell.getAttribute('aria-busy'),
      loading_root: await page.locator('html').getAttribute('data-sg-admin-page-loading'),
      navigation_control: await navigationLink.innerText(),
      navigation_enabled: await navigationLink.isEnabled(),
    });
    await attachStateCoverage(testInfo, 'UI-06', {
      state: 'route-error-reset',
      shell_busy: await shell.getAttribute('aria-busy'),
      scope_control: await scopeSummary.innerText(),
      scope_control_role: 'summary',
      scope_menu_hidden: await scopeMenu.isHidden(),
    });
  });

  test('Phase 264 UI state coverage: long organization labels fit navigation and scope', async ({ page }, testInfo) => {
    const { name } = await createLongOrganization(page);
    const geometry = await measureAdminGeometry(page);
    assertNoHorizontalOverflow(geometry);
    const scopeSummary = page.locator('.sg-scope-switch > summary');
    await expect(scopeSummary).toContainText(name);
    const accessibleName = await scopeSummary.getAttribute('aria-label');
    const summaryText = (await scopeSummary.innerText()).replace(/^⌂\s*/, '').trim();
    expect(accessibleName ?? summaryText).toContain(name);
    await attachStateCoverage(testInfo, 'UI-03', {
      state: 'long-organization-navigation-geometry',
      organization_name_length: Array.from(name).length,
      geometry,
    });
    await attachStateCoverage(testInfo, 'UI-04', {
      state: 'long-organization-accessible-context',
      accessible_name: accessibleName ?? summaryText,
      complete_name_preserved: (accessibleName ?? summaryText).includes(name),
      geometry,
    });

    if (testInfo.project.name === 'admin-design-mobile') {
      await scopeSummary.focus();
      await page.keyboard.press('Enter');
    } else {
      await scopeSummary.click();
    }
    const scopeMenu = page.locator('.sg-scope-switch__menu');
    await expect(scopeMenu).toBeVisible();
    const currentTarget = scopeMenu.getByRole('link', { name: new RegExp(name) });
    await expect(currentTarget).toBeVisible();
    await expect(currentTarget).toContainText(name);
    const scopeGeometry = await measureAdminGeometry(page);
    assertNoHorizontalOverflow(scopeGeometry);
    await attachStateCoverage(testInfo, 'UI-07', {
      state: 'long-organization-scope-switch',
      accessible_name: await currentTarget.innerText(),
      complete_name_preserved: (await currentTarget.innerText()).includes(name),
      geometry: scopeGeometry,
      keyboard_outcome: testInfo.project.name === 'admin-design-mobile' ? 'Enter opened scope menu' : 'mouse opened scope menu',
    });
  });

  test('Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection', async ({ page }, testInfo) => {
    const { name, slug } = await createLongOrganization(page);
    const paletteTrigger = page.getByRole('button', { name: 'Open command palette' });
    if (testInfo.project.name === 'admin-design-mobile') {
      await paletteTrigger.focus();
      await page.keyboard.press('Enter');
    } else {
      await paletteTrigger.click();
    }
    const dialog = page.getByRole('dialog', { name: 'Command palette' });
    const input = dialog.getByRole('textbox', { name: 'Find a user or jump to a page' });
    const options = dialog.getByRole('option');
    await expect(options).toHaveCount(3);
    await expect(dialog.locator('[role="option"][aria-selected="true"]')).toHaveCount(1);
    const threeResultLabels = await options.allInnerTexts();
    await attachStateCoverage(testInfo, 'UI-16', {
      state: 'command-palette-populated',
      option_count: await options.count(),
      selected_count: await dialog.locator('[role="option"][aria-selected="true"]').count(),
    });

    await input.fill('Investigate audit');
    await expect(options).toHaveCount(1);
    await expect(dialog.locator('[role="option"][aria-selected="true"]')).toHaveCount(1);
    const oneMatch = await options.first().innerText();
    await input.fill('no-such-phase264-command');
    await expect(options).toHaveCount(0);
    const emptyRow = dialog.locator('.sg-cmdk__empty');
    await expect(emptyRow).toHaveText('Press Enter to find users matching "no-such-phase264-command"');
    await attachStateCoverage(testInfo, 'UI-13', {
      state: 'command-palette-zero-results',
      option_count: await options.count(),
      empty_row: await emptyRow.innerText(),
    });

    await input.fill('Review');
    await expect(options).toHaveCount(1);
    await expect(dialog.locator('[role="option"][aria-selected="true"]')).toHaveCount(1);
    await attachStateCoverage(testInfo, 'UI-19', {
      state: 'command-palette-zero-one-three',
      counts: { zero: 0, one: 1, three: 3 },
      one_match: oneMatch,
      three_result_labels: threeResultLabels,
    });

    const commandLabel = `Review ${name} overview`;
    await input.fill(commandLabel);
    await expect(options).toHaveCount(1);
    const overviewOption = dialog.getByRole('option', { name: commandLabel, exact: true });
    await expect(overviewOption).toBeVisible();
    await expect(overviewOption).toHaveText(commandLabel);
    const geometry = await measureAdminGeometry(page);
    assertNoHorizontalOverflow(geometry);
    await attachStateCoverage(testInfo, 'UI-18', {
      state: 'long-command-label-geometry',
      accessible_name: await overviewOption.innerText(),
      geometry,
    });
    await input.focus();
    await page.keyboard.press('Enter');
    await expect(page).toHaveURL(new RegExp(`/admin/organizations/${slug}$`));
    await waitForLiveViewReady(page);
    await attachStateCoverage(testInfo, 'UI-20', {
      state: 'long-command-keyboard-selection',
      accessible_name: commandLabel,
      complete_name_preserved: commandLabel.includes(name),
      keyboard_outcome: 'Enter navigated to organization overview',
      geometry,
    });
  });

  test('selected command rows and current tabs use the brand tokens in every theme', async ({
    page,
  }, testInfo) => {
    const tokenColor = (element: Locator, token: string) =>
      element.evaluate((node, name) => {
        const probe = document.createElement('span');
        probe.style.color = `var(${name})`;
        (node.closest('.sg-admin-shell') ?? document.documentElement).appendChild(probe);
        const color = getComputedStyle(probe).color;
        probe.remove();
        return color;
      }, token);

    for (const theme of ['Light', 'Dark', 'System'] as const) {
      await page.goto('/admin/auth-branding?panel=dark');
      await waitForLiveViewReady(page);
      const themeRadio = page.getByRole('radio', { name: theme, exact: true });
      await themeRadio.click();
      await expect(themeRadio).toHaveAttribute('aria-checked', 'true');
      const themeSwitchTransition = await themeRadio.evaluate(
        (node) => getComputedStyle(node).transitionProperty,
      );
      expect(themeSwitchTransition, `${theme} theme switch keeps label contrast during palette changes`)
        .not.toContain('color');
      expect(themeSwitchTransition).not.toContain('background-color');

      const currentTab = page.locator('.sg-tabs__tab[aria-current="page"]');
      await expect(currentTab).toBeVisible();
      const currentSquare = await currentTab.evaluate((node) => {
        const style = getComputedStyle(node, '::before');
        return { width: style.width, height: style.height, color: style.backgroundColor };
      });
      expect(currentSquare.width).toBe('8px');
      expect(currentSquare.height).toBe('8px');
      expect(currentSquare.color).toBe(await tokenColor(currentTab, '--sg-color-current-tab'));
      const mobile = testInfo.project.name === 'admin-design-mobile';
      const brandingNavigation = page.getByRole('navigation', {
        name: mobile ? 'Admin bottom nav' : 'Admin navigation',
      });
      const brandingLink = brandingNavigation.getByRole('link', {
        name: mobile ? 'Brand' : 'Branding',
        exact: true,
      });
      await expect(brandingLink).toHaveAttribute('aria-current', 'page');

      if (mobile) {
        // Inactive bottom-nav labels use the muted token too. They must switch
        // immediately with the panel ground; animating their color can expose
        // a dark-on-dark frame while changing themes.
        const bottomNavItems = brandingNavigation.locator('.sg-bottom-nav__item');
        await expect(bottomNavItems).toHaveCount(4);
        for (const item of await bottomNavItems.all()) {
          expect(await item.evaluate((node) => getComputedStyle(node).transitionProperty))
            .not.toContain('color');
        }
      }

      // Phase 262 follow-up: keep the real admin controls readable in every
      // resolved theme. The earlier exploratory 2.83:1 result sampled the
      // 140ms color transition, so wait for each control to reach the actual
      // theme tokens before checking the stable rendered contrast.
      const expectedBrandingForeground = await tokenColor(
        brandingLink,
        mobile ? '--sg-color-brand-strong' : '--sg-color-ink',
      );
      await expect.poll(() => brandingLink.evaluate((node) => getComputedStyle(node).color))
        .toBe(expectedBrandingForeground);
      if (!mobile) {
        const expectedBrandingBackground = await tokenColor(brandingLink, '--sg-color-selected');
        await expect.poll(() => brandingLink.evaluate((node) => getComputedStyle(node).backgroundColor))
          .toBe(expectedBrandingBackground);
      }
      const brandingLinkColors = {
        foreground: await brandingLink.evaluate((node) => getComputedStyle(node).color),
        background: await (mobile ? brandingNavigation : brandingLink).evaluate(
          (node) => getComputedStyle(node).backgroundColor,
        ),
      };
      expect(
        contrastRatio(brandingLinkColors.foreground, brandingLinkColors.background),
        `${theme} active Branding link contrast`,
      ).toBeGreaterThanOrEqual(4.5);

      const saveButton = page.getByRole('button', { name: 'Save profile' });
      const brandingTransitions = await brandingLink.evaluate(
        (node) => getComputedStyle(node).transitionProperty,
      );
      const saveButtonTransitions = await saveButton.evaluate(
        (node) => getComputedStyle(node).transitionProperty,
      );
      expect(brandingTransitions, `${theme} active Branding link keeps contrast during theme changes`)
        .not.toContain('color');
      expect(brandingTransitions).not.toContain('background-color');
      expect(saveButtonTransitions, `${theme} Save profile keeps contrast during theme changes`)
        .not.toContain('color');
      expect(saveButtonTransitions).not.toContain('background-color');
      const expectedButtonForeground = await tokenColor(saveButton, '--sg-color-on-brand');
      const expectedButtonBackground = await tokenColor(saveButton, '--sg-color-brand');
      await expect.poll(() => saveButton.evaluate((node) => getComputedStyle(node).color))
        .toBe(expectedButtonForeground);
      await expect.poll(() => saveButton.evaluate((node) => getComputedStyle(node).backgroundColor))
        .toBe(expectedButtonBackground);
      const saveButtonColors = await saveButton.evaluate((node) => {
        const style = getComputedStyle(node);
        return { foreground: style.color, background: style.backgroundColor };
      });
      expect(
        contrastRatio(saveButtonColors.foreground, saveButtonColors.background),
        `${theme} Save profile button contrast`,
      ).toBeGreaterThanOrEqual(4.5);
      if (mobile) {
        const colorInputs = page.locator('.sg-color-field__input:visible');
        await colorInputs.last().scrollIntoViewIfNeeded();
        const unobscured = await colorInputs.last().evaluate((input) => {
          const rect = input.getBoundingClientRect();
          return document.elementFromPoint(rect.left + rect.width / 2, rect.top + rect.height / 2) === input;
        });
        expect(unobscured, `${theme} color input is reachable above navigation`).toBe(true);
        await page.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
      }
      await assertNoAxeViolations(page, `${theme} auth branding editor`);
      await page.goto('/admin/_design');
      await waitForLiveViewReady(page);
      await page.getByRole('button', { name: 'Open command palette' }).click();
      const selectedRow = page.locator('.sg-cmdk__item[aria-selected="true"]').first();
      await expect(selectedRow).toBeVisible();
      const selectedStyle = await selectedRow.evaluate((node) => {
        const style = getComputedStyle(node);
        return {
          background: style.backgroundColor,
          edgeWidth: style.borderLeftWidth,
          edgeStyle: style.borderLeftStyle,
          edgeColor: style.borderLeftColor,
        };
      });
      expect(selectedStyle.background).toBe(await tokenColor(selectedRow, '--sg-color-selected'));
      expect(selectedStyle.edgeWidth).toBe('2px');
      expect(selectedStyle.edgeStyle).toBe('solid');
      expect(selectedStyle.edgeColor).toBe(await tokenColor(selectedRow, '--sg-color-selected-edge'));
      await page.keyboard.press('Escape');
    }
  });

  // Phase 230 (FAST-02 / D-01): tag the 28 pixel-diff board tests `@snapshot`
  // so they can be event-gated off the PR critical path while the WCAG scan
  // below stays on every lane. The tag lives on this per-board `test(...)`
  // declaration, not on `test.describe` above — tagging the describe would
  // sweep all 41 tests per project, including the 12 behavior tests (plus
  // this file's new axe test) that must stay on PR.
  for (const boardId of [...COMPONENT_BOARDS, ...GROUP_BOARDS, ...CONFIG_BOARDS]) {
    test(`board: ${boardId}`, { tag: '@snapshot' }, async ({ page }, testInfo) => {
      test.skip(skipPngCompare, 'PNG compare parked on PR and push; runs on dispatch and recapture (SIGRA_PNG_COMPARE_SKIP)');
      await assertBoardScreenshot(page, testInfo, boardId);
    });
  }

  // Phase 230 (FAST-02 / D-01): one full-page WCAG 2.1/2.2 AA scan per
  // design project, replacing the ~84 identical per-board scans this file
  // used to run. Every board test reached axe in the same page state (this
  // beforeEach -> `/admin/_design` -> nothing else), so the per-board scans
  // carried the rule coverage of one. Deliberately untagged (no `@snapshot`)
  // so it runs on every lane, including PR. What is lost: per-board axe
  // failure attribution in the test name — a violation still names the
  // offending DOM selector, so the board is identifiable from axe's output.
  test('axe: full-page WCAG 2.1/2.2 AA on the design gallery', async ({ page }, testInfo) => {
    await assertNoAxeViolations(page, 'design-gallery', testInfo);
  });

  test('Phase 264 mobile bottom navigation is Tab reachable', async ({ page }, testInfo) => {
    test.skip(
      testInfo.project.name !== 'admin-design-chromium',
      'Exercise the mobile layout in Chromium, where browser Tab traversal is available.',
    );
    await page.setViewportSize({ width: 390, height: 844 });

    const firstBottomNavLink = page.locator('.sg-bottom-nav__item').first();
    await expect(firstBottomNavLink).toBeVisible();
    const handle = await firstBottomNavLink.elementHandle();
    expect(handle, 'first mobile navigation item exists').not.toBeNull();

    for (let i = 0; i < 120; i += 1) {
      await page.keyboard.press('Tab');
      if (await handle!.evaluate((node) => document.activeElement === node)) {
        expect(await handle!.evaluate((node) => node.matches(':focus-visible'))).toBe(true);
        return;
      }
    }

    throw new Error('Tab traversal did not reach the first mobile bottom-navigation link');
  });

  test('Phase 264 audited control affordances', async ({ page }, testInfo) => {
    const measurements: Array<Record<string, string | boolean>> = [];
    const settle = (target: Locator) =>
      target.evaluate((node) => Promise.all(node.getAnimations().map((animation) => animation.finished.catch(() => null))));
    const focusByKeyboard = async (target: Locator) => {
      const handle = await target.elementHandle();
      expect(handle, 'audited control exists before keyboard focus').not.toBeNull();
      if (testInfo.project.name.includes('mobile')) {
        // The iPhone WebKit preset excludes links from default Tab traversal
        // unless the OS-level Full Keyboard Access setting is enabled. Enter
        // keyboard modality, then focus the mobile link directly so this lane
        // still verifies its :focus-visible ring without claiming to test the
        // platform's keyboard traversal setting.
        await page.keyboard.press('Tab');
        await target.focus();
        return;
      }
      for (let attempt = 0; attempt < 120; attempt += 1) {
        await page.keyboard.press('Tab');
        if (await handle!.evaluate((node) => node === document.activeElement)) return;
      }
      throw new Error('Keyboard traversal did not reach the audited control');
    };
    const tokenColor = (token: string) =>
      page.locator('.sg-admin-shell').evaluate((shell, name) => {
        const probe = document.createElement('span');
        probe.style.color = `var(${name})`;
        shell.appendChild(probe);
        const value = getComputedStyle(probe).color;
        probe.remove();
        return value;
      }, token);
    const expectedRing = () =>
      page.locator('.sg-admin-shell').evaluate((shell) => {
        const probe = document.createElement('span');
        probe.style.boxShadow = 'var(--sg-focus-ring)';
        shell.appendChild(probe);
        const value = getComputedStyle(probe).boxShadow;
        probe.remove();
        return value;
      });
    const assertFocusRing = async (target: Locator, theme: string, control: string) => {
      await focusByKeyboard(target);
      await settle(target);
      await expect(target, `${theme} ${control} receives keyboard focus`).toBeFocused();
      expect(await target.evaluate((node) => node.matches(':focus-visible'))).toBe(true);
      const style = await target.evaluate((node) => {
        const computed = getComputedStyle(node);
        return { boxShadow: computed.boxShadow, outlineStyle: computed.outlineStyle };
      });
      expect(style.boxShadow, `${theme} ${control} uses the shared focus ring`).toBe(await expectedRing());
      expect(style.outlineStyle, `${theme} ${control} avoids a conflicting native outline`).toBe('none');
      measurements.push({
        surface: 'admin-shell',
        control,
        state: 'focus-visible',
        theme,
        ring: style.boxShadow,
        outline: style.outlineStyle,
        focused: true,
      });
    };

    // The example DB can already give this user an organization. Reuse the
    // shared setup helper so the audit works from the picker, invitation, and
    // first-organization branches instead of assuming an empty account.
    const { slug: organizationSlug } = await createOrganization(page, false);

    for (const theme of ['Light', 'Dark', 'System'] as const) {
      await page.goto(`/admin/organizations/${organizationSlug}`);
      await waitForLiveViewReady(page);
      const themeRadio = page.getByRole('radio', { name: theme, exact: true });
      await themeRadio.click();
      await expect(themeRadio).toHaveAttribute('aria-checked', 'true');

      const mobileProject = testInfo.project.name.includes('mobile');
      const navigationSelector = mobileProject
        ? '.sg-bottom-nav__item:visible'
        : '.sg-nav-link:visible';
      const navLink = page.locator(navigationSelector).first();
      const navigationControl = mobileProject
        ? 'mobile-admin-navigation-link'
        : 'admin-navigation-link';
      await assertFocusRing(navLink, theme, navigationControl);

      const scopeSummary = page.locator('.sg-scope-switch > summary:visible');
      await expect(scopeSummary, `${theme} scope switch is available`).toBeVisible();
      if (mobileProject) {
        await focusByKeyboard(scopeSummary);
        await page.keyboard.press('Enter');
      } else {
        await scopeSummary.click();
      }
      const scopeItem = page.locator('.sg-scope-switch__item:visible').first();
      await expect(scopeItem, `${theme} scope switch has an option`).toBeVisible();
      await assertFocusRing(scopeItem, theme, 'admin-scope-switch-item');

      await page.goto('/admin/auth-branding?panel=dark');
      await waitForLiveViewReady(page);
      const brandingThemeRadio = page.getByRole('radio', { name: theme, exact: true });
      await brandingThemeRadio.click();
      await expect(brandingThemeRadio).toHaveAttribute('aria-checked', 'true');

      const colorInput = page.locator('.sg-color-field__input:visible').first();
      await expect(colorInput, `${theme} branding color field is visible`).toBeVisible();
      const colorEdge = await colorInput.evaluate((node) => getComputedStyle(node).borderTopColor);
      expect(colorEdge, `${theme} branding color field uses the control edge`).toBe(
        await tokenColor('--sg-color-control-edge'),
      );
      measurements.push({
        surface: 'auth-branding',
        control: 'branding-color-field',
        state: 'resting-edge',
        theme,
        edge: colorEdge,
      });
      await assertFocusRing(colorInput, theme, 'branding-color-field');

      const paletteTrigger = page.getByRole('button', { name: 'Open command palette' });
      await expect(paletteTrigger, `${theme} command palette trigger is visible`).toBeVisible();
      const paletteEdge = await paletteTrigger.evaluate((node) => getComputedStyle(node).borderTopColor);
      expect(paletteEdge, `${theme} command palette uses the control edge`).toBe(
        await tokenColor('--sg-color-control-edge'),
      );
      measurements.push({
        surface: 'admin-shell',
        control: 'command-palette-trigger',
        state: 'resting-edge',
        theme,
        edge: paletteEdge,
      });
      await assertFocusRing(paletteTrigger, theme, 'command-palette-trigger');

      const image = await page.screenshot();
      const imagePath = testInfo.outputPath(`phase264-${theme.toLowerCase()}-admin-controls.png`);
      await writeFile(imagePath, image);
      await testInfo.attach(`phase264-${theme.toLowerCase()}-admin-controls.png`, {
        path: imagePath,
        contentType: 'image/png',
      });
    }

    const measurementsPath = testInfo.outputPath('phase264-admin-control-measurements.json');
    const evidence = JSON.stringify({ evidence: 'current-state-capture; no pixel parity claim', measurements }, null, 2);
    await writeFile(measurementsPath, evidence);
    await testInfo.attach('phase264-admin-control-measurements.json', {
      path: measurementsPath,
      contentType: 'application/json',
    });
  });

  // BTOK-03 (Phase 261): the non-text 3:1 contrast checks axe cannot make. axe
  // reads text contrast; a focus ring, a control edge and a logo square are
  // non-text (WCAG 1.4.11), so they are measured here from the real computed
  // styles in each theme project. Untagged (no `@snapshot`): it runs on every lane.
  test('non-text 3:1: focus ring, control edge and logo square', async ({ page }, testInfo) => {
    const NON_TEXT_MIN = 3;
    // Positive control: identical colours must not reach 3:1, or the ratio helper is a no-op.
    expect(contrastRatio('rgb(255, 255, 255)', 'rgb(255, 255, 255)')).toBeLessThan(NON_TEXT_MIN);

    const colours = (boxShadow: string) => boxShadow.match(/(?:rgba?|oklab)\([^)]*\)/g) ?? [];
    const settle = (el: Locator) =>
      el.evaluate((node) => Promise.all(node.getAnimations().map((a) => a.finished.catch(() => null))));
    // Tab until the target is the active element (keyboard focus, so :focus-visible matches),
    // falling back to a programmatic focus after one Tab has set the keyboard modality.
    const focusByKeyboard = async (target: Locator) => {
      const handle = await target.elementHandle();
      for (let i = 0; i < 120; i += 1) {
        await page.keyboard.press('Tab');
        if (await handle!.evaluate((node) => node === document.activeElement)) return;
      }
      await target.focus();
    };

    // The two grounds: the page ground and the panel ground, as this project's theme shows them.
    const grounds = await page.evaluate(() => {
      const shell = document.querySelector('.sg-admin-shell')!;
      const read = (token: string) => {
        const probe = document.createElement('div');
        probe.style.background = `var(${token})`;
        shell.appendChild(probe);
        const colour = getComputedStyle(probe).backgroundColor;
        probe.remove();
        return colour;
      };
      return { page: read('--sg-color-subtle'), panel: read('--sg-color-panel') };
    });

    // `.first()` of the enabled, visible controls. The gallery's first secondary button is an
    // aria-disabled link (dimmed, tabindex -1), which would not be a real control to measure.
    const secondary = page
      .locator('.sg-btn--secondary:not([aria-disabled="true"]):not(.is-disabled):not([disabled]):visible')
      .first();
    const input = page.locator('.sg-input:visible').first();
    const select = page.locator('.sg-select:visible').first();
    expect(await secondary.count(), 'an enabled .sg-btn--secondary must be on the gallery').toBe(1);
    expect(await input.count(), 'a .sg-input must be on the gallery').toBe(1);
    const hasSelect = (await select.count()) === 1;

    // Resting control edges first (before any focus changes the border and shadow).
    const secondaryShadow = await secondary.evaluate((el) => getComputedStyle(el).boxShadow);
    expect(secondaryShadow, 'the resting secondary edge is an inset box-shadow layer').toContain('inset');
    const inputEdge = await input.evaluate((el) => getComputedStyle(el).borderTopColor);
    const selectEdge = hasSelect ? await select.evaluate((el) => getComputedStyle(el).borderTopColor) : null;

    // Focus rings: the LAST box-shadow layer of the focused control is the ring.
    const rings: string[] = [];
    for (const target of [secondary, input]) {
      await focusByKeyboard(target);
      await settle(target);
      expect(await target.evaluate((el) => el.matches(':focus-visible')), 'the ring is measured in :focus-visible').toBe(true);
      const layers = colours(await target.evaluate((el) => getComputedStyle(el).boxShadow));
      expect(layers.length, 'a focused control shows the two-layer ring').toBeGreaterThanOrEqual(2);
      rings.push(layers[layers.length - 1]);
    }

    // Logo square: the second distinct fill of the shown scheme's SVG (an <img> exposes no computed fill).
    const squareOf = async (path: string) => {
      const res = await page.request.get(path);
      expect(res.ok(), `${path} must be served`).toBe(true);
      const fills = [...new Set([...(await res.text()).matchAll(/fill="(#[0-9a-fA-F]{6})"/g)].map((m) => m[1]))];
      expect(fills.length, `${path} carries a letter fill and a square fill`).toBeGreaterThanOrEqual(2);
      return fills[1];
    };
    const squares = [await squareOf('/images/sigra-logo-primary.svg'), await squareOf('/images/sigra-logo-primary-dark.svg')];
    const dark = await page.evaluate(() => window.matchMedia('(prefers-color-scheme: dark)').matches);
    const logoSquare = hexToRgbString(squares[dark ? 1 : 0]);

    const measured: [string, string, string][] = [
      ['focus ring of .sg-btn--secondary vs page', rings[0], grounds.page],
      ['focus ring of .sg-btn--secondary vs panel', rings[0], grounds.panel],
      ['focus ring of .sg-input vs page', rings[1], grounds.page],
      ['focus ring of .sg-input vs panel', rings[1], grounds.panel],
      ['control edge of .sg-input vs panel', inputEdge, grounds.panel],
      ['control edge of .sg-btn--secondary vs panel', colours(secondaryShadow)[0], grounds.panel],
      [`logo square (${dark ? 'dark' : 'light'}) vs page`, logoSquare, grounds.page],
    ];
    if (selectEdge) measured.push(['control edge of .sg-select vs panel', selectEdge, grounds.panel]);
    // Seven measurements, eight when a .sg-select is on the gallery: a missing element or colour cannot pass.
    expect(measured).toHaveLength(hasSelect ? 8 : 7);

    const ratios = measured.map(([label, fg, bg]) => [label, contrastRatio(fg, bg)] as const);
    testInfo.annotations.push({
      type: 'non-text-3-1',
      description: ratios.map(([label, ratio]) => `${label}=${ratio.toFixed(2)}`).join('; '),
    });
    for (const [label, ratio] of ratios) {
      expect(ratio, `${label} must reach ${NON_TEXT_MIN}:1`).toBeGreaterThanOrEqual(NON_TEXT_MIN);
    }
  });

  test('notice_link board is registered as a standalone L1 component', async () => {
    expect(COMPONENT_BOARDS).toHaveLength(13);
    expect(COMPONENT_BOARDS).toContain('board-notice');
    expect(COMPONENT_BOARDS).toContain('board-notice_link');
  });

  test('component and group boards do not overflow at required responsive widths', async ({
    page,
  }) => {
    for (const width of RESPONSIVE_WIDTHS) {
      await page.setViewportSize({ width, height: 900 });

      for (const boardId of [...COMPONENT_BOARDS, ...GROUP_BOARDS, ...CONFIG_BOARDS]) {
        const board = page.locator(`#${boardId}`);
        await expect(board, `${boardId} should exist at ${width}px`).toBeVisible();

        const fit = await board.evaluate((element) => {
          const boardRect = element.getBoundingClientRect();
          const children = Array.from(element.querySelectorAll('*'));
          const overflowingChild = children.find((child) => {
            const rect = child.getBoundingClientRect();
            return rect.left < -1 || rect.right > window.innerWidth + 1;
          });

          const overflow = [element, ...children].filter((child) => child.scrollWidth > child.clientWidth + 1)
            .map((child) => `${child.tagName.toLowerCase()}.${Array.from(child.classList).join('.')}:${child.clientWidth}/${child.scrollWidth}`);
          return {
            boardInsideViewport: boardRect.left >= -1 && boardRect.right <= window.innerWidth + 1,
            noHorizontalOverflow: element.scrollWidth <= element.clientWidth + 1,
            overflowingChild: overflowingChild
              ? `${overflowingChild.tagName.toLowerCase()}.${Array.from(overflowingChild.classList).join('.')}`
              : null,
            overflow,
          };
        });

        expect(
          fit,
          `${boardId} should stay inside ${width}px viewport without scrollWidth overflow: ${JSON.stringify(fit.overflow)}`,
        ).toMatchObject({
          boardInsideViewport: true,
          noHorizontalOverflow: true,
          overflowingChild: null,
        });
      }
    }
  });

  test('config boards expose expected archetype sections', async ({ page }) => {
    for (const boardId of CONFIG_BOARDS) {
      const board = page.locator(`#${boardId}`);
      await expect(board, `${boardId} should be visible`).toBeVisible();
      // Each composite must have an h1 or h2 (archetype header)
      const headings = board.locator('h1, h2');
      await expect(headings.first(), `${boardId} should have at least one heading`).toBeVisible();
    }
  });

  test('group boards expose catalog states and right components', async ({ page }) => {
    for (const boardId of GROUP_BOARDS) {
      const board = page.locator(`#${boardId}`);
      await expect(board, `${boardId} should be visible`).toBeVisible();

      for (const marker of GROUP_STATE_MARKERS[boardId]) {
        await expect(
          page.locator(`[data-testid="${marker}"]`),
          `${boardId} should expose ${marker}`,
        ).toBeVisible();
      }
    }

    await expect(page.locator('#board-mg-1 .sg-metric')).toHaveCount(6);
    await expect(page.locator('#board-mg-2 .sg-applied-chip')).toHaveCount(6);
    await expect(page.locator('#board-mg-3 article.sg-card')).toHaveCount(2);
    await expect(page.locator('#board-mg-3')).not.toHaveClass(/(^|\s)sg-card(\s|$)/);
    await expect(page.locator('#board-mg-4 .sg-notice')).toHaveCount(3);
    await expect(page.locator('[data-testid="mg-5-desktop-results"]')).toBeAttached();
    await expect(page.locator('[data-testid="mg-5-mobile-results"]')).toBeAttached();
    await expect(page.locator('[data-testid="mg-6-desktop-results"]')).toBeAttached();
    await expect(page.locator('[data-testid="mg-6-mobile-results"]')).toBeAttached();
    await expect(page.locator('#board-mg-6 article.sg-list-row')).toHaveCount(3);
    await expect(page.locator('#board-mg-7 .sg-list-row')).toHaveCount(3);
    await expect(page.locator('#board-mg-8 .sg-list-row')).toHaveCount(3);
    await expect(page.locator('#board-mg-9 .sg-summary-facts')).toHaveCount(1);
    await expect(page.locator('#board-mg-10 .sg-detail-grid')).toHaveCount(2);
    await expect(page.locator('#board-mg-11 .sg-confirm-overlay .sg-confirm-dialog')).toHaveCount(
      2,
    );

    const nestedCards = await page.locator(GROUP_BOARDS.map((id) => `#${id}`).join(',')).evaluateAll(
      (boards) =>
        boards.flatMap((board) => {
          if (board.hasAttribute('data-sg-card-nesting-audit-only')) return [];
          const nested = board.querySelectorAll('.sg-card .sg-card:not(.sg-skeleton)');
          return Array.from(nested).map((element) => ({
            boardId: board.id,
            className: element.getAttribute('class'),
          }));
        }),
    );

    expect(nestedCards, 'group boards should not contain .sg-card .sg-card nesting').toEqual([]);
  });

  test('MG-5 and MG-6 desktop and mobile representations are content-equivalent', async ({
    page,
  }) => {
    await assertUserResultEquivalence(
      page.locator('[data-testid="mg-5-desktop-results"]'),
      page.locator('[data-testid="mg-5-mobile-results"]'),
      'gallery MG-5',
    );

    await assertAuditResultEquivalence(
      page.locator('[data-testid="mg-6-desktop-results"]'),
      page.locator('[data-testid="mg-6-mobile-results"]'),
      'gallery MG-6',
    );
    await expectTokensInBothContainers(
      page.locator('[data-testid="mg-6-populated"]'),
      page.locator('[data-testid="mg-6-populated"]'),
      ['Previous page', 'Next page', 'Export CSV'],
      'gallery MG-6 controls',
    );

    await page.goto('/admin/users');
    await waitForLiveViewReady(page);
    await assertUserResultEquivalence(
      page.locator('[data-testid="admin-users-desktop-results"]'),
      page.locator('[data-testid="admin-users-mobile-results"]'),
      'admin users',
    );

    await page.goto('/admin/audit');
    await waitForLiveViewReady(page);
    const auditDesktop = page.locator('[data-testid="admin-audit-desktop-results"]');
    if ((await auditDesktop.count()) > 0) {
      await assertAuditResultEquivalence(
        auditDesktop,
        page.locator('[data-testid="admin-audit-mobile-results"]'),
        'admin audit',
      );
      await expect(page.getByRole('link', { name: 'Export CSV' })).toBeAttached();
    }

    // Filter to the seeded admin (admin@demo.tasklane.test) deterministically — the users index
    // orders by inserted_at DESC so the harness-created login user would otherwise be first-listed
    // with only ~3 audit events (insufficient to trigger pagination at page_size 25).
    await page.goto('/admin/users?q=admin%40demo.tasklane.test');
    await waitForLiveViewReady(page);
    const userDetailHref = await page
      .locator('[data-testid="admin-users-desktop-results"] a', { hasText: 'Open user' })
      .first()
      .getAttribute('href');
    if (!userDetailHref) throw new Error('admin users first Open user link is missing href');
    await page.goto(userDetailHref);
    await waitForLiveViewReady(page);
    await page.getByRole('link', { name: 'View full audit' }).click();
    await waitForLiveViewReady(page);

    const userAuditDesktop = page.locator('[data-testid="admin-audit-user-desktop-results"]');
    if ((await userAuditDesktop.count()) > 0) {
      await assertAuditResultEquivalence(
        userAuditDesktop,
        page.locator('[data-testid="admin-audit-user-mobile-results"]'),
        'admin user audit',
      );
    }
  });

  test('filter form submits via real GET submission and returns filtered results', async ({ page }) => {
    // D-02 guard: the filter input must be inside a <form method="get"> so that
    // typing + clicking Search actually submits the form. This test navigates to
    // the Users index WITHOUT a pre-built ?q= query string and performs a real
    // form submission — a filter input accidentally placed outside the form would
    // cause this test to time-out waiting for filtered results, catching the D-01
    // reflow risk that the existing equivalence spec (which navigates via
    // page.goto('/admin/users?q=...')) would silently miss.
    await page.goto('/admin/users');
    await waitForLiveViewReady(page);

    // Verify we start on the unfiltered index (full user list present).
    const desktopResults = page.locator('[data-testid="admin-users-desktop-results"]');
    const mobileResults = page.locator('[data-testid="admin-users-mobile-results"]');
    await expect(desktopResults).toBeAttached();
    await expect(mobileResults).toBeAttached();

    // Type a deterministic query into the search input (placeholder: "Email, user id, or name").
    // Target the stable seeded platform admin — present in all test runs.
    const searchInput = page.getByPlaceholder('Email, user id, or name');
    await expect(searchInput, 'search input should be present').toBeAttached();
    await searchInput.fill('admin@demo.tasklane.test');

    // Click the "Search" submit button — this is the real form submission (not goto).
    // If the input is outside the <form>, clicking Search navigates with an empty ?q=
    // and no filtered results appear, failing the assertion below.
    await Promise.all([
      page.waitForURL((url) => url.searchParams.get('q') === 'admin@demo.tasklane.test', {
        timeout: 30_000,
      }),
      page.getByRole('button', { name: 'Search' }).click(),
    ]);
    await waitForLiveViewReady(page);

    // Assert the filtered result appears in both desktop and mobile containers.
    await assertUserResultEquivalence(
      desktopResults,
      mobileResults,
      'filter form submit — filtered users',
    );

    // Confirm the result row contains the queried email address in at least one container.
    const desktopText = await desktopResults.textContent();
    expect(desktopText, 'desktop results should contain the searched email').toContain(
      'admin@demo.tasklane.test',
    );
  });

  test('reused group examples render byte-coherently for equivalent data', async ({ page }) => {
    for (const pair of [
      ['mg-2-coherence-a', 'mg-2-coherence-b'],
      ['mg-6-coherence-a', 'mg-6-coherence-b'],
      ['mg-11-coherence-a', 'mg-11-coherence-b'],
    ] as const) {
      await expect(normalizedInnerHTML(page.locator(`[data-testid="${pair[0]}"]`))).resolves.toEqual(
        await normalizedInnerHTML(page.locator(`[data-testid="${pair[1]}"]`)),
      );
    }
  });

  test('metrics and help boards expose required L1 state evidence', async ({ page }) => {
    const statBoard = page.locator('#board-stat');
    await expect(statBoard.getByText('read-only KPI')).toBeVisible();
    const statRoot = statBoard.locator('.sg-metric').first();
    await expect(statRoot).not.toHaveAttribute('href', /.+/);
    await expect(statRoot).not.toHaveAttribute('tabindex', /.+/);
    await expect(statRoot).not.toHaveClass(/sg-card-hover/);
    await expect(statBoard.locator('a')).toHaveCount(0);

    const statLinkBoard = page.locator('#board-stat_link');
    for (const label of ['default', 'hover', 'focus-visible', 'active']) {
      await expect(statLinkBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(statLinkBoard.locator('.sg-metric-link')).toHaveCount(4);

    const summaryBoard = page.locator('#board-summary_chip');
    for (const label of [
      'tone: neutral',
      'tone: ok',
      'tone: warn',
      'tone: risk',
      'tone: info',
      'help closed',
      'help open',
      'focus-visible',
    ]) {
      await expect(summaryBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(summaryBoard.locator('[data-sg-metric-help-root]')).toHaveCount(3);
    await expect(summaryBoard.locator('[data-help-open="true"]')).toHaveCount(1);
    await expect(summaryBoard.locator('[role="tooltip"]')).toHaveCount(3);

    const fieldHelpBoard = page.locator('#board-field_help');
    for (const label of ['closed', 'open', 'focus-visible', 'click/tap', 'Escape close']) {
      await expect(fieldHelpBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(fieldHelpBoard.locator('[data-sg-field-help-root]')).toHaveCount(5);
    await expect(fieldHelpBoard.locator('[role="tooltip"]')).toHaveCount(5);
    await expect(
      fieldHelpBoard.locator(
        '.sg-field-help__panel a, .sg-field-help__panel button, .sg-field-help__panel [phx-click], .sg-field-help__panel [role="button"]',
      ),
    ).toHaveCount(0);
  });

  test('action boards expose required L1 state evidence and inert disabled examples', async ({
    page,
  }) => {
    const taskBoard = page.locator('#board-task_card');
    for (const label of ['default', 'hover', 'CTA focus-visible', 'CTA active', 'disabled']) {
      await expect(taskBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(taskBoard.locator('article.sg-card-hover')).toHaveCount(4);
    await expect(taskBoard.locator('article[tabindex], article[href]')).toHaveCount(0);

    for (const id of [
      'task-card-disabled-native',
      'task-card-disabled-aria',
      'task-card-disabled-class',
    ]) {
      const disabledExample = page.locator(`#${id}`);
      await expect(disabledExample).toBeVisible();
      const inert = await disabledExample.evaluate((element) => {
        const el = element as HTMLElement & { disabled?: boolean };
        return {
          pointerEvents: getComputedStyle(el).pointerEvents,
          disabled: el.disabled === true,
          tabIndex: el.tabIndex,
          href: el.getAttribute('href'),
        };
      });
      expect(inert.pointerEvents, `${id} should ignore pointer input`).toBe('none');
      expect(
        inert.disabled || inert.tabIndex < 0 || inert.href === null,
        `${id} should not be keyboard focusable`,
      ).toBeTruthy();
    }

    const chipBoard = page.locator('#board-applied_chip');
    for (const label of ['default', 'hover', 'focus-visible', 'active']) {
      await expect(chipBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(
      chipBoard.locator('.sg-applied-chip__remove[aria-label="Remove filter Role: Admin"]'),
    ).toHaveCount(4);
    await expect(chipBoard.locator('.sg-applied-chip__remove span[aria-hidden="true"]')).toHaveCount(
      4,
    );

    const pageBackBoard = page.locator('#board-page_back');
    for (const label of ['default', 'hover', 'focus-visible', 'active']) {
      await expect(pageBackBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(pageBackBoard.locator('a.sg-btn--ghost')).toHaveCount(4);
    await expect(pageBackBoard.locator('a', { hasText: 'Back to users' })).toHaveCount(4);
    await expect(pageBackBoard.locator('span[aria-hidden="true"]')).toHaveCount(4);
  });

  test('content and notice boards expose required L1 state evidence', async ({ page }) => {
    const emptyBoard = page.locator('#board-empty_state');
    await expect(emptyBoard.getByText('No users found', { exact: true })).toBeVisible();
    await expect(emptyBoard.getByText('Try adjusting your filters.', { exact: true })).toBeVisible();

    const scopeBoard = page.locator('#board-scope_ribbon');
    for (const label of ['global scope', 'org scope']) {
      await expect(scopeBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(scopeBoard.locator('.sg-scope-ribbon')).toHaveCount(2);
    await expect(
      scopeBoard.locator('.sg-scope-ribbon[href], .sg-scope-ribbon[role="link"], .sg-scope-ribbon[tabindex]'),
    ).toHaveCount(0);

    const noticeBoard = page.locator('#board-notice');
    for (const label of [
      'tone: nil (neutral)',
      'tone: ok',
      'tone: warn',
      'tone: risk (with embedded notice_link)',
      'tone: info',
    ]) {
      await expect(noticeBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(noticeBoard.locator('.sg-notice')).toHaveCount(5);
    await expect(noticeBoard.locator('.sg-notice[role="alert"], .sg-notice[role="status"]')).toHaveCount(
      0,
    );
    for (const tone of ['ok', 'warn', 'risk', 'info']) {
      await expect(noticeBoard.locator(`.sg-notice[data-tone="${tone}"]`)).toHaveCount(1);
    }

    const noticeLinkBoard = page.locator('#board-notice_link');
    for (const label of ['default', 'hover', 'focus-visible', 'active']) {
      await expect(noticeLinkBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(noticeLinkBoard.locator('a.sg-notice__action')).toHaveCount(4);
    await expect(
      noticeLinkBoard.locator('a.sg-notice__action[href="/admin/users?needs_review=true"]', {
        hasText: 'Review accounts',
      }),
    ).toHaveCount(4);
  });

  test('skeleton and audit_row boards expose required L1 state evidence and reduced motion', async ({
    page,
  }) => {
    const skeletonBoard = page.locator('#board-skeleton');
    for (const label of [
      'aria-busy container',
      'line skeleton',
      'block skeleton',
      'card skeleton',
      'reduced motion static',
    ]) {
      await expect(skeletonBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(skeletonBoard.locator('[aria-busy="true"]')).toHaveCount(1);
    await expect(skeletonBoard.locator('.sg-skeleton[aria-busy]')).toHaveCount(0);
    await expect(skeletonBoard.locator('.sg-skeleton')).toHaveCount(5);

    await page.emulateMedia({ reducedMotion: 'reduce' });
    const reducedMotion = await skeletonBoard.locator('.sg-skeleton').first().evaluate((element) => {
      const after = getComputedStyle(element, '::after');
      const toMs = (duration: string) =>
        duration
          .split(',')
          .map((part) => part.trim())
          .filter(Boolean)
          .map((part) => {
            const value = Number.parseFloat(part);
            return part.endsWith('ms') ? value : value * 1000;
          });

      return {
        animationName: after.animationName,
        maxDurationMs: Math.max(...toMs(after.animationDuration)),
        iterationCounts: after.animationIterationCount.split(',').map((part) => part.trim()),
      };
    });

    expect(
      reducedMotion.animationName === 'none' || reducedMotion.maxDurationMs <= 1,
      'reduced motion should strip active skeleton shimmer movement',
    ).toBeTruthy();
    expect(reducedMotion.iterationCounts.every((count) => count === '1')).toBeTruthy();
    await page.emulateMedia({ reducedMotion: 'no-preference' });

    const auditBoard = page.locator('#board-audit_row');
    for (const label of ['success compact', 'info full with codes', 'risk failure']) {
      await expect(auditBoard.getByText(label, { exact: true })).toBeVisible();
    }
    await expect(auditBoard.locator('article.sg-list-row')).toHaveCount(3);
    await expect(auditBoard.locator('article.sg-list-row:not([data-tone])')).toHaveCount(1);
    await expect(auditBoard.locator('article.sg-list-row[data-tone="info"]')).toHaveCount(1);
    await expect(auditBoard.locator('article.sg-list-row[data-tone="risk"]')).toHaveCount(1);
    await expect(auditBoard.locator('.sg-status-pill[data-tone="info"]')).toHaveCount(2);
    await expect(auditBoard.locator('.sg-status-pill[data-tone="risk"]')).toHaveCount(1);
    await expect(auditBoard.locator('code.sg-code')).toHaveCount(2);
    await expect(auditBoard.getByText('uuid-5678', { exact: true })).toBeVisible();
    await expect(auditBoard.getByText('session.create', { exact: true })).toBeVisible();
  });

  test('help states open and close with Escape without trapping focus', async ({ page }) => {
    const fieldHelp = page.locator('#board-field_help [data-sg-field-help-root]').first();
    const fieldTrigger = fieldHelp.locator('[data-sg-field-help-trigger]');
    const fieldPanelId = await fieldTrigger.getAttribute('aria-controls');
    if (!fieldPanelId) throw new Error('field_help trigger is missing aria-controls');
    const fieldPanel = page.locator(`#${fieldPanelId}`);

    await fieldTrigger.focus();
    await expect(fieldTrigger).toHaveAttribute('aria-expanded', 'true');
    await expect(fieldHelp).toHaveAttribute('data-help-open', 'true');
    await expect(fieldPanel).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(fieldTrigger).toHaveAttribute('aria-expanded', 'false');
    await expect(fieldHelp).not.toHaveAttribute('data-help-open', 'true');
    await expect(fieldPanel).toBeHidden();
    await expect(fieldTrigger).toBeFocused();

    const metricHelp = page.locator('#board-summary_chip [data-sg-metric-help-root]').first();
    const metricPanelId = await metricHelp.getAttribute('aria-describedby');
    if (!metricPanelId) throw new Error('summary_chip help root is missing aria-describedby');
    const metricPanel = page.locator(`#${metricPanelId}`);

    await metricHelp.focus();
    await expect(metricHelp).toHaveAttribute('data-help-open', 'true');
    await expect(metricPanel).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(metricHelp).not.toHaveAttribute('data-help-open', 'true');
    await expect(metricPanel).toBeHidden();
    await expect(metricHelp).toBeFocused();
  });
});
