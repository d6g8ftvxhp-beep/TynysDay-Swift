//
//  LocationStore.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import Combine
import CoreLocation

@MainActor
final class LocationStore: NSObject, ObservableObject {

    // MARK: - Published state (for SwiftUI)

    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var currentLocation: CLLocation?

    // MARK: - Private

    private let manager: CLLocationManager

    // MARK: - Init

    override init() {
        self.manager = CLLocationManager()

        // Initial status (before delegate set is ok, but we set delegate immediately)
        self.authorizationStatus = manager.authorizationStatus
        self.currentLocation = manager.location

        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = 50 // meters

        // Keep state in sync right away
        self.authorizationStatus = manager.authorizationStatus
        self.currentLocation = manager.location
    }

    // MARK: - Public API

    /// Call on first launch (or when you decide) to request permission.
    func requestWhenInUseAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    /// Start receiving updates (only meaningful after permission granted).
    func startUpdates() {
        manager.startUpdatingLocation()
    }

    /// Stop updates (battery saving).
    func stopUpdates() {
        manager.stopUpdatingLocation()
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationStore: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // Start updates automatically once authorized
            manager.startUpdatingLocation()
            currentLocation = manager.location
        case .denied, .restricted:
            // No location available
            currentLocation = nil
        case .notDetermined:
            // Waiting for user decision
            break
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // Take the most recent location
        currentLocation = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Optional: could log later; keep state as-is for now
        // print("Location error: \(error)")
    }
}
