//
//  LocationServiceProtocol.swift
//  TodoWeatherApp
//
//  Protocol abstraction for location service (Dependency Inversion Principle)
//

import Foundation
import CoreLocation
import Combine

/// Protocol defining location service contract
protocol LocationServiceProtocol {
    var location: CLLocation? { get }
    var isLocationEnabled: Bool { get }
    var locationError: String? { get }
    var locationPublisher: Published<CLLocation?>.Publisher { get }
    var isLocationEnabledPublisher: Published<Bool>.Publisher { get }
    
    func requestLocation()
}
