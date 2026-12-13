import XCTest
import CartDomain

final class CheckoutTests: XCTestCase {
    private final class RecordingStrategy: DiscountStrategy {
        let discount: Int
        private(set) var subtotals: [Int] = []

        init(discount: Int) {
            self.discount = discount
        }

        func discountCents(for subtotalCents: Int) -> Int {
            subtotals.append(subtotalCents)
            return discount
        }
    }

    func testValidDiscountsUseSubtotalOnce() throws {
        var cart = Cart()
        let apple = Product(id: "a", name: "Apple", priceCents: 125)
        try cart.add(apple)
        try cart.add(apple)

        for (discount, expectedTotal) in [(0, 250), (50, 200), (250, 0)] {
            let strategy = RecordingStrategy(discount: discount)
            XCTAssertEqual(try checkoutTotal(cart: cart, strategy: strategy), expectedTotal)
            XCTAssertEqual(strategy.subtotals, [250])
        }
    }

    func testRejectsDiscountsOutsideSubtotalRange() throws {
        var cart = Cart()
        try cart.add(Product(id: "a", name: "Apple", priceCents: 250))

        for discount in [-1, 251] {
            let strategy = RecordingStrategy(discount: discount)
            XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) { error in
                XCTAssertEqual(error as? CheckoutError, .invalidDiscount)
            }
            XCTAssertEqual(strategy.subtotals, [250])
        }
    }

    func testSubtotalOverflowSkipsStrategy() throws {
        var cart = Cart()
        let product = Product(id: "max", name: "Max", priceCents: Int.max)
        try cart.add(product)
        try cart.add(product)
        let strategy = RecordingStrategy(discount: 0)

        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) { error in
            XCTAssertEqual(error as? CartError, .overflow)
        }
        XCTAssertTrue(strategy.subtotals.isEmpty)
    }
}
