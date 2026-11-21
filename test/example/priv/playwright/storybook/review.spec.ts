import { expect, test } from '@playwright/test';
import { loginDemoAdmin, waitForLiveViewReady } from '../helpers/adminFlows';

type StorybookAsset = {
  contentType: string;
  bytes: number;
  status: number;
};

test('review tracer: render the Users catalog and open the mounted route', async ({ page }) => {
  const storybookAssets: Promise<StorybookAsset>[] = [];

  page.on('response', (response) => {
    const url = new URL(response.url());
    if (!url.pathname.startsWith('/admin/storybook/assets/')) return;

    storybookAssets.push(
      (async () => {
        const body = await response.body();
        return {
          contentType: (await response.headerValue('content-type')) ?? '',
          bytes: body.byteLength,
          status: response.status(),
        };
      })(),
    );
  });

  await loginDemoAdmin(page);
  await page.goto('/admin/storybook/users');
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
  await expect(cards).toHaveCount(4);

  const fixtureIds = await cards.locator('code.sg-code').allTextContents();
  expect(fixtureIds).toEqual([
    '00000000-0000-4000-8000-000000000002',
    '00000000-0000-4000-8000-000000000003',
    '00000000-0000-4000-8000-000000000004',
    '00000000-0000-4000-8000-000000000005',
  ]);
  expect(new Set(fixtureIds).size).toBe(fixtureIds.length);

  await expect(cards.nth(0)).toContainText('active.user@demo.tasklane.test');
  await expect(cards.nth(0)).toContainText('Tasklane Demo Org');
  await expect(cards.nth(0)).toContainText('Active');
  await expect(cards.nth(1)).toContainText('unconfirmed.user@demo.tasklane.test');
  await expect(cards.nth(1)).toContainText('Unconfirmed');
  await expect(cards.nth(2)).toContainText('locked.user@demo.tasklane.test');
  await expect(cards.nth(2)).toContainText('Locked');
  await expect(cards.nth(2)).toContainText('No MFA');
  await expect(cards.nth(3)).toContainText('deletion.user@demo.tasklane.test');
  await expect(cards.nth(3)).toContainText('Deletion scheduled');

  await story.getByRole('button', { name: 'More filters', exact: true }).click();
  await expect(story.getByLabel('Organization', { exact: true })).toBeVisible();
  await expect(story.locator('select[name="provider"]')).toBeVisible();

  const openUsers = story.getByRole('link', { name: 'Open Users in Tasklane', exact: true });
  await expect(openUsers).toHaveAttribute('href', '/admin/users');
  await expect(openUsers).toHaveAttribute('target', '_top');
  await openUsers.click();
  await expect(page).toHaveURL(/\/admin\/users$/);
  await waitForLiveViewReady(page);

  await page.getByLabel('Search', { exact: true }).fill('morgan@demo.tasklane.test');
  await page.getByRole('button', { name: 'Search', exact: true }).click();
  await expect(page).toHaveURL(/\/admin\/users\?q=morgan%40demo\.tasklane\.test/);
  const mountedResults = page.getByTestId('admin-users-desktop-results');
  const mountedMorgan = mountedResults.getByText('morgan@demo.tasklane.test', { exact: true });
  await expect(mountedMorgan).toBeVisible();
  const mountedRow = mountedMorgan.locator('xpath=ancestor::tr');
  const mountedId = await mountedRow.locator('code.sg-code').textContent();
  expect(mountedId).toBeTruthy();
  expect(fixtureIds).not.toContain(mountedId);
  await expect(mountedRow).toContainText('Active');
  console.info(
    `Mounted Morgan LiveView row status snapshot: ${(await mountedRow.innerText()).replace(/\s+/g, ' ').trim()}`,
  );

  const assets = await Promise.all(storybookAssets);
  expect(assets.length).toBeGreaterThan(0);
  expect(assets.every((asset) => asset.status === 200)).toBe(true);
  const cssBytes = assets
    .filter((asset) => asset.contentType.toLowerCase().includes('text/css'))
    .reduce((total, asset) => total + asset.bytes, 0);
  const jsBytes = assets
    .filter((asset) => asset.contentType.toLowerCase().includes('javascript'))
    .reduce((total, asset) => total + asset.bytes, 0);
  expect(cssBytes).toBeGreaterThan(0);
  expect(jsBytes).toBeGreaterThan(0);
  console.info(`Storybook response body bytes: CSS ${cssBytes}; JavaScript ${jsBytes}`);
});
