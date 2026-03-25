import Foundation
import CoreLocation

final class LocationPermissionManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var completion: ((Bool) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestWhenInUse(completion: @escaping (Bool) -> Void) {
        self.completion = completion

        let status = manager.authorizationStatus
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            completion(true)

        case .notDetermined:
            manager.requestWhenInUseAuthorization()

        case .denied, .restricted:
            completion(false)

        @unknown default:
            completion(false)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            completion?(true)
            completion = nil
        case .denied, .restricted:
            completion?(false)
            completion = nil
        case .notDetermined:
            break
        @unknown default:
            completion?(false)
            completion = nil
        }
    }
}