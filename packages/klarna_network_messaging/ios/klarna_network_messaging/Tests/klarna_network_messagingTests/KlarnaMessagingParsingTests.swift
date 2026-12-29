import UIKit
import XCTest

@testable import klarna_network_messaging

final class KlarnaMessagingParsingTests: XCTestCase {
  func testParseAmountReturnsNilForEmptyOrInvalid() {
    XCTAssertNil(KlarnaMessagingParsing.parseAmount(nil))
    XCTAssertNil(KlarnaMessagingParsing.parseAmount(""))
    XCTAssertNil(KlarnaMessagingParsing.parseAmount("abc"))
    XCTAssertNil(KlarnaMessagingParsing.parseAmount("12.5"))
  }

  func testParseAmountParsesIntegers() {
    XCTAssertEqual(KlarnaMessagingParsing.parseAmount("0"), 0)
    XCTAssertEqual(KlarnaMessagingParsing.parseAmount("19900"), 19900)
  }

  func testResolvePlacementKindDefaultsToAutoSize() {
    XCTAssertEqual(KlarnaMessagingParsing.resolvePlacementKind(nil), .autoSize)
    XCTAssertEqual(KlarnaMessagingParsing.resolvePlacementKind("unknown"), .autoSize)
    XCTAssertEqual(
      KlarnaMessagingParsing.resolvePlacementKind("CreditPromotionAutoSize"), .autoSize)
  }

  func testResolvePlacementKindResolvesBadge() {
    XCTAssertEqual(
      KlarnaMessagingParsing.resolvePlacementKind("CreditPromotionBadge"), .badge)
  }

  func testResolveThemeKindMapsKnownValues() {
    XCTAssertEqual(KlarnaMessagingParsing.resolveThemeKind("light"), .light)
    XCTAssertEqual(KlarnaMessagingParsing.resolveThemeKind("dark"), .dark)
    XCTAssertEqual(KlarnaMessagingParsing.resolveThemeKind("automatic"), .automatic)
  }

  func testResolveThemeKindReturnsNilForUnknownOrEmpty() {
    XCTAssertNil(KlarnaMessagingParsing.resolveThemeKind(nil))
    XCTAssertNil(KlarnaMessagingParsing.resolveThemeKind(""))
    XCTAssertNil(KlarnaMessagingParsing.resolveThemeKind("teal"))
  }

  func testLayoutDirectionMapsToAForcedAttribute() {
    XCTAssertEqual(
      KlarnaMessagingParsing.semanticContentAttribute(forLayoutDirection: "rtl"), .forceRightToLeft)
    XCTAssertEqual(
      KlarnaMessagingParsing.semanticContentAttribute(forLayoutDirection: "ltr"), .forceLeftToRight)
  }

  func testUnknownLayoutDirectionLeavesTheDirectionUnspecified() {
    for value: Any? in [nil, NSNull(), "", "auto", 1] {
      XCTAssertEqual(
        KlarnaMessagingParsing.semanticContentAttribute(forLayoutDirection: value), .unspecified)
    }
  }

  func testTextAlignmentMapsToNativeValues() {
    XCTAssertEqual(KlarnaMessagingPlacementViewWrapper.parseTextAlignment("start"), .leading)
    XCTAssertEqual(KlarnaMessagingPlacementViewWrapper.parseTextAlignment("center"), .center)
    XCTAssertEqual(KlarnaMessagingPlacementViewWrapper.parseTextAlignment("end"), .trailing)
  }

