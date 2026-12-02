import CoreLocation
import Observation

@Observable
final class Locator: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private(set) var busy = false
    private(set) var message: String?
    private(set) var position: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }

    func useStation() {
        manager.stopUpdatingLocation()
        busy = false
        message = nil
        position = nil
    }

    func locate() {
        busy = true
        message = nil
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            requestFix()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted {
            position = nil
        }
        if busy && manager.authorizationStatus != .notDetermined { requestFix() }
    }

    private func requestFix() {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        default:
            busy = false
            message = "Location access is off. Choose a station or allow location in Settings."
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard busy else { return }
        busy = false
        if let latest = locations.last, latest.horizontalAccuracy >= 0 {
            position = latest
        } else {
            message = "Your location could not be found. Try again or choose a station."
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard busy else { return }
        busy = false
        message = "Your location could not be found. Try again or choose a station."
    }
}
