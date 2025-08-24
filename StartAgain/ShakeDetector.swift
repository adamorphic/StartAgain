//
//  ShakeDetector.swift
//  StartAgain
//
//  Created by Adam Agostino on 8/23/25.
//

import SwiftUI
import CoreMotion
import Combine
import Foundation

class ShakeDetector: ObservableObject {
    private let motionManager = CMMotionManager()
    private var shakeThreshold: Double = 2.5
    private var minimumShakeInterval: TimeInterval = 1.0
    private var lastShakeTime: Date = Date.distantPast
    
    @Published var isShakeDetected = false
    
    var onShakeDetected: (() -> Void)?
    
    func startDetecting() {
        guard motionManager.isAccelerometerAvailable else { return }
        
        motionManager.accelerometerUpdateInterval = 0.1
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, error in
            guard let self = self, let data = data else { return }
            
            let acceleration = data.acceleration
            let magnitude = sqrt(pow(acceleration.x, 2) + pow(acceleration.y, 2) + pow(acceleration.z, 2))
            
            let currentTime = Date()
            let timeSinceLastShake = currentTime.timeIntervalSince(self.lastShakeTime)
            
            if magnitude > self.shakeThreshold && timeSinceLastShake > self.minimumShakeInterval {
                self.lastShakeTime = currentTime
                
                DispatchQueue.main.async {
                    self.isShakeDetected = true
                    self.onShakeDetected?()
                    
                    // Reset after a brief moment
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        self.isShakeDetected = false
                    }
                }
            }
        }
    }
    
    func stopDetecting() {
        motionManager.stopAccelerometerUpdates()
    }
}
