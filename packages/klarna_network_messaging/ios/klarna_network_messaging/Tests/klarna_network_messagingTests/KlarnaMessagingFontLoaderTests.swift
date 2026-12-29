import CoreText
import UIKit
import XCTest

@testable import klarna_network_messaging

final class KlarnaMessagingFontLoaderTests: XCTestCase {
  private let assetPath = "assets/fonts/Brand.ttf"
  private let assetKey = "Frameworks/App.framework/flutter_assets/assets/fonts/Brand.ttf"

  private func alreadyRegisteredFontFile() throws -> (path: String, postScriptName: String) {
    for name in ["Georgia", "Verdana", "TrebuchetMS", "Courier", "Helvetica"] {
      let font = CTFontCreateWithName(name as CFString, 12, nil)
      guard let url = CTFontCopyAttribute(font, kCTFontURLAttribute) as? URL,
        ["ttf", "otf"].contains(url.pathExtension.lowercased()),
        let provider = CGDataProvider(url: url as CFURL),
        let cgFont = CGFont(provider),
        let postScriptName = cgFont.postScriptName as String?
      else { continue }
      return (url.path, postScriptName)
    }
    throw XCTSkip("No single-font system file found on this simulator")
  }

  func testPassesTheAssetPathThroughTheFlutterLookup() {
    var lookedUp: [String] = []
    var resolved: [String] = []
    let loader = KlarnaMessagingFontLoader(
      lookupKey: { lookedUp.append($0); return self.assetKey },
      filePath: { resolved.append($0); return nil })

    _ = loader.font(forAsset: assetPath, size: 14)

    XCTAssertEqual(lookedUp, [assetPath])
    XCTAssertEqual(resolved, [assetKey])
  }

  func testReturnsNilWhenTheFileIsMissing() {
    let loader = KlarnaMessagingFontLoader(lookupKey: { $0 }, filePath: { _ in nil })

    XCTAssertNil(loader.font(forAsset: assetPath, size: 14))
  }

  func testReturnsNilWhenTheFileIsNotAFont() throws {
    let file = FileManager.default.temporaryDirectory
      .appendingPathComponent("not-a-font-\(UUID().uuidString).ttf")
    try Data("not a font".utf8).write(to: file)
    addTeardownBlock { try? FileManager.default.removeItem(at: file) }
    let loader = KlarnaMessagingFontLoader(lookupKey: { $0 }, filePath: { _ in file.path })

    XCTAssertNil(loader.font(forAsset: assetPath, size: 14))
  }

  func testRetriesAFontThatFailedToLoad() {
    var attempts = 0
    let loader = KlarnaMessagingFontLoader(
      lookupKey: { $0 }, filePath: { _ in attempts += 1; return nil })

    _ = loader.font(forAsset: assetPath, size: 14)
    _ = loader.font(forAsset: assetPath, size: 14)

    XCTAssertEqual(attempts, 2)
  }

  func testUsesAFontWhoseNameIsAlreadyRegistered() throws {
    let file = try alreadyRegisteredFontFile()
    let loader = KlarnaMessagingFontLoader(lookupKey: { $0 }, filePath: { _ in file.path })

    let font = loader.font(forAsset: assetPath, size: 21)

    XCTAssertEqual(font?.fontName, file.postScriptName)
    XCTAssertEqual(font?.pointSize, 21)
  }

  func testCachesALoadedFont() throws {
    let file = try alreadyRegisteredFontFile()
    var attempts = 0
    let loader = KlarnaMessagingFontLoader(
      lookupKey: { $0 }, filePath: { _ in attempts += 1; return file.path })

    let first = loader.font(forAsset: assetPath, size: 14)
    let second = loader.font(forAsset: assetPath, size: 18)

    XCTAssertEqual(attempts, 1)
    XCTAssertEqual(first?.fontName, file.postScriptName)
    XCTAssertEqual(second?.fontName, file.postScriptName)
    XCTAssertEqual(second?.pointSize, 18)
  }
}
