import CoreText
import Flutter
import UIKit

final class KlarnaMessagingFontLoader {
  private let lookupKey: (String) -> String
  private let filePath: (String) -> String?
  private let lock = NSLock()
  private var postScriptNames: [String: String] = [:]

  convenience init(registrar: FlutterPluginRegistrar) {
    self.init(lookupKey: { registrar.lookupKey(forAsset: $0) })
  }

  init(
    lookupKey: @escaping (String) -> String,
    filePath: @escaping (String) -> String? = { Bundle.main.path(forResource: $0, ofType: nil) }
  ) {
    self.lookupKey = lookupKey
    self.filePath = filePath
  }

  func font(forAsset assetPath: String, size: CGFloat) -> UIFont? {
    guard let name = postScriptName(forAsset: assetPath) else { return nil }
    return UIFont(name: name, size: size)
  }

  private func postScriptName(forAsset assetPath: String) -> String? {
    lock.lock()
    defer { lock.unlock() }
    if let cached = postScriptNames[assetPath] { return cached }

    guard let filePath = filePath(lookupKey(assetPath)),
      let provider = CGDataProvider(url: URL(fileURLWithPath: filePath) as CFURL),
      let cgFont = CGFont(provider),
      let name = cgFont.postScriptName as String?
    else {
      NSLog("KlarnaMessaging: font asset '%@' not found or unreadable, using the default font", assetPath)
      return nil
    }

    var error: Unmanaged<CFError>?
    let url = URL(fileURLWithPath: filePath) as CFURL
    if !CTFontManagerRegisterFontsForURL(url, .process, &error) {
      let cfError = error?.takeRetainedValue()
      // Already registered by this file or another font with the same name, e.g. via UIAppFonts.
      let nameIsAvailable =
        cfError.map {
          let code = CFErrorGetCode($0)
          return code == CTFontManagerError.alreadyRegistered.rawValue
            || code == CTFontManagerError.duplicatedName.rawValue
        } ?? false
      if !nameIsAvailable {
        NSLog(
          "KlarnaMessaging: failed to register font asset '%@' (%@), using the default font",
          assetPath, cfError.map { String(describing: $0) } ?? "unknown error")
        return nil
      }
    }
    postScriptNames[assetPath] = name
    return name
  }
}
