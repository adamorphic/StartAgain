//
//  TimeDisplayView.swift
//  StartAgain
//
//  Created by Adam Agostino on 8/22/25.
//

import SwiftUI

struct TimeDisplayView: View {
    let timeString: String
    let timeUnit: String
    let isRunning: Bool
    let isPaused: Bool
    let currentSeconds: Int
    let progress: Double // 0.0 to 1.0 representing time remaining
    let fontWeight: Font.Weight // Dynamic weight based on time value
    let ringSize: CGFloat // Dynamic ring size based on time value
    
    @State private var showingInput = false
    @State private var inputText = ""
    @State private var currentInputWeight: Font.Weight = .ultraLight
    @FocusState private var isInputFocused: Bool
    
    var onTimeSet: ((Int) -> Void)?
    var onUnitChange: (() -> Void)?
    
    private var inputFontWeight: Font.Weight {
        guard let value = Int(inputText), value > 0 else {
            return .ultraLight
        }
        
        // Convert to total minutes for weight calculation
        let totalMinutes: Double
        switch timeUnit {
        case "seconds":
            totalMinutes = Double(value) / 60.0
        case "hours":
            totalMinutes = Double(value) * 60.0
        default: // minutes or auto
            totalMinutes = Double(value)
        }
        
        switch totalMinutes {
        case 0..<1:          return .ultraLight
        case 1..<10:         return .light
        case 10..<20:        return .regular
        case 20..<30:        return .medium
        case 30..<40:        return .semibold
        case 40..<50:        return .bold
        case 50..<60:        return .heavy
        default:             return .black
        }
    }
    
    var body: some View {
        ZStack {
            // Progress ring - only visible when running
            if isRunning {
                Circle()
                    .stroke(
                        Color.white.opacity(0.2),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                    )
                    .frame(width: ringSize, height: ringSize)
                
                Circle()
                    .trim(from: 0.0, to: progress)
                    .stroke(
                        Color.white.opacity(0.6),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                    )
                    .frame(width: ringSize, height: ringSize)
                    .rotationEffect(.degrees(-90)) // Start from top
                    .animation(.linear(duration: 1.0), value: progress)
                    .animation(.easeInOut(duration: 0.3), value: ringSize)
            }
            
            VStack(spacing: 8) {
                if showingInput && !isRunning {
                    // Text input for manual time entry
                    TextField("", text: $inputText)
                        .font(.system(size: 120, weight: currentInputWeight, design: .default))
                        .foregroundColor(.black)
                        .tracking(8)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .keyboardType(.numberPad)
                        .focused($isInputFocused)
                        .textFieldStyle(PlainTextFieldStyle())
                        .background(Color.clear)
                        .accentColor(.clear)
                        .animation(.easeInOut(duration: 0.2), value: currentInputWeight)
                        .scaleEffect(0.95)
                        .onChange(of: inputText) { newValue in
                            currentInputWeight = inputFontWeight
                        }
                        .onSubmit {
                            submitInput()
                        }
                        .onAppear {
                            // Pre-populate based on current unit
                            let displayValue: Int
                            switch timeUnit {
                            case "seconds":
                                displayValue = currentSeconds
                            case "hours":
                                displayValue = (currentSeconds + 3599) / 3600
                            default: // minutes or auto
                                displayValue = (currentSeconds + 59) / 60
                            }
                            inputText = String(displayValue)
                            currentInputWeight = inputFontWeight
                            isInputFocused = true
                        }
                        .toolbar {
                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()
                                Button("Done") {
                                    submitInput()
                                }
                            }
                        }
                } else {
                    // Regular time display with expanded touch area
                    Text(timeString)
                        .font(.system(size: 120, weight: fontWeight, design: .default))
                        .foregroundColor(isRunning ? .white : .black)
                        .tracking(8)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .scaleEffect(isRunning ? 1.0 : 0.95)
                        .animation(.easeInOut(duration: 0.6), value: isRunning)
                        .animation(.easeOut(duration: 0.2), value: timeString)
                        .animation(.easeInOut(duration: 0.3), value: fontWeight)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isRunning)
                        .background(
                            // Expanded touch area for manual input
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 120) // Reduced from 160px
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if !isRunning {
                                        showingInput = true
                                    }
                                }
                        )
                }
                
                // Time unit indicator with tap to change
                Text(timeUnit)
                    .font(.system(size: 16, weight: .light, design: .default))
                    .foregroundColor(isRunning ? Color.white.opacity(0.6) : Color.black.opacity(0.6))
                    .tracking(3)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .animation(.easeInOut(duration: 0.6), value: isRunning)
                    .onTapGesture {
                        if !isRunning {
                            onUnitChange?()
                        }
                    }
            }
        }
        .onTapGesture {
            if showingInput {
                submitInput()
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    private func submitInput() {
        guard let value = Int(inputText), value > 0 else {
            cancelInput()
            return
        }
        
        // Convert based on current unit display
        var totalSeconds: Int
        switch timeUnit {
        case "seconds":
            totalSeconds = value
        case "minutes":
            totalSeconds = value * 60
        case "hours":
            totalSeconds = value * 3600
        default: // auto mode
            totalSeconds = value * 60 // Default to minutes
        }
        
        // Cap at 99:59 for practical purposes
        totalSeconds = min(totalSeconds, 99 * 3600 + 59 * 60)
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        onTimeSet?(totalSeconds)
        showingInput = false
        isInputFocused = false
    }
    
    private func cancelInput() {
        showingInput = false
        isInputFocused = false
        inputText = ""
        
        // Light haptic for cancellation
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
}

#Preview {
    VStack(spacing: 20) {
        // Test different number widths for centering
        HStack(spacing: 20) {
            TimeDisplayView(timeString: "1", timeUnit: "minutes", isRunning: true, isPaused: false, currentSeconds: 60, progress: 0.8, fontWeight: .ultraLight, ringSize: 280, onUnitChange: {})
                .background(Color.black)
                .frame(width: 200, height: 200)
            
            TimeDisplayView(timeString: "11", timeUnit: "minutes", isRunning: true, isPaused: false, currentSeconds: 660, progress: 0.6, fontWeight: .regular, ringSize: 280, onUnitChange: {})
                .background(Color.black)
                .frame(width: 200, height: 200)
        }
        
        HStack(spacing: 20) {
            TimeDisplayView(timeString: "5", timeUnit: "minutes", isRunning: true, isPaused: false, currentSeconds: 300, progress: 0.5, fontWeight: .light, ringSize: 280, onUnitChange: {})
                .background(Color.black)
                .frame(width: 200, height: 200)
            
            TimeDisplayView(timeString: "25", timeUnit: "minutes", isRunning: true, isPaused: false, currentSeconds: 1500, progress: 0.3, fontWeight: .medium, ringSize: 280, onUnitChange: {})
                .background(Color.black)
                .frame(width: 200, height: 200)
        }
        
        HStack(spacing: 20) {
            TimeDisplayView(timeString: "100", timeUnit: "minutes", isRunning: true, isPaused: false, currentSeconds: 6000, progress: 0.9, fontWeight: .black, ringSize: 320, onUnitChange: {})
                .background(Color.black)
                .frame(width: 250, height: 250)
            
            TimeDisplayView(timeString: "1:30", timeUnit: "hours", isRunning: true, isPaused: false, currentSeconds: 5400, progress: 0.7, fontWeight: .bold, ringSize: 320, onUnitChange: {})
                .background(Color.black)
                .frame(width: 250, height: 250)
        }
    }
}