  func testTextAlignmentReturnsNilForUnknown() {
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseTextAlignment(nil))
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseTextAlignment(NSNull()))
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseTextAlignment("left"))
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseTextAlignment(1))
  }

  func testBadgeAlignmentMapsToNativeValues() {
    XCTAssertEqual(KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment("start"), .leading)
    XCTAssertEqual(KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment("end"), .trailing)
    XCTAssertEqual(
      KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment("startOfText"), .leadingOfText)
  }

  func testBadgeAlignmentReturnsNilForUnknown() {
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment(nil))
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment("center"))
    XCTAssertNil(KlarnaMessagingPlacementViewWrapper.parseBadgeAlignment("endOfText"))
  }

  func testParseFontSizeReadsAnyNumber() {
    XCTAssertEqual(KlarnaMessagingParsing.parseFontSize(NSNumber(value: 12.5)), 12.5)
    XCTAssertEqual(KlarnaMessagingParsing.parseFontSize(NSNumber(value: Int32(14))), 14)
    XCTAssertEqual(KlarnaMessagingParsing.parseFontSize(NSNumber(value: 1.0)), 1)
    XCTAssertNil(KlarnaMessagingParsing.parseFontSize(NSNumber(value: true)))
    XCTAssertNil(KlarnaMessagingParsing.parseFontSize(nil))
    XCTAssertNil(KlarnaMessagingParsing.parseFontSize(NSNull()))
    XCTAssertNil(KlarnaMessagingParsing.parseFontSize("14"))
  }

  private func components(_ color: UIColor?) -> [CGFloat]? {
    guard let color else { return nil }
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
    return [r, g, b, a].map { ($0 * 255).rounded() }
  }

  func testParseColorReadsArgbWithAlpha() {
    XCTAssertEqual(
      components(KlarnaMessagingParsing.parseColor(NSNumber(value: Int64(0x80FF_0000)))),
      [255, 0, 0, 128])
    XCTAssertEqual(
      components(KlarnaMessagingParsing.parseColor(NSNumber(value: Int64(0xFFFF_FFFF)))),
      [255, 255, 255, 255])
    XCTAssertEqual(
      components(KlarnaMessagingParsing.parseColor(NSNumber(value: Int32(0x7F1A_2B3C)))),
      [26, 43, 60, 127])
    XCTAssertEqual(
      components(KlarnaMessagingParsing.parseColor(NSNumber(value: Int32(0)))),
      [0, 0, 0, 0])
  }

  func testParseColorReturnsNilForNonIntegers() {
    XCTAssertNil(KlarnaMessagingParsing.parseColor(nil))
    XCTAssertNil(KlarnaMessagingParsing.parseColor(NSNull()))
    XCTAssertNil(KlarnaMessagingParsing.parseColor("#FF0000"))
    XCTAssertNil(KlarnaMessagingParsing.parseColor(NSNumber(value: 1.5)))
    XCTAssertNil(KlarnaMessagingParsing.parseColor(NSNumber(value: true)))
  }

  private func makeFont(_ asset: String?, _ size: Double?) -> UIFont? {
    KlarnaMessagingParsing.makeFont(fontAsset: asset, fontSize: size) { _, _ in nil }
  }

  private func scaled(_ size: CGFloat) -> CGFloat {
    UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: size)).pointSize
  }

  func testMakeFontReturnsNilWhenNoFontIsSet() {
    XCTAssertNil(makeFont(nil, nil))
    XCTAssertNil(makeFont("", nil))
  }

  func testMakeFontUsesTheGivenSizeScaled() {
    XCTAssertEqual(makeFont(nil, 18)?.pointSize, scaled(18))
  }

  func testMakeFontUses14ForInvalidSizes() {
    XCTAssertEqual(makeFont(nil, 0)?.pointSize, scaled(14))
    XCTAssertEqual(makeFont(nil, -3)?.pointSize, scaled(14))
    XCTAssertEqual(makeFont(nil, .nan)?.pointSize, scaled(14))
    XCTAssertEqual(makeFont(nil, .infinity)?.pointSize, scaled(14))
  }

  func testMakeFontFallsBackToTheSystemFontWhenTheAssetFails() {
    let font = makeFont("assets/fonts/missing.ttf", nil)
    XCTAssertEqual(font?.pointSize, scaled(14))
    XCTAssertEqual(font?.familyName, UIFont.systemFont(ofSize: 14).familyName)
  }

  func testMakeFontUsesTheLoadedAssetFont() {
    var requested: (String, CGFloat)?
    let font = KlarnaMessagingParsing.makeFont(fontAsset: "assets/fonts/Brand.ttf", fontSize: 12) {
      asset, size in
      requested = (asset, size)
      return UIFont(name: "Courier", size: size)
    }
    XCTAssertEqual(requested?.0, "assets/fonts/Brand.ttf")
    XCTAssertEqual(requested?.1, 12)
    XCTAssertEqual(font?.familyName, "Courier")
  }
}
