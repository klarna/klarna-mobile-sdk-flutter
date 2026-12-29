import KlarnaCore
import KlarnaNetworkMessaging
import UIKit
import XCTest

@testable import klarna_network_messaging

final class KlarnaMessagingPlacementViewTests: XCTestCase {
  private typealias Wrapper = KlarnaMessagingPlacementViewWrapper
  private typealias Props = KlarnaMessagingPlacementViewWrapper.Props

  private let styledParams: [String: Any] = [
    "instanceId": "instance-1",
    "placementType": "CreditPromotionAutoSize",
    "theme": "dark",
    "amount": "1000",
    "currency": "EUR",
    "textAlignment": "center",
    "badgeAlignment": "startOfText",
    "fontAsset": "assets/fonts/Brand.ttf",
    "fontSize": 18.0,
    "textColor": NSNumber(value: Int64(0xFF11_2233)),
    "layoutDirection": "rtl",
  ]

  private let noFont: (String, CGFloat) -> UIFont? = { _, _ in nil }

  func testPropsReadsEveryField() {
    let props = Props(styledParams)

    XCTAssertEqual(props.instanceId, "instance-1")
    XCTAssertEqual(props.placementType, "CreditPromotionAutoSize")
    XCTAssertEqual(props.theme, "dark")
    XCTAssertEqual(props.amount, "1000")
    XCTAssertEqual(props.currency, "EUR")
    XCTAssertEqual(props.textAlignment, "center")
    XCTAssertEqual(props.badgeAlignment, "startOfText")
    XCTAssertEqual(props.fontAsset, "assets/fonts/Brand.ttf")
    XCTAssertEqual(props.fontSize, 18)
    XCTAssertNotNil(KlarnaMessagingParsing.parseColor(props.textColor))
    XCTAssertEqual(props.layoutDirection, "rtl")
  }

  func testPropsTreatsNullStyleValuesAsUnset() {
    var params = styledParams
    for key in ["textAlignment", "badgeAlignment", "fontAsset", "fontSize", "textColor"] {
      params[key] = NSNull()
    }

    let props = Props(params)

    XCTAssertNil(props.textAlignment)
    XCTAssertNil(props.badgeAlignment)
    XCTAssertNil(props.fontAsset)
    XCTAssertNil(props.fontSize)
    XCTAssertNil(KlarnaMessagingParsing.parseColor(props.textColor))
  }

  func testMergingKeepsEveryFieldWhenKeysAreMissing() {
    let merged = Props(styledParams).merging([:])

    XCTAssertEqual(merged.instanceId, "instance-1")
    XCTAssertEqual(merged.amount, "1000")
    XCTAssertEqual(merged.textAlignment, "center")
    XCTAssertEqual(merged.badgeAlignment, "startOfText")
    XCTAssertEqual(merged.fontAsset, "assets/fonts/Brand.ttf")
    XCTAssertEqual(merged.fontSize, 18)
    XCTAssertNotNil(KlarnaMessagingParsing.parseColor(merged.textColor))
    XCTAssertEqual(merged.layoutDirection, "rtl")
  }

  func testMergingReplacesChangedFields() {
    let merged = Props(styledParams).merging([
      "instanceId": "instance-2",
      "placementType": "CreditPromotionBadge",
      "theme": "light",
      "amount": "2000",
      "currency": "USD",
      "textAlignment": "end",
      "badgeAlignment": "start",
      "fontAsset": "assets/fonts/Other.ttf",
      "fontSize": 12,
      "textColor": NSNumber(value: Int32(0x0000_00FF)),
      "layoutDirection": "ltr",
    ])

    XCTAssertEqual(merged.instanceId, "instance-2")
    XCTAssertEqual(merged.layoutDirection, "ltr")
    XCTAssertEqual(merged.placementType, "CreditPromotionBadge")
    XCTAssertEqual(merged.theme, "light")
    XCTAssertEqual(merged.amount, "2000")
    XCTAssertEqual(merged.currency, "USD")
    XCTAssertEqual(merged.textAlignment, "end")
    XCTAssertEqual(merged.badgeAlignment, "start")
    XCTAssertEqual(merged.fontAsset, "assets/fonts/Other.ttf")
    XCTAssertEqual(merged.fontSize, 12)
    XCTAssertEqual(
      KlarnaMessagingParsing.parseColor(merged.textColor),
      KlarnaMessagingParsing.parseColor(NSNumber(value: Int32(0x0000_00FF))))
  }

