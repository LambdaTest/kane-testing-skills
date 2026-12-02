# From intent block to Playwright test

## Intent block (input)

```markdown
## Intent: shoppers can apply a promo code at checkout
Source: SHOP-412
Start URL: local: npm run dev (http://localhost:3000)
Test data: seeded product "Trail Mug" ($42.00); codes SPRING10 (valid, 10%), WINTER5 (expired)

| # | Criterion | Layer |
|---|-----------|-------|
| 1 | Applying SPRING10 shows "Discount: -$4.20" and total "$37.80" | e2e |
| 2 | Applying WINTER5 shows "This code has expired" and the total stays "$42.00" | e2e |
| 3 | The applied code survives a page reload | e2e |
```

## Test (output)

```ts
import { test, expect } from '@playwright/test';

test.describe('promo codes at checkout (SHOP-412)', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/products/trail-mug');
    await page.getByRole('button', { name: 'Add to cart' }).click();
    await page.getByRole('link', { name: 'Cart' }).click();
    await expect(page.getByRole('heading', { name: 'Your cart' })).toBeVisible();
  });

  test('valid code applies a 10% discount', async ({ page }) => {
    await page.getByLabel('Promo code').fill('SPRING10');
    await page.getByRole('button', { name: 'Apply' }).click();

    await expect(page.getByText('Discount: -$4.20')).toBeVisible();
    await expect(page.getByTestId('order-total')).toHaveText('$37.80');
  });

  test('expired code shows an error and keeps the total', async ({ page }) => {
    await page.getByLabel('Promo code').fill('WINTER5');
    await page.getByRole('button', { name: 'Apply' }).click();

    await expect(page.getByText('This code has expired')).toBeVisible();
    await expect(page.getByTestId('order-total')).toHaveText('$42.00');
  });

  test('applied code survives a reload', async ({ page }) => {
    await page.getByLabel('Promo code').fill('SPRING10');
    await page.getByRole('button', { name: 'Apply' }).click();
    await expect(page.getByTestId('order-total')).toHaveText('$37.80');

    await page.reload();
    await expect(page.getByTestId('order-total')).toHaveText('$37.80');
  });
});
```

Notes:

- `getByTestId('order-total')` is used only because a total has no accessible name in this app. Prefer roles and labels when they exist.
- Each test asserts the exact values from its criterion and nothing else.
- No `waitForTimeout`. Playwright's `expect` retries until the timeout configured in the repo.

## The same intent as Kane CLI objectives

```text
Go to http://localhost:3000/products/trail-mug, add it to the cart, open the cart,
apply the promo code "SPRING10", then verify the discount line shows "-$4.20"
and the order total shows "$37.80"
```

```text
Go to http://localhost:3000/products/trail-mug, add it to the cart, open the cart,
apply the promo code "WINTER5", then verify the message "This code has expired"
is visible and the order total still shows "$42.00"
```

Both formats check the same three facts. Pick the one the repo already uses.
