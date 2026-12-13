import XCTest
import CartDomain

final class CartTests: XCTestCase {
    func testRemovalAndReadditionPreserveLineOrder() throws {
        var cart = Cart()
        let apple = Product(id: "a", name: "Apple", priceCents: 125)
        let tea = Product(id: "t", name: "Tea", priceCents: 340)

        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(try cart.subtotalCents(), 0)

        try cart.add(apple)
        try cart.add(tea)
        try cart.add(apple)
        XCTAssertEqual(cart.lines, [
            CartLine(product: apple, quantity: 2),
            CartLine(product: tea, quantity: 1)
        ])
        XCTAssertEqual(try cart.subtotalCents(), 590)

        try cart.remove(id: apple.id)
        XCTAssertEqual(cart.lines.first, CartLine(product: apple, quantity: 1))
        try cart.remove(id: apple.id)
        XCTAssertEqual(cart.lines, [CartLine(product: tea, quantity: 1)])

        try cart.add(apple)
        XCTAssertEqual(cart.lines, [
            CartLine(product: tea, quantity: 1),
            CartLine(product: apple, quantity: 1)
        ])
    }

    func testRejectedChangesPreserveCart() throws {
        var cart = Cart()
        let freeProduct = Product(id: "free", name: " ", priceCents: 0)
        try cart.add(freeProduct)
        let originalLines = [CartLine(product: freeProduct, quantity: 1)]
        XCTAssertEqual(cart.lines, originalLines)
        XCTAssertEqual(try cart.subtotalCents(), 0)

        let invalidProducts = [
            Product(id: "", name: "Apple", priceCents: 125),
            Product(id: "a", name: "", priceCents: 125),
            Product(id: "a", name: "Apple", priceCents: -1),
            Product(id: freeProduct.id, name: "Renamed", priceCents: 0),
            Product(id: freeProduct.id, name: freeProduct.name, priceCents: 1)
        ]
        for product in invalidProducts {
            XCTAssertThrowsError(try cart.add(product)) { error in
                XCTAssertEqual(error as? CartError, .invalidProduct)
            }
            XCTAssertEqual(cart.lines, originalLines)
        }

        XCTAssertThrowsError(try cart.remove(id: "missing")) { error in
            XCTAssertEqual(error as? CartError, .unknownProduct)
        }
        XCTAssertEqual(cart.lines, originalLines)
    }

    func testSubtotalThrowsOnMultiplicationOverflow() throws {
        var cart = Cart()
        let product = Product(id: "max", name: "Max", priceCents: Int.max)
        try cart.add(product)
        try cart.add(product)

        XCTAssertThrowsError(try cart.subtotalCents()) { error in
            XCTAssertEqual(error as? CartError, .overflow)
        }
    }

    func testSubtotalThrowsOnAdditionOverflow() throws {
        var cart = Cart()
        try cart.add(Product(id: "max", name: "Max", priceCents: Int.max))
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
        try cart.add(Product(id: "extra", name: "Extra", priceCents: 1))

        XCTAssertThrowsError(try cart.subtotalCents()) { error in
            XCTAssertEqual(error as? CartError, .overflow)
        }
    }
}
