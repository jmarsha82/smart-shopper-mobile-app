//
//  smartShopperTests.swift
//  smartShopperTests
//

//

import XCTest
import CoreData
@testable import smartShopper

class SmartShopperTests: XCTestCase {

    private let decoder = JSONDecoder()

    override func tearDownWithError() throws {
        PersistenceHelper.context.rollback()
    }

    func testConstructGetUrlBuildsOpenFoodFactsProductEndpoint() throws {
        let url = try XCTUnwrap(APIManager.constructGetUrl(barcode: "737628064502"))

        XCTAssertEqual(url.absoluteString, "https://us.openfoodfacts.org/api/v0/product/737628064502.json")
    }

    func testDoubleRatioAndRoundingUtilities() {
        XCTAssertEqual(25.0.getRatio(total: 200.0, roundTo: 1), "12.5")
        XCTAssertEqual(0.0.getRatio(total: 200.0, roundTo: 2), "0")
        XCTAssertEqual(25.0.getRatio(total: 0.0, roundTo: 2), "0")
        XCTAssertEqual(3.14159.roundTo(decimalPlaces: 2), "3.14")
    }

    func testStringCleaningUtilities() {
        XCTAssertEqual("en:milk".removeEn(), "milk")
        XCTAssertEqual("contains: milk.".removePeriod(), "contains: milk")
    }

    func testProductIngredientsRemoveContainsClauseAndTrimValues() throws {
        let product = try decodeProduct(
            ingredients: "Tomatoes, Water, Sugar. Contains: Milk, Soy.",
            allergens: nil,
            allergensFromIngredients: nil
        )

        XCTAssertEqual(product.getIngredients(), ["Tomatoes", "Water", "Sugar"])
    }

    func testProductAllergensPreferApiFieldsAndCleanLanguagePrefixes() throws {
        let product = try decodeProduct(
            ingredients: "Tomatoes, Water.",
            allergens: "en:milk",
            allergensFromIngredients: "en:soy"
        )

        XCTAssertEqual(product.getAllergens(), "milk, soy")
    }

    func testProductAllergensFallbackToContainsTextFromIngredients() throws {
        let product = try decodeProduct(
            ingredients: "Tomatoes, Water. Contains: en:Milk, Soy.",
            allergens: nil,
            allergensFromIngredients: nil
        )

        XCTAssertEqual(product.getAllergens(), "Milk, Soy")
    }

    func testProductAllergensReturnNAWhenNoAllergenDataExists() throws {
        let product = try decodeProduct(
            ingredients: "Tomatoes, Water.",
            allergens: nil,
            allergensFromIngredients: nil
        )

        XCTAssertEqual(product.getAllergens(), ScannerViewController.noIngredientsText)
    }

    func testProductSmallestImageUsesThumbBeforeSmallAndDisplay() throws {
        let product = try decodeProduct(
            ingredients: "Tomatoes",
            allergens: nil,
            allergensFromIngredients: nil,
            selectedImages: """
            "selected_images": {
              "front": {
                "display": { "en": "https://example.com/display.png" },
                "small": { "en": "https://example.com/small.png" },
                "thumb": { "en": "https://example.com/thumb.png" }
              }
            },
            """
        )

        XCTAssertEqual(product.getSmallestImage(), "https://example.com/thumb.png")
    }

    func testCustomList() {

        let customList: CustomList = CustomList(context: PersistenceHelper.context)
        customList.title = "New Title"
        XCTAssertEqual(customList.title, "New Title")
        customList.items = []
        customList.items?.append("Item1")
        customList.items?.append("item2")
        customList.items?.append("item3")

        XCTAssertEqual(customList.items?.count, 3)
        XCTAssertEqual(customList.items![2], "item3")
    }

    func testCustomLists() {
        let customLists: CustomLists = CustomLists(context: PersistenceHelper.context)
        let customList: CustomList = CustomList(context: PersistenceHelper.context)
        customList.title = "Stored List"
        customLists.addToCustomLists(customList)
        XCTAssertEqual(customLists.containsList(title: "Stored List"), true)
    }

    func testFilters() {
        let filters: Filters = Filters(context: PersistenceHelper.context)
        filters.num = 1
        XCTAssertEqual(filters.num, 1)

        let filter: Filter = Filter(context: PersistenceHelper.context)

        filter.name = "name"
        XCTAssertEqual(filter.name, "name")

        let bannedIngredient = BannedIngredient(context: PersistenceHelper.context)
        bannedIngredient.name = "New Ingredient"

        filter.addToBannedIngredients(bannedIngredient)
        XCTAssertEqual(filter.bannedIngredients?.count, 1)

        filter.ofFilters = filters
        XCTAssertFalse(filter.ofFilters == nil)

    }

    func testBannedIngredient() {
        let bannedIngredient = BannedIngredient(context: PersistenceHelper.context)
        bannedIngredient.name = "New Ingredient"

        XCTAssertEqual(bannedIngredient.name, "New Ingredient")

        bannedIngredient.ofFilter = Filter(context: PersistenceHelper.context)

        XCTAssertFalse(bannedIngredient.ofFilter == nil)
    }

    private func decodeProduct(
        ingredients: String,
        allergens: String?,
        allergensFromIngredients: String?,
        selectedImages: String = ""
    ) throws -> Product {
        let optionalFields = [
            jsonField("allergens", allergens),
            jsonField("allergens_from_ingredients", allergensFromIngredients)
        ]
        .compactMap { $0 }
        .joined(separator: ",\n")

        let optionalFieldsWithComma = optionalFields.isEmpty ? "" : "\(optionalFields),"
        let json = """
        {
          "product_name": "Test Food",
          "ingredients_text": "\(ingredients)",
          "serving_size": "1 cup",
          \(optionalFieldsWithComma)
          \(selectedImages)
          "nutriments": {
            "fat": 1.0,
            "sugars": 2.0,
            "proteins": 3.0
          }
        }
        """

        return try decoder.decode(Product.self, from: Data(json.utf8))
    }

    private func jsonField(_ key: String, _ value: String?) -> String? {
        guard let value = value else {
            return nil
        }
        return "\"\(key)\": \"\(value)\""
    }

}
