# Modular shopping cart implementation plan

## Milestone 1 — Module boundaries (3 points)

1. Keep product and cart rules in `CartDomain`, catalog loading in `CatalogData`, and presentation state in `ShoppingApp`.
2. Add the two missing dependencies in `Package.swift`. Keep the supplied `ArchitectureTests` target and its dependencies.

**Acceptance criteria**

- `swift package dump-package` shows exactly these direct dependencies. `CartDomain` has none, `CatalogData` depends on `CartDomain`, and `ShoppingApp` depends on both.
- `ArchitectureTests` can import and use all three modules.

## Milestone 2 — Cart rules (3 points)

1. Keep `Product` immutable, equatable, and Codable. Store cart lines in first-addition order and look them up by product ID.
2. Validate each change before updating the cart. Use checked arithmetic for quantity increments, line totals, and the subtotal.

**Acceptance criteria**

- A new cart is empty. Adding Apple at 125 cents, Tea at 340 cents, then Apple again gives two lines in that order and a subtotal of 590 cents. Removing Apple twice drops its line. Adding it again places it after Tea with quantity one.
- An empty ID, empty name, negative price, or matching ID with different product details throws `CartError.invalidProduct`. A whitespace-only name and a zero price are valid.
- Removing an unknown ID throws `.unknownProduct`. Quantity or subtotal overflow throws `.overflow`. Every failed operation preserves the cart.

## Milestone 3 — Catalog sources (2 points)

1. Decode a top-level product array with `JSONDecoder` in both sources. Use the supplied bytes for `LocalCatalog` and the injected fetch closure for `RemoteCatalog`.

**Acceptance criteria**

- Both sources decode `id`, `name`, and `priceCents` in array order and propagate decoding errors. A decodable product with a negative price passes through to the caller.
- Two remote loads call the closure twice, once per load. If the closure throws, that load propagates the transport error immediately.

## Milestone 4 — Shop state (3 points)

1. Retain the injected `CatalogSource`. On each synchronous reload, set `.loading` before calling the source once, then store the result.
2. Resolve additions against the current loaded catalog. Delegate additions and removals to `Cart`.

**Acceptance criteria**

- The shop starts in `.idle` with an empty cart. The source can observe `.loading` during its call. Success replaces the previous state with `.loaded(products)`, including `.loaded([])`. Failure sets `.failed`. Every reload preserves the cart.
- Adding a duplicate catalog ID selects the first matching product. A missing ID or an add in `.idle`, `.loading`, or `.failed` throws `.unknownProduct`.
- Removal works in every catalog state. Cart errors reach the caller and preserve the existing lines and quantities.

## Milestone 5 — Repository evidence (1 point)

1. Complete the root plan and worklog. Record actual agent use, decisions, and verification results in `AGENT_WORKLOG.md`.

**Acceptance criteria**

- `README.md`, `PLAN.md`, and `AGENT_WORKLOG.md` each exist at the package root and contain at least one byte.

## Milestone 6 — Discount strategy (optional bonus, 4 points)

1. In `checkoutTotal(cart:strategy:)`, compute the subtotal, ask the injected strategy for its discount once, then validate and subtract the discount.

**Acceptance criteria**

- For a 250-cent subtotal, the strategy receives 250. Discounts of 0, 50, and 250 cents yield totals of 250, 200, and 0 cents, respectively.
- A negative discount or one above the subtotal throws `CheckoutError.invalidDiscount`. Subtotal overflow propagates before the strategy is called.

## Verification plan

1. Run `swift package dump-package` and compare the direct dependencies with Milestone 1.
2. Extend `ArchitectureTests` with the cart sequence above. Compare cart lines before and after rejected changes. Use `Int.max` prices to test both multiplication and addition overflow.
3. Use offline JSON fixtures and counting test doubles. Check malformed data, transport errors, fetch counts, and the state seen inside a reload. Load a product, add it, trigger a failed reload, then remove it to verify cart independence. For the bonus, record the strategy's input and call count.
4. Run `swift test` locally and on a clean macOS CI runner. On macOS, run `swift run ShopDemo`, reload the catalog, and check the Apple and Tea sequence against the expected subtotal and line order.
5. Check the three root documents and record the actual verification results in the worklog.
