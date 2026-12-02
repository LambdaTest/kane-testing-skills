# Altitude: good and bad criteria side by side

"Altitude" means how far above the code a criterion sits. Too low and the test breaks on every refactor. Too high and it proves nothing. Aim for what a user or calling system can observe.

| Too low (implementation) | Right altitude (outcome) | Too high (vague) |
|---|---|---|
| `#promo-input` exists and `#apply-btn` is clickable | Entering SPRING10 and applying it shows "Discount: -$4.20" and total "$37.80" | Discount feature works |
| `fetchOrders()` returns an array | The Orders page lists the order placed in the previous step, newest first, with status "Processing" | Orders page loads correctly |
| Redux state `auth.user` is set | After signing in, the header shows the user's first name and a "Sign out" link | Login works |
| The `<div class="toast">` appears | After saving, the message "Profile saved" is visible and reloading the page keeps the new display name | Saving shows feedback |
| API returns 200 | `POST /api/invoices` with a valid body returns 201 and the response `id` can be fetched with `GET /api/invoices/{id}` | API is fine |

## Failure paths worth one criterion each

- Wrong input: expired code, wrong password, malformed email.
- Empty state: no orders yet, empty search result.
- Permission: a viewer cannot see the "Delete" action.
- Limits: the 11th item when the cap is 10.

## Things that must not flip the verdict

Unless the ticket is about them, leave these out of criteria entirely:

- Element ids, class names, DOM structure, XPath.
- Position on the page, colours, fonts.
- Marketing copy and banners that change weekly.
- Consent or cookie popups (handle them as an optional step, never as a pass condition).

## Bug reports

For a bug, the first criterion is the bug's reproduction stated as the expected behaviour: "Submitting the form twice creates one order, not two". A test for it should fail on the base branch and pass on the fix branch. If you can, run it on both and say so in the PR.
