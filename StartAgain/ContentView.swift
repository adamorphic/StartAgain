//
//  ContentView.swift
//  StartAgain
//
//  Created by Adam Agostino on 8/22/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var timerViewModel = TimerViewModel()
    @StateObject private var shakeDetector = ShakeDetector()
    @State private var holdDelayTimer: Timer?
    @State private var pausePulse: Bool = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background with smooth color transition
                (timerViewModel.isRunning ? Color.black : 
                 timerViewModel.isPaused ? 
                    Color.gray.opacity(pausePulse ? 1.0 : 0.75) : 
                    Color.white)
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.6), value: timerViewModel.isRunning)
                    .animation(.easeInOut(duration: 1.4), value: pausePulse)
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Main time display with manual input capability
                    TimeDisplayView(
                        timeString: timerViewModel.formattedTime,
                        timeUnit: timerViewModel.timeUnit,
                        isRunning: timerViewModel.isRunning,
                        isPaused: timerViewModel.isPaused,
                        currentSeconds: timerViewModel.currentSeconds,
                        progress: timerViewModel.progress,
                        fontWeight: timerViewModel.fontWeight,
                        ringSize: timerViewModel.ringSize,
                        onTimeSet: { totalSeconds in
                            withAnimation(.easeOut(duration: 0.2)) {
                                timerViewModel.setTime(seconds: totalSeconds)
                            }
                        },
                        onUnitChange: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                timerViewModel.cycleDisplayUnit()
                            }
                        }
                    )
                    
                    Spacer()
                    
                    // Subtle status indicator
                    StatusIndicatorView(
                        isRunning: timerViewModel.isRunning,
                        isPaused: timerViewModel.isPaused
                    )
                    .frame(height: 80) // Fixed height to prevent layout shifts
                    .padding(.bottom, 60)
                }
                
                // Invisible overlay for tap/hold gestures (excludes number display area)
                VStack {
                    // Upper tap area (+1 minute) - above numbers
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    if holdDelayTimer == nil {
                                        holdDelayTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { _ in
                                            handleLongPress()
                                            holdDelayTimer = nil
                                        }
                                    }
                                }
                                .onEnded { value in
                                    if let holdTimer = holdDelayTimer {
                                        holdTimer.invalidate()
                                        holdDelayTimer = nil
                                        handleUpperTap()
                                    }
                                }
                        )
                    
                    // Space for time display (no gestures) - reduced height
                    Spacer()
                        .frame(height: 80)
                    
                    // Lower tap area (-1 minute) - below numbers
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    if holdDelayTimer == nil {
                                        holdDelayTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { _ in
                                            handleLongPress()
                                            holdDelayTimer = nil
                                        }
                                    }
                                }
                                .onEnded { value in
                                    if let holdTimer = holdDelayTimer {
                                        holdTimer.invalidate()
                                        holdDelayTimer = nil
                                        handleLowerTap()
                                    }
                                }
                        )
                }
            }
            .preferredColorScheme(timerViewModel.isRunning ? .dark : .light)
            .ignoresSafeArea(.keyboard)
        }
        .onAppear {
            // Set up shake detection
            shakeDetector.onShakeDetected = {
                if timerViewModel.isPaused {
                    // Strong haptic for cancel action
                    let notificationFeedback = UINotificationFeedbackGenerator()
                    notificationFeedback.notificationOccurred(.warning)
                    
                    withAnimation(.easeInOut(duration: 0.3)) {
                        timerViewModel.resetTimer()
                    }
                }
            }
            shakeDetector.startDetecting()
        }
        .onDisappear {
            shakeDetector.stopDetecting()
        }
        .onChange(of: timerViewModel.isPaused) { isPaused in
            if isPaused {
                // Start pulsing when paused
                startPulsing()
            } else {
                // Stop pulsing when not paused
                pausePulse = false
            }
        }
    }
    
    private func startPulsing() {
        // Create repeating pulse animation
        Timer.scheduledTimer(withTimeInterval: 1.4, repeats: true) { timer in
            guard timerViewModel.isPaused else {
                timer.invalidate()
                pausePulse = false
                return
            }
            
            withAnimation(.easeInOut(duration: 1.4)) {
                pausePulse.toggle()
            }
        }
        
        // Start first pulse immediately
        withAnimation(.easeInOut(duration: 1.4)) {
            pausePulse = true
        }
    }
    
    private func playStartTimerCrescendo() {
        // Crescendo haptic sequence - builds anticipation
        let lightImpact = UIImpactFeedbackGenerator(style: .light)
        let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
        let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
        
        // Prepare generators for lower latency
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        
        // Crescendo sequence over ~0.3 seconds
        lightImpact.impactOccurred(intensity: 0.3)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            lightImpact.impactOccurred(intensity: 0.5)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            mediumImpact.impactOccurred(intensity: 0.6)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            mediumImpact.impactOccurred(intensity: 0.8)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            heavyImpact.impactOccurred(intensity: 1.0)
        }
    }
    
    private func handleSingleTap(location: CGPoint, screenHeight: CGFloat) {
        let midpoint = screenHeight / 2
        
        // Single tap = +/- 1 minute (only when not running)
        if !timerViewModel.isRunning {
            // Simple: upper half = +1 minute, lower half = -1 minute
            let minutes = location.y < midpoint ? 1 : -1
            
            // Light haptic feedback for time adjustment
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            
            withAnimation(.easeInOut(duration: 0.2)) {
                timerViewModel.adjustTime(hours: 0, minutes: minutes)
            }
        }
    }
    
    private func handleUpperTap() {
        if !timerViewModel.isRunning {
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            
            withAnimation(.easeInOut(duration: 0.2)) {
                timerViewModel.adjustTime(hours: 0, minutes: 1)
            }
        }
    }
    
    private func handleLowerTap() {
        if !timerViewModel.isRunning {
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            
            withAnimation(.easeInOut(duration: 0.2)) {
                timerViewModel.adjustTime(hours: 0, minutes: -1)
            }
        }
    }
    
    private func handleLongPress() {
        // Long press = start/stop timer
        if timerViewModel.isRunning {
            // Timer is running - pause it (single strong haptic)
            let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
            impactFeedback.impactOccurred()
            
            withAnimation(.easeInOut(duration: 0.3)) {
                timerViewModel.toggleTimer()
            }
        } else if timerViewModel.isPaused {
            // Timer is paused - resume it (crescendo!)
            playStartTimerCrescendo()
            
            withAnimation(.easeInOut(duration: 0.3)) {
                timerViewModel.startTimer()
            }
        } else if timerViewModel.currentSeconds > 0 {
            // Timer is stopped with time - start it (crescendo!)
            playStartTimerCrescendo()
            
            withAnimation(.easeInOut(duration: 0.3)) {
                timerViewModel.startTimer()
            }
        }
    }
}

#Preview {
    ContentView()
}
