# Things this skill never does to make a test pass

Each of these turns a real signal into a false green. If one is the only way to pass, the test is reporting something true.

- Change an expected value to match what the app now shows, without a human approving a new criterion.
- Delete or comment out an assertion.
- Replace a specific assertion with a weaker one (`toHaveText('$42.00')` to `toBeVisible()`; "verify the total is $42.00" to "verify a total is shown").
- Add `waitForTimeout`, `sleep`, `cy.wait(<ms>)`, or raise timeouts as the fix.
- Add retries (`retries: 2`, `--retries`) to hide intermittent failures.
- Mark the test `skip`, `fixme`, `only`, or move it to a quarantine folder without the user's explicit yes.
- Catch and swallow errors inside the test.
- Mock the exact thing the criterion is about.
- Rerun until green and report only the green run.

If the user explicitly asks for one of these, do it, and record in the PR's "Not covered" line what the test no longer proves.
