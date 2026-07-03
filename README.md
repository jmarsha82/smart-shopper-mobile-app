# Smart Shopper Mobile App

Smart Shopper is an iOS class project for scanning packaged food barcodes, looking up nutrition data from Open Food Facts, and helping shoppers decide whether a product matches their dietary filters. The app stores user data locally with Core Data, so grocery lists, scan history, ingredient history, and custom filters stay on the device instead of requiring an account or remote user database.

The repository is a UIKit storyboard app written in Swift. It uses CocoaPods for barcode scanning, table helpers, charting, and SwiftLint.

![Food scan result](img/app/pregoFoodScann.png)

## What This App Does

Smart Shopper is built around a simple grocery-store workflow:

- Scan a food barcode with the camera.
- Fetch product information from the Open Food Facts API.
- Show the product name, ingredients, allergens, nutrition values, and product image when available.
- Save scanned foods locally so a user can revisit previous products.
- Let users build custom grocery lists from scanned products.
- Let users create ingredient filters for allergies, dietary restrictions, sugar limits, and other personal shopping rules.
- Let users add ingredients to filters from scan results or ingredient history.
- Highlight banned ingredients when a scanned product includes something the user wants to avoid.

The original README and screenshots indicate this was a school assignment, specifically a final mobile app review. That context is preserved here because it explains the demo data, project structure, and design notes.

## Screenshots

| Product scanning | Scan history |
| --- | --- |
| ![Prego product scan](img/app/pregoFoodScann.png) | ![Scan history dark mode](img/app/scanHistoryDarkMode.png) |

| Grocery list flow | Ingredient filters |
| --- | --- |
| ![Adding scanned food to a custom list](img/app/addingToCusomList(LightMode).png) | ![Adding ingredient to a filter](img/app/ingredientHistoryBanningIngredient.png) |

| Custom filter alert | Accessibility review |
| --- | --- |
| ![Custom alert to add a filter](img/app/customAlertToAddTOFilter.png) | ![Accessibility notes](img/accessibility.png) |

## Repository Layout

```text
smartShopper/
  APIManager.swift                         Open Food Facts API client
  Utils.swift                              String and numeric helpers
  AppDelegate.swift / SceneDelegate.swift  UIKit app lifecycle
  Models/                                  Codable API response models
  Persistence/                             Core Data stack and entities
  UI/                                      Storyboards, controllers, cells, alerts, UI helpers

smartShopperTests/                         XCTest unit tests
smartShopperUITests/                       XCUITest launch/UI smoke tests
img/                                      README and app screenshots
Pods/                                     Checked-in CocoaPods dependencies
.github/workflows/ci.yml                  GitHub Actions CI and code scanning
.github/dependabot.yml                    Dependabot updates for GitHub Actions
SECURITY.md                               Vulnerability reporting policy
```

## Main App Components

`APIManager` builds Open Food Facts product URLs and performs barcode lookups against `https://us.openfoodfacts.org/api/v0/product/<barcode>.json`.

`Product` and `APIResult` decode API responses. `Product` also contains display helpers for ingredients, allergens, and the smallest available product image.

`PersistenceHelper` owns the Core Data container and convenience fetch/save methods for custom lists, filters, and scanned foods.

`ScannerViewController` is the main scan-history screen. It starts barcode scanning, calls `APIManager`, persists scanned foods, and navigates to product results.

`ScannerResultsViewController`, ingredient-history controllers, and custom-list controllers present the shopping workflows.

## Dependencies

The app uses CocoaPods. Open and build the workspace, not the project file:

```bash
open smartShopper.xcworkspace
```

Pods used by the app:

- `BarcodeScanner` for camera barcode scanning.
- `TableKit` for table-view structure.
- `SwiftLint` for Swift style checks.
- `PieCharts` for chart UI.

## Required Local Setup

1. Install Xcode on macOS.
2. Install CocoaPods if needed:

```bash
sudo gem install cocoapods
```

3. Install or refresh pods:

```bash
pod install
```

4. Open the workspace:

```bash
open smartShopper.xcworkspace
```

## Build Commands

Build the app for an iOS Simulator:

```bash
xcodebuild build \
  -workspace smartShopper.xcworkspace \
  -scheme smartShopper \
  -sdk iphonesimulator \
  CODE_SIGNING_ALLOWED=NO
```

Build from Xcode:

1. Open `smartShopper.xcworkspace`.
2. Select the `smartShopper` scheme.
3. Select an iPhone or iPad simulator.
4. Press `Cmd+B`.

## Launch Commands

Launch from Xcode:

1. Open `smartShopper.xcworkspace`.
2. Select the `smartShopper` scheme.
3. Select a simulator or a physical iPhone.
4. Press `Cmd+R`.

Launch from the command line by building and running tests on a simulator:

```bash
xcodebuild test \
  -workspace smartShopper.xcworkspace \
  -scheme smartShopper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:smartShopperTests
```

Barcode scanning requires a camera, so real scanning is best tested on a physical iPhone. The repository also contains demo data paths in the scanner controller for classroom review.

## Unit Tests

The unit tests live in `smartShopperTests/smartShopperTests.swift`.

Current unit coverage focuses on behavior that can run without network access or a physical camera:

