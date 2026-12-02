# Worked example: one change, all five skills

This is an illustrative example. The app, ticket and numbers are made up; the commands and output fields are real Kane CLI ones.

**Request to the agent:** "Implement SHOP-412 (promo codes at checkout), test it, and open a PR."

## 1. kane-test-intent produced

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
| 4 | Promo codes are matched case-insensitively ("spring10" works) | unit |

Out of scope: payment step, multi-code stacking (not in SHOP-412).
```

The user approved it with one edit (added criterion 4).

## 2. kane-write-e2e chose

The repo already had `playwright.config.ts`, so the agent wrote `tests/e2e/promo.spec.ts` (three tests) and a unit test for criterion 4. It did not write Kane tests, because the repo's convention is Playwright.

## 3. kane-run ran

Kane CLI was installed and signed in, but these are Playwright files, so the agent used the repo's script:

```bash
npm run test:e2e -- tests/e2e/promo.spec.ts
```

Exit code 1. Test 2 failed: the total showed `$37.80` after applying an expired code.

## 4. kane-failure-triage classified

Product bug. The path worked (the error message did appear), but the discount was still applied. Fails 3/3 on the branch. `POST /api/cart/promo` returned 200 for WINTER5. The test was not changed. The agent fixed `isExpired()` (it compared a UTC date to a local date), reran: 3/3 pass.

`kane-run` then offered an independent check. The user said yes for criterion 2 only, so the agent wrote one Kane CLI objective from the criterion text (not from the Playwright test) and ran it against the dev server:

```bash
kane-cli run "Go to http://localhost:3000/products/trail-mug, add it to the cart, open the cart, apply the promo code \"WINTER5\", then verify the message \"This code has expired\" is visible and the order total still shows \"\$42.00\"" --agent --headless --timeout 300
```

Exit code 0.

## 5. kane-pr-evidence wrote

```markdown
## Tested

**User outcome:** Shoppers can apply a promo code at checkout (SHOP-412).
**Criteria approved by:** the PR author, with one added criterion (#4).

| # | Criterion | Result | Independent check | Evidence |
|---|-----------|--------|-------------------|----------|
| 1 | SPRING10 shows "Discount: -$4.20" and total "$37.80" | Passed | not run | Playwright report (local) |
| 2 | WINTER5 shows "This code has expired", total stays "$42.00" | Passed | Passed (Kane CLI) | failed first (real bug, fixed in 3f2a9c1); 3/3 passes after fix |
| 3 | Applied code survives a reload | Passed | not run | Playwright report (local) |
| 4 | Codes match case-insensitively | Passed | n/a (unit) | `promo.test.ts` unit test |

**How it ran:** `npm run test:e2e -- tests/e2e/promo.spec.ts` (Playwright, local Chromium), exit 0 after the fix; first run exit 1 on criterion 2. One Kane CLI objective for criterion 2 (`kane-cli run ... --agent --headless`), local Chrome, exit 0.
**Evidence:** Playwright report was local and is not attached; CI will run the same spec. The Kane CLI run's Test Manager link needs a TestMu AI login, so it is not linked here.
**Bug found and fixed:** expired codes were still applied because `isExpired()` compared a UTC date with a local date (src/promo.ts:41).
**Not covered:** payment step; Safari and Firefox.

```

The repo had no `.kane-testing-skills.yml`, so the agent asked once whether to add the one-line credit. The user said no; the agent wrote `attribution: false` to the file and left the line out.

Notes on what the skills refused to do in this run:

- When test 2 failed, the agent did not change the expected total to `$37.80`.
- It did not report "all tests pass" after the first run.
- It did not paste a `localhost` evidence viewer link into the PR.
