import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Load Google Maps API Key from .env asset
    var googleMapsKey = ""
    if let envPath = Bundle.main.path(forResource: "flutter_assets/.env", ofType: nil) {
        do {
            let envContent = try String(contentsOfFile: envPath, encoding: .utf8)
            let lines = envContent.components(separatedBy: .newlines)
            for line in lines {
                if line.hasPrefix("GOOGLE_MAPS_API_KEY=") {
                    googleMapsKey = line.replacingOccurrences(of: "GOOGLE_MAPS_API_KEY=", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
                    break
                }
            }
        } catch {
            print("Failed to read .env file: \(error)")
        }
    }

    if !googleMapsKey.isEmpty {
        GMSServices.provideAPIKey(googleMapsKey)
    } else {
        GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
