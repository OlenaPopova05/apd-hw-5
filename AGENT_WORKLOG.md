# Agent worklog

## Milestone 1 — Module boundaries

- I asked Codex to draft a short English plan from the HW5 rubric, then implement the first milestone. Codex wrote `PLAN.md` with an implementation approach, acceptance criteria, and a verification plan.
- Codex updated `Package.swift` so `CatalogData` depends on `CartDomain` and `ShoppingApp` depends on both. `CartDomain` has no target dependencies.
- `swift package dump-package` confirmed the direct dependencies. `swift test` built all three modules and ran `ArchitectureTests`. Both starter tests failed at this stage because the cart and shop methods were still stubs.
- I reviewed and approved the plan and all changes for Milestone 1.

## Milestone 2 — Cart rules

- I asked Codex to implement the next milestone. Codex stored cart lines in first-addition order, validated products before updating the cart, and used checked arithmetic for quantity increases and subtotals.
- Codex added four XCTest cases covering removal and re-addition, rejected operations preserving cart state, and multiplication and addition overflow.
- `swift test` passed all five cart tests, including the starter test. The shop test still failed because `Shop.reload()` left the catalog state at `.idle`. That behavior is covered by Milestone 4.
- I reviewed and approved all code and tests for Milestone 2.

## Milestone 3 — Catalog sources

- I asked Codex to implement the catalog sources. Codex used `JSONDecoder` in `LocalCatalog` and reused the same decoding path in `RemoteCatalog` after one call to the injected fetch closure per load.
- Codex added five offline XCTest cases covering product order, decoding without cart validation, fetch counts, and propagation of fetch and decoding errors.
- `swift test` passed all five catalog tests and all five cart tests. The starter shop test still failed because `Shop.reload()` is scheduled for Milestone 4.
- I reviewed and approved all code and tests for Milestone 3.

## Milestone 4 — Shop state

- I asked Codex to implement the presentation state. Codex made `Shop.reload()` set `.loading` before calling the injected source once, then set `.loaded` or `.failed`.
- Codex made `Shop.add(id:)` use the first matching product in the loaded catalog and delegate to `Cart`. Removal delegates to `Cart` in every state.
- Codex added two XCTest cases covering state transitions, cart preservation through reloads, duplicate catalog IDs, and cart errors. The local `swift test` run passed all 13 tests.
- I reviewed and approved all code and tests for Milestone 4.

## Milestone 5 — Discount strategy (bonus)

- I asked Codex to implement the bonus checkout behavior. Codex reused the cart subtotal, passed it to the injected strategy once, and accepted discounts from zero through the full subtotal.
- Codex added three XCTest cases covering valid and invalid discounts, the subtotal passed to the strategy, and overflow before the strategy runs.
- The local `swift test` run passed all 16 tests.
- I reviewed and approved all code and tests for Milestone 5.
