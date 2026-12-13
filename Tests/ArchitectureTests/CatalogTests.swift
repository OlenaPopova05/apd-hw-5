import Foundation
import XCTest
import CartDomain
import CatalogData

final class CatalogTests: XCTestCase {
    private let catalogData = Data("""
        [{"id":"tea","name":"Tea","priceCents":340},
         {"id":"apple","name":"Apple","priceCents":-1}]
        """.utf8)

    private let products = [
        Product(id: "tea", name: "Tea", priceCents: 340),
        Product(id: "apple", name: "Apple", priceCents: -1)
    ]

    func testLocalCatalogDecodesProductsInOrder() throws {
        let source = LocalCatalog(data: catalogData)
        XCTAssertEqual(try source.load(), products)
    }

    func testLocalCatalogPropagatesDecodingErrors() {
        let source = LocalCatalog(data: Data("{".utf8))
        XCTAssertThrowsError(try source.load()) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }

    func testRemoteCatalogFetchesOncePerLoad() throws {
        var fetchCount = 0
        let source = RemoteCatalog {
            fetchCount += 1
            return fetchCount == 1 ? self.catalogData : Data("[]".utf8)
        }

        XCTAssertEqual(fetchCount, 0)
        XCTAssertEqual(try source.load(), products)
        XCTAssertEqual(fetchCount, 1)
        XCTAssertEqual(try source.load(), [])
        XCTAssertEqual(fetchCount, 2)
    }

    func testRemoteCatalogPropagatesFetchErrors() {
        enum FetchError: Error { case offline }
        var fetchCount = 0
        let source = RemoteCatalog {
            fetchCount += 1
            throw FetchError.offline
        }

        XCTAssertThrowsError(try source.load()) { error in
            XCTAssertEqual(error as? FetchError, .offline)
        }
        XCTAssertEqual(fetchCount, 1)
    }

    func testRemoteCatalogPropagatesDecodingErrors() {
        var fetchCount = 0
        let source = RemoteCatalog {
            fetchCount += 1
            return Data("{}".utf8)
        }

        XCTAssertThrowsError(try source.load()) { error in
            XCTAssertTrue(error is DecodingError)
        }
        XCTAssertEqual(fetchCount, 1)
    }
}
