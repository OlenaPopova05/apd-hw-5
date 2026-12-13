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
