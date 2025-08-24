//
//  TimerViewModel.swift
//  StartAgain
//
//  Created by Adam Agostino on 8/22/25.
//

import SwiftUI
import Foundation
import Combine

class TimerViewModel: ObservableObject {
    @Published var displayUnit: String = "auto" // "auto", "seconds", "minutes", "hours"
    @Published var totalSeconds: Int = 300 // Default 5 minutes - base for resets
    @Published var currentSeconds: Int = 300
    @Published var sessionTotalSeconds: Int = 300 // Original time when session started
    @Published var isRunning: Bool = false
    @Published var isPaused: Bool = false
    
    private var timer: Timer?
    private let userDefaults = UserDefaults.standard
    private let lastTimerKey = "LastTimerSeconds"
    
    init() {
        // Load the last used timer on app start
        let savedSeconds = userDefaults.integer(forKey: lastTimerKey)
        if savedSeconds > 0 {
            // Use saved timer value
            totalSeconds = savedSeconds
            currentSeconds = savedSeconds
            sessionTotalSeconds = savedSeconds
        }
        // If no saved value (0), keep default 5 minutes (300 seconds)
    }
    
    var formattedTime: String {
        let hours = currentSeconds / 3600
        let minutes = (currentSeconds % 3600) / 60
        let seconds = currentSeconds % 60
        
        // Dynamic formatting based on time length
        if hours > 0 {
            if hours >= 10 {
                return String(format: "%02d:%02d", hours, minutes)
            } else {
                return String(format: "%d:%02d", hours, minutes)
            }
        } else if minutes > 0 {
            if minutes >= 10 {
                return String(format: "%02d", minutes)
            } else {
                return String(format: "%d", minutes)
            }
        } else {
            // Under 1 minute - show seconds
            return String(format: "%d", seconds)
        }
    }
    
    var timeUnit: String {
        if displayUnit != "auto" {
            return displayUnit
        }
        
        let hours = currentSeconds / 3600
        let minutes = (currentSeconds % 3600) / 60
        
        if hours > 0 {
            return "hours"
        } else if minutes > 0 {
            return "minutes"
        } else {
            return "seconds"
        }
    }
    
    var fontWeight: Font.Weight {
        // Calculate weight based on current time value
        // More time = bolder text, with clean 10-minute intervals
        let totalMinutes = Double(currentSeconds) / 60.0
        
        switch totalMinutes {
        case 0..<0.5:        return .ultraLight    // 0-30 seconds
        case 0.5..<1:        return .thin          // 30-60 seconds
        case 1..<10:         return .light         // 1-10 minutes
        case 10..<20:        return .regular       // 10-20 minutes
        case 20..<30:        return .medium        // 20-30 minutes
        case 30..<40:        return .semibold      // 30-40 minutes
        case 40..<50:        return .bold          // 40-50 minutes
        case 50..<60:        return .heavy         // 50-60 minutes
        default:             return .black         // 60+ minutes
        }
    }
    
    var ringSize: CGFloat {
        return 320 // Consistent ring size for all timers
    }
    
    var progress: Double {
        guard sessionTotalSeconds > 0 else { return 0.0 }
        // Progress = (original_session_total - current_remaining) / original_session_total
        // This accounts for both actual elapsed time AND time adjustments
        let effectiveElapsedTime = sessionTotalSeconds - currentSeconds
        let progressValue = Double(effectiveElapsedTime) / Double(sessionTotalSeconds)
        return max(0.0, min(1.0, progressValue))
    }
    
    func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    func startTimer() {
        guard currentSeconds > 0 else { return }
        
        // Only reset session tracking if we're starting completely fresh (not paused)
        if !isPaused {
            sessionTotalSeconds = currentSeconds
        }
        
        isRunning = true
        isPaused = false
        
        // Delay the first tick by 1 second to feel more natural
        // This prevents the jarring immediate jump from 5:00 to 4:59
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard self.isRunning else { return } // Check we're still running
            self.tick()
            
            // Now start the regular timer for subsequent ticks
            self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                DispatchQueue.main.async {
                    self.tick()
                }
            }
        }
    }
    
    func pauseTimer() {
        isRunning = false
        isPaused = currentSeconds > 0
        timer?.invalidate()
        timer = nil
    }
    
    func resetTimer() {
        isRunning = false
        isPaused = false
        timer?.invalidate()
        timer = nil
        currentSeconds = totalSeconds
        sessionTotalSeconds = totalSeconds
        
        // Save the reset timer value to UserDefaults
        userDefaults.set(currentSeconds, forKey: lastTimerKey)
    }
    
    func adjustTime(hours: Int, minutes: Int) {
        let adjustmentSeconds = (hours * 3600) + (minutes * 60)
        
        // Add time to current countdown
        currentSeconds = max(0, currentSeconds + adjustmentSeconds)
        
        // Cap at 99:59 for practical purposes
        currentSeconds = min(currentSeconds, 99 * 3600 + 59 * 60)
        
        // Update base total for future resets
        totalSeconds = currentSeconds
        
        // Save the new timer value to UserDefaults
        userDefaults.set(currentSeconds, forKey: lastTimerKey)
        
        // If paused, update session total to maintain correct progress calculation
        if isPaused {
            sessionTotalSeconds = currentSeconds
        }
        
        // DON'T reset pause state when adjusting time while paused
        // This was causing the resume to be treated as a fresh start
    }
    
    func setTime(seconds: Int) {
        // Set absolute time value (for manual input)
        currentSeconds = max(0, min(seconds, 99 * 3600 + 59 * 60))
        totalSeconds = currentSeconds
        
        // Save the new timer value to UserDefaults
        userDefaults.set(currentSeconds, forKey: lastTimerKey)
        
        // Always update session total to maintain correct progress calculation
        // regardless of timer state
        sessionTotalSeconds = currentSeconds
    }
    
    func cycleDisplayUnit() {
        switch displayUnit {
        case "auto":
            displayUnit = "seconds"
        case "seconds":
            displayUnit = "minutes"
        case "minutes":
            displayUnit = "hours"
        case "hours":
            displayUnit = "auto"
        default:
            displayUnit = "auto"
        }
    }
    
    private func tick() {
        if currentSeconds > 0 {
            currentSeconds -= 1
        } else {
            // Timer completed - celebration haptic
            let notificationFeedback = UINotificationFeedbackGenerator()
            notificationFeedback.notificationOccurred(.success)
            
            isRunning = false
            isPaused = false
            timer?.invalidate()
            timer = nil
            // TODO: Add completion actions (sound, haptic, etc.)
        }
    }
}