- Open Food Facts barcode URL construction.
- Numeric percentage and rounding utilities.
- String cleanup helpers.
- Product ingredient parsing.
- Product allergen parsing, including API-provided allergen fields and `Contains:` fallback text.
- Product image selection priority.
- Core Data custom-list and filter relationships.

Run unit tests locally:

```bash
xcodebuild test \
  -workspace smartShopper.xcworkspace \
  -scheme smartShopper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:smartShopperTests \
  -enableCodeCoverage YES \
  -resultBundlePath TestResults.xcresult
```

View coverage after the test run:

```bash
xcrun xccov view --report TestResults.xcresult
```

The UI tests live in `smartShopperUITests/smartShopperUITests.swift`. They are smoke tests for app launch and selected controls. The CI workflow currently runs the unit test target because it is more stable for pull requests and does not require camera permissions.

## Code Improvements Made

The allergen parsing helper in `Product.getAllergens()` was corrected. It now:

- Cleans `en:` language prefixes.
- Combines `allergens` and `allergens_from_ingredients` with a readable separator.
- Falls back to the `Contains:` section in the ingredient text.
- Handles `Contains:` case-insensitively.
- Returns `N/A` when no allergen data exists.

The placeholder XCTest methods were replaced with behavior-focused unit tests. The UI smoke tests now launch the app before asserting app state or controls.

The `.gitignore` file no longer ignores `smartShopper.xcodeproj/project.pbxproj`. This file is required for Xcode and GitHub Actions to build the workspace. The current checkout does not include that file, so it should be restored from the original Xcode project and committed.

## GitHub Actions Pipeline

The CI workflow is defined in `.github/workflows/ci.yml`.

It runs on:

- Pushes to `main`.
- Pushes to `dev`.
- Pull requests targeting `main`.
- Pull requests targeting `dev`.
- Manual `workflow_dispatch` runs.

### Unit Tests

The `Unit Tests` job runs on `macos-latest` because this is an iOS app. It:

- Checks out the repository.
- Verifies that `smartShopper.xcodeproj/project.pbxproj` exists.
- Shows the Xcode version.
- Runs `pod install`.
- Selects an available iPhone simulator.
- Runs the `smartShopperTests` target with code coverage enabled.
- Uploads the `.xcresult` bundle and `coverage.txt` as workflow artifacts.

### Code Scanning: Quality

The `Code Scanning / Quality` job runs SwiftLint. It uses the checked-in CocoaPods SwiftLint binary when available, falls back to an installed `swiftlint`, and installs SwiftLint with Homebrew as a final fallback.

### Code Scanning: Security

The `Code Scanning / Security` job runs GitHub CodeQL for Swift with `security-extended` and `security-and-quality` queries. GitHub documents Swift as a supported CodeQL language, and CodeQL results appear as code scanning alerts when code scanning is available for the repository.

The `Code Scanning / Security / Dependency Review` job runs on pull requests and uses GitHub's dependency review action. It fails pull requests that introduce vulnerable dependencies at `moderate` severity or higher.

### Dependency Automation

Dependabot is configured in `.github/dependabot.yml` for GitHub Actions updates. CocoaPods version updates are not configured because GitHub's Dependabot package-ecosystem list does not currently expose a CocoaPods ecosystem entry in the documented `dependabot.yml` options. CocoaPods dependencies should still be reviewed manually through `Podfile` and `Podfile.lock`.

## GitHub Security Settings To Enable

For best results in GitHub, enable these repository settings:

- Dependency graph.
- Dependabot alerts.
- Dependabot security updates.
- Code scanning.
- Secret scanning and push protection if the repository plan supports them.
- Private vulnerability reporting/security advisories.

Public repositories on GitHub.com can use CodeQL code scanning. Private repositories may require GitHub Code Security or GitHub Advanced Security depending on the account and organization settings.

## Known Repository Issue

`smartShopper.xcodeproj/project.pbxproj` is missing from this checkout. The workflow now fails early with a clear message when that happens, but the file must be restored and committed before Xcode or GitHub Actions can build the app from a fresh clone.

This is not optional project clutter. It is the main Xcode project definition that tells Xcode which source files, targets, build phases, schemes, resources, and test bundles belong to the app.

## API

Product data comes from Open Food Facts:

- API/data site: https://world.openfoodfacts.org/data
- Product endpoint shape: `https://us.openfoodfacts.org/api/v0/product/<barcode>.json`

## Original Class Project Notes

This app was built as a group mobile-app assignment. The original project emphasized:

- No required user accounts.
- Local-only user data through Core Data.
- Accessibility and color-aware UI choices.
- Consistent navigation through pushed view controllers.
- Minimal data entry for shoppers.
- Landscape and portrait support on iPhone and iPad.
- Smooth UI work by using background queues for API and image work.

The repo also includes original communication/mockup references:

- Trello board: https://trello.com/b/twaSIpBf/mobile-app
- NinjaMock workspace: https://ninjamock.com/Designer/Workplace/143346418/Page1

## Acknowledgements

- Open Food Facts for the product database.
- BarcodeScanner for barcode capture.
- TableKit for table helpers.
- SwiftLint for style checks.
- PieCharts for chart UI.
