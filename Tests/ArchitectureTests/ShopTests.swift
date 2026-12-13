import XCTest
import CartDomain
import CatalogData
import ShoppingApp

final class ShopTests: XCTestCase {
    private struct Source: CatalogSource {
        let loadProducts: () throws -> [Product]

        func load() throws -> [Product] {
            try loadProducts()
        }
    }

    func testReloadTransitionsAndPreservesCart() throws {
        enum LoadError: Error { case offline }
        let apple = Product(id: "a", name: "Apple", priceCents: 125)
        var outcomes: ArraySlice<Result<[Product], LoadError>> = [
            .success([apple]), .failure(.offline), .success([])
        ]
        var observedStates: [CatalogState] = []
        weak var shopDuringLoad: Shop?
        let shop = Shop(source: Source {
            observedStates.append(try XCTUnwrap(shopDuringLoad).catalogState)
            return try XCTUnwrap(outcomes.popFirst()).get()
        })
        shopDuringLoad = shop

        XCTAssertEqual(shop.catalogState, .idle)
        XCTAssertTrue(shop.cart.lines.isEmpty)
        XCTAssertThrowsError(try shop.add(id: apple.id)) { error in
            XCTAssertEqual(error as? CartError, .unknownProduct)
        }

        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([apple]))
        try shop.add(id: apple.id)
        try shop.add(id: apple.id)
        let originalLines = [CartLine(product: apple, quantity: 2)]
        XCTAssertEqual(shop.cart.lines, originalLines)

        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
        XCTAssertEqual(shop.cart.lines, originalLines)
        XCTAssertThrowsError(try shop.add(id: apple.id)) { error in
            XCTAssertEqual(error as? CartError, .unknownProduct)
        }
        XCTAssertEqual(shop.cart.lines, originalLines)
        try shop.remove(id: apple.id)
        let remainingLines = [CartLine(product: apple, quantity: 1)]
        XCTAssertEqual(shop.cart.lines, remainingLines)

        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([]))
        XCTAssertEqual(shop.cart.lines, remainingLines)
        XCTAssertEqual(observedStates, [.loading, .loading, .loading])
    }

    func testAddUsesFirstMatchingProductAndPropagatesCartErrors() throws {
        let apple = Product(id: "a", name: "Apple", priceCents: 125)
        let duplicate = Product(id: apple.id, name: "Other apple", priceCents: 200)
        let invalid = Product(id: "invalid", name: "Invalid", priceCents: -1)
        let shop = Shop(source: Source { [apple, duplicate, invalid] })
        shop.reload()

        try shop.add(id: apple.id)
        let originalLines = [CartLine(product: apple, quantity: 1)]
        XCTAssertEqual(shop.cart.lines, originalLines)
        XCTAssertThrowsError(try shop.add(id: invalid.id)) { error in
            XCTAssertEqual(error as? CartError, .invalidProduct)
        }
        XCTAssertThrowsError(try shop.add(id: "missing")) { error in
            XCTAssertEqual(error as? CartError, .unknownProduct)
        }
        XCTAssertThrowsError(try shop.remove(id: "missing")) { error in
            XCTAssertEqual(error as? CartError, .unknownProduct)
        }
        XCTAssertEqual(shop.cart.lines, originalLines)
    }
}