  func testMergingClearsStyleFieldsSentAsNull() {
    let merged = Props(styledParams).merging([
      "textAlignment": NSNull(),
      "badgeAlignment": NSNull(),
      "fontAsset": NSNull(),
      "fontSize": NSNull(),
      "textColor": NSNull(),
    ])

    XCTAssertNil(merged.textAlignment)
    XCTAssertNil(merged.badgeAlignment)
    XCTAssertNil(merged.fontAsset)
    XCTAssertNil(merged.fontSize)
    XCTAssertNil(KlarnaMessagingParsing.parseColor(merged.textColor))
    XCTAssertNil(Wrapper.makeStyle(props: merged, loadFont: noFont))
  }

  func testMergingIgnoresNullForPlacementFields() {
    let merged = Props(styledParams).merging([
      "instanceId": NSNull(),
      "amount": NSNull(),
      "currency": NSNull(),
    ])

    XCTAssertEqual(merged.instanceId, "instance-1")
    XCTAssertEqual(merged.amount, "1000")
    XCTAssertEqual(merged.currency, "EUR")
  }

  func testForceLayoutDirectionReachesEveryNestedView() {
    let root = UIView()
    let child = UIView()
    let grandchild = UIStackView()
    child.addSubview(grandchild)
    root.addSubview(child)

    Wrapper.forceLayoutDirection(.forceRightToLeft, on: root)

    for view in [root, child, grandchild] {
      XCTAssertEqual(view.semanticContentAttribute, .forceRightToLeft)
      XCTAssertEqual(view.effectiveUserInterfaceLayoutDirection, .rightToLeft)
    }

    Wrapper.forceLayoutDirection(.forceLeftToRight, on: root)

    for view in [root, child, grandchild] {
      XCTAssertEqual(view.effectiveUserInterfaceLayoutDirection, .leftToRight)
    }
  }

  func testMakeStyleIsNilWhenNoStyleFieldIsSet() {
    var fontRequested = false
    let props = Props(["instanceId": "instance-1", "amount": "1000", "currency": "EUR"])

    let style = Wrapper.makeStyle(props: props) { _, _ in
      fontRequested = true
      return nil
    }

    XCTAssertNil(style)
    XCTAssertFalse(fontRequested)
  }

  func testMakeStyleMapsEveryField() {
    var requested: (String, CGFloat)?

    let style = Wrapper.makeStyle(props: Props(styledParams)) { asset, size in
      requested = (asset, size)
      return UIFont(name: "Courier", size: size)
    }

    XCTAssertEqual(style?.textAlignment, .center)
    XCTAssertEqual(style?.badgeAlignment, .leadingOfText)
    XCTAssertEqual(style?.font?.familyName, "Courier")
    XCTAssertEqual(style?.textColor, KlarnaMessagingParsing.parseColor(styledParams["textColor"]))
    XCTAssertEqual(requested?.0, "assets/fonts/Brand.ttf")
    XCTAssertEqual(requested?.1, 18)
  }

  func testMakeStyleKeepsAnAlignmentOnlyStyleWithoutAFont() {
    let style = Wrapper.makeStyle(props: Props(["textAlignment": "end"]), loadFont: noFont)

    XCTAssertEqual(style?.textAlignment, .trailing)
    XCTAssertNil(style?.badgeAlignment)
    XCTAssertNil(style?.font)
    XCTAssertNil(style?.textColor)
  }

  func testMakeStyleIsNilWhenOnlyUnknownAlignmentsAreSet() {
    let props = Props(["textAlignment": "left", "badgeAlignment": "endOfText"])

    XCTAssertNil(Wrapper.makeStyle(props: props, loadFont: noFont))
  }

  func testParseThemeMapsKnownValues() {
    XCTAssertEqual(Wrapper.parseTheme("light"), .light)
    XCTAssertEqual(Wrapper.parseTheme("dark"), .dark)
    XCTAssertEqual(Wrapper.parseTheme("automatic"), .automatic)
  }

  func testParseThemeReturnsNilForUnknownOrEmpty() {
    XCTAssertNil(Wrapper.parseTheme(""))
    XCTAssertNil(Wrapper.parseTheme("sepia"))
  }

  func testMakeConfigurationBuildsABadgeWithEveryField() {
    let style = KlarnaMessagingPlacementStyle(textAlignment: .trailing)

    let configuration = Wrapper.makeConfiguration(
      placementType: "CreditPromotionBadge", theme: .dark, amount: 4999, currency: "USD",
      style: style)

    XCTAssertEqual(
      configuration,
      .creditPromotionBadge(amount: 4999, currency: "USD", theme: .dark, style: style))
  }

  func testMakeConfigurationDefaultsToAutoSize() {
    for placementType in ["CreditPromotionAutoSize", "", "unknown"] {
      let configuration = Wrapper.makeConfiguration(
        placementType: placementType, theme: nil, amount: 1000, currency: "EUR")

      XCTAssertEqual(
        configuration,
        .creditPromotionAutoSize(amount: 1000, currency: "EUR", theme: nil, style: nil),
        placementType)
    }
  }
}
