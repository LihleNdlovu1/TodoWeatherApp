//
//  LocationManager.swift
//  Todo
//
//  Created by Lubelihle Ndlovu on 2025/06/22.

import Foundation
import CoreLocation

class LocationManager: NSObject, ObservableObject {
    @Published var location: CLLocation?
    @Published var isLocationEnabled = false
    @Published var locationError: String?
    
    private let locationManager = CLLocationManager()
    
    override init() {
        super.init()
        setupLocationManager()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 1000 // Update every 1km
    }
    
    func requestLocation() {
        print("📍 Requesting location permission...")
        
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            locationError = "Location access denied. Please enable location services in Settings."
            isLocationEnabled = false
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        @unknown default:
            locationError = "Unknown location authorization status"
        }
    }
    
    private func startLocationUpdates() {
        guard CLLocationManager.locationServicesEnabled() else {
            locationError = "Location services are disabled"
            return
        }
        
        print("🎯 Starting location updates...")
        isLocationEnabled = true
        locationError = nil
        locationManager.requestLocation()
    }
    
    func getCurrentLocationString() -> String {
        guard let location = location else {
            return "Johannesburg" // Default fallback
        }
        
        return "\(location.coordinate.latitude),\(location.coordinate.longitude)"
    }
}


extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        
        print("📍 Location updated: \(newLocation.coordinate.latitude), \(newLocation.coordinate.longitude)")
        
        DispatchQueue.main.async {
            self.location = newLocation
            self.locationError = nil
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location error: \(error.localizedDescription)")
        
        DispatchQueue.main.async {
            self.locationError = "Failed to get location: \(error.localizedDescription)"
            self.isLocationEnabled = false
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        print("🔐 Location authorization changed: \(status.rawValue)")
        
        DispatchQueue.main.async {
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                self.startLocationUpdates()
            case .denied, .restricted:
                self.locationError = "Location access denied"
                self.isLocationEnabled = false
            case .notDetermined:
                break
            @unknown default:
                self.locationError = "Unknown authorization status"
            }
        }
    }
}
