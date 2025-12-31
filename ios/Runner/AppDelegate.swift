import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "custom_share", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "share" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let args = call.arguments as? [String: Any], let target = args["target"] as? String, let text = args["text"] as? String else {
          result(FlutterError(code: "ARG_ERROR", message: "Missing target or text", details: nil))
          return
        }
        let subject = args["subject"] as? String
        let phone = args["phone"] as? String
        let email = args["email"] as? String
        let success: Bool
        switch target {
        case "whatsapp":
          success = self?.openUrlScheme("whatsapp://send?text=\(self?.percentEncode(text) ?? "")") ?? false
        case "messenger":
          if let link = self?.firstUrl(from: text) {
            let encoded = self?.percentEncode(link) ?? ""
            success = self?.openUrlScheme("fb-messenger://share?link=\(encoded)") ?? false
          } else {
            success = false
          }
        case "facebook":
          if let link = self?.firstUrl(from: text) {
            // Có link -> dùng Facebook web sharer
            let linkEnc = self?.percentEncode(link) ?? ""
            let quoteEnc = self?.percentEncode(text) ?? ""
            let urlString = "https://www.facebook.com/sharer/sharer.php?u=\(linkEnc)&quote=\(quoteEnc)"
            
            if let url = URL(string: urlString) {
              UIApplication.shared.open(url, options: [:]) { success in
                result(success)
              }
              return
            }
          } else {
            // Chỉ có text -> mở Facebook app và copy clipboard
            UIPasteboard.general.string = text
            if let url = URL(string: "fb://"), UIApplication.shared.canOpenURL(url) {
              UIApplication.shared.open(url, options: [:], completionHandler: nil)
              result(true)
              return
            }
          }
          result(FlutterError(code: "FAILED", message: "Cannot share", details: nil))
          return
        case "tiktok":
          UIPasteboard.general.string = text
          let candidates = ["snssdk1180://", "snssdk1233://", "tiktok://"]
          var opened = false
          for scheme in candidates {
            if let url = URL(string: scheme), UIApplication.shared.canOpenURL(url) {
              UIApplication.shared.open(url, options: [:], completionHandler: nil)
              opened = true
              break
            }
          }
          result(opened)
          return
        case "instagram":
          UIPasteboard.general.string = text
          if let link = self?.firstUrl(from: text) {
            let items: [[String: Any]] = [["com.instagram.sharedSticker.attributionURL": link]]
            UIPasteboard.general.items = items
            if let stories = URL(string: "instagram-stories://share"), UIApplication.shared.canOpenURL(stories) {
              UIApplication.shared.open(stories, options: [:], completionHandler: nil)
              result(true)
              return
            }
          }
          if let appUrl = URL(string: "instagram://app"), UIApplication.shared.canOpenURL(appUrl) {
            UIApplication.shared.open(appUrl, options: [:], completionHandler: nil)
            result(true)
            return
          }
          result(FlutterError(code: "NOT_INSTALLED", message: "Instagram not available", details: nil))
          return
        case "twitter":
          let encoded = self?.percentEncode(text) ?? ""
          success = self?.openUrlScheme("twitter://post?message=\(encoded)") ?? false
        case "zalo":
          success = self?.openUrlScheme("zalo://") ?? false
        case "sms":
          let body = self?.percentEncode(text) ?? ""
          let scheme = phone?.isEmpty == false ? "sms:\(phone!)&body=\(body)" : "sms:&body=\(body)"
          success = self?.openUrlScheme(scheme) ?? false
        case "email":
          let b = self?.percentEncode(text) ?? ""
          let s = self?.percentEncode(subject ?? "") ?? ""
          let addr = email ?? ""
          let scheme = "mailto:\(addr)?subject=\(s)&body=\(b)"
          success = self?.openUrlScheme(scheme) ?? false
        default:
          success = false
        }
        if success { result(true) } else { result(FlutterError(code: "NOT_INSTALLED", message: "App not available", details: nil)) }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func percentEncode(_ text: String) -> String {
    return text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
  }

  private func openUrlScheme(_ scheme: String) -> Bool {
    guard let url = URL(string: scheme) else { return false }
    if UIApplication.shared.canOpenURL(url) {
      UIApplication.shared.open(url, options: [:], completionHandler: nil)
      return true
    }
    return false
  }

  private func firstUrl(from text: String) -> String? {
    let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
    let range = NSRange(text.startIndex..<text.endIndex, in: text)
    let matches = detector?.matches(in: text, options: [], range: range) ?? []
    if let match = matches.first, let url = match.url {
      return url.absoluteString
    }
    return nil
  }
}
