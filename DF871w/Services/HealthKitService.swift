//
//  HealthKitService.swift
//  DF871w
//
//  HealthKit water intake logging. Behind feature flag.
//  Gracefully handles permission denial and unavailability.
//

import Foundation
import HealthKit

enum HealthKitService {
    private static let store = HKHealthStore()
    
    static var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    static var waterType: HKQuantityType? {
        HKQuantityType.quantityType(forIdentifier: .dietaryWater)
    }
    
    static func requestAuthorization() async -> Bool {
        guard isAvailable, let water = waterType else { return false }
        
        do {
            try await store.requestAuthorization(toShare: [water], read: [])
            return true
        } catch {
            return false
        }
    }
    
    static func logWater(amount: Double, unit: HKUnit = .literUnit(with: .milli)) async -> Result<Void, HealthKitError> {
        guard isAvailable else { return .failure(.notAvailable) }
        guard let water = waterType else { return .failure(.notAvailable) }
        
        let quantity = HKQuantity(unit: unit, doubleValue: amount / 1000)
        let sample = HKQuantitySample(
            type: water,
            quantity: quantity,
            start: Date(),
            end: Date()
        )
        
        do {
            try await store.save(sample)
            return .success(())
        } catch {
            return .failure(.permissionDenied)
        }
    }
}

enum HealthKitError: Error {
    case notAvailable
    case permissionDenied
}
