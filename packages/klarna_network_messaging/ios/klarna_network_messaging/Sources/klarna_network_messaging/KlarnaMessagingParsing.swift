import Foundation
import UIKit

enum MessagingPlacementKind: String {
  case autoSize = "CreditPromotionAutoSize"
  case badge = "CreditPromotionBadge"

  init(wire: String?) {
    self = MessagingPlacementKind(rawValue: wire ?? "") ?? .autoSize
  }
}

enum MessagingThemeKind: String {
  case light
  case dark
  case automatic

  init?(wire: String?) {
    guard let wire, let value = MessagingThemeKind(rawValue: wire) else { return nil }
    self = value
  }
}

enum MessagingTextAlignmentKind: String {
  case start
  case center
  case end

  init?(wire: Any?) {
    guard let wire = wire as? String, let value = MessagingTextAlignmentKind(rawValue: wire) else {
      return nil
    }
    self = value
  }
}

enum MessagingBadgeAlignmentKind: String {
  case start
  case end
  case startOfText

  init?(wire: Any?) {
    guard let wire = wire as? String, let value = MessagingBadgeAlignmentKind(rawValue: wire) else {
      return nil
    }
    self = value
  }
}

enum KlarnaMessagingParsing {
  static let defaultFontSize: CGFloat = 14

  static func parseAmount(_ value: String?) -> Int? {
    guard let value, !value.isEmpty, let parsed = Int(value) else { return nil }
    return parsed
  }

  static func resolvePlacementKind(_ value: String?) -> MessagingPlacementKind {
    MessagingPlacementKind(wire: value)
  }

  static func resolveThemeKind(_ value: String?) -> MessagingThemeKind? {
    MessagingThemeKind(wire: value)
  }

  static func resolveTextAlignmentKind(_ value: Any?) -> MessagingTextAlignmentKind? {
    MessagingTextAlignmentKind(wire: value)
  }

  static func resolveBadgeAlignmentKind(_ value: Any?) -> MessagingBadgeAlignmentKind? {
    MessagingBadgeAlignmentKind(wire: value)
  }

  static func semanticContentAttribute(forLayoutDirection value: Any?) -> UISemanticContentAttribute {
    switch value as? String {
    case "rtl": return .forceRightToLeft
    case "ltr": return .forceLeftToRight
    default: return .unspecified
    }
  }

  static func parseFontSize(_ value: Any?) -> Double? {
    guard let number = numericValue(value) else { return nil }
    return number.doubleValue
  }

  static func parseColor(_ value: Any?) -> UIColor? {
    guard let number = numericValue(value), !CFNumberIsFloatType(number) else { return nil }
    let argb = UInt32(truncatingIfNeeded: number.int64Value)
    return UIColor(
      red: CGFloat((argb >> 16) & 0xFF) / 255,
      green: CGFloat((argb >> 8) & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255,
      alpha: CGFloat((argb >> 24) & 0xFF) / 255
    )
  }

  /// Excludes booleans by their CF type, because an `NSNumber` holding 0 or 1 also matches `is Bool`.
  private static func numericValue(_ value: Any?) -> NSNumber? {
    guard let number = value as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() else {
      return nil
    }
    return number
  }

  static func makeFont(
    fontAsset: String?,
    fontSize: Double?,
    loadFont: (String, CGFloat) -> UIFont?
  ) -> UIFont? {
    let asset = fontAsset.flatMap { $0.isEmpty ? nil : $0 }
    guard asset != nil || fontSize != nil else { return nil }

    var size = defaultFontSize
    if let fontSize, fontSize.isFinite, fontSize > 0 {
      size = CGFloat(fontSize)
    }
    let base = asset.flatMap { loadFont($0, size) } ?? UIFont.systemFont(ofSize: size)
    return UIFontMetrics.default.scaledFont(for: base)
  }
}
