# StartAgain Timer App - Complete Documentation

## Project Overview

StartAgain is a sophisticated minimalist countdown timer app built with SwiftUI for iOS 17.0+. Features intelligent gesture controls, sophisticated haptic feedback, adaptive visual states, dynamic typography, manual time input, unit switching, and persistent timer memory.

## Architecture

### Core Components

#### TimerViewModel
Central state management with persistent memory, dynamic typography properties, and unit display control.

```swift
class TimerViewModel: ObservableObject {
    @Published var displayUnit: String = "auto" // "auto", "seconds", "minutes", "hours"
    @Published var totalSeconds: Int = 300 // Default 5 minutes
    @Published var currentSeconds: Int = 300
    @Published var sessionTotalSeconds: Int = 300 // Session tracking
    @Published var isRunning: Bool = false
    @Published var isPaused: Bool = false
    
    private var timer: Timer?
    private let userDefaults = UserDefaults.standard
    private let lastTimerKey = "LastTimerSeconds"
    
    init() {
        // Load saved timer on app start
        let savedSeconds = userDefaults.integer(forKey: lastTimerKey)
        if savedSeconds > 0 {
            totalSeconds = savedSeconds
            currentSeconds = savedSeconds
            sessionTotalSeconds = savedSeconds
        }
    }
}
```

**Dynamic Properties:**
- `formattedTime`: Smart formatting (minutes/seconds/hours)
- `fontWeight`: 9-level weight system based on time duration
- `ringSize`: Dynamic progress ring sizing (280px/320px)
- `progress`: Session-based progress calculation

#### ContentView
Main UI orchestrator with simplified gesture system and state management.

```swift
struct ContentView: View {
    @StateObject private var timerViewModel = TimerViewModel()
    @StateObject private var shakeDetector = ShakeDetector()
    @State private var holdDelayTimer: Timer?
    @State private var pausePulse: Bool = false
}
```

**Gesture System:**
- Single tap detection (upper/lower screen areas)
- Long press detection (0.8s threshold)
- Extended hold safety (no multiple triggers)

#### ShakeDetector
CoreMotion-based gesture recognition for canceling paused timers.

```swift
class ShakeDetector: ObservableObject {
    private let motionManager = CMMotionManager()
    private var shakeThreshold: Double = 2.5
}
```

## Enhanced Gesture Controls

### Touch Target System
```swift
// Expanded touch areas in ContentView
VStack {
    // Upper area: +1 minute
    Color.clear.contentShape(Rectangle())
        .gesture(tapGesture)
    
    // Reserved space for number display (80px)
    Spacer().frame(height: 80)
    
    // Lower area: -1 minute  
    Color.clear.contentShape(Rectangle())
        .gesture(tapGesture)
}
```

**Touch Areas:**
- **Above numbers**: +1 minute gesture area
- **Number display**: Extended 160px height touch target for manual input
- **Below numbers**: -1 minute gesture area (extends up near units)
- **Unit text**: Tap to cycle display format

### Manual Time Input
```swift
// TimeDisplayView manual input implementation
@State private var showingInput = false
@State private var inputText = ""
@State private var currentInputWeight: Font.Weight = .ultraLight
@FocusState private var isInputFocused: Bool

TextField("", text: $inputText)
    .font(.system(size: 120, weight: currentInputWeight, design: .default))
    .onChange(of: inputText) { newValue in
        currentInputWeight = inputFontWeight // Live weight updates
    }
```

**Features:**
- Pre-populated with current time value
- Real-time font weight updates during typing
- Keyboard with Done button
- Consistent visual positioning (no shift)
- Works in both stopped and paused states

### Unit Display Cycling
```swift
func cycleDisplayUnit() {
    switch displayUnit {
    case "auto": displayUnit = "seconds"
    case "seconds": displayUnit = "minutes"
    case "minutes": displayUnit = "hours"
    case "hours": displayUnit = "auto"
    default: displayUnit = "auto"
    }
}

var timeUnit: String {
    if displayUnit != "auto" {
        return displayUnit
    }
    // Fall back to context-aware formatting
    return contextualUnit
}
```

### Single Tap System
```swift
private func handleSingleTap(location: CGPoint, screenHeight: CGFloat) {
    let midpoint = screenHeight / 2
    
    if !timerViewModel.isRunning {
        let minutes = location.y < midpoint ? 1 : -1
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        timerViewModel.adjustTime(hours: 0, minutes: minutes)
    }
}
```

**Benefits:**
- Predictable: Every tap = exactly ±1 minute
- No learning curve: Instantly obvious behavior
- Clean implementation: No complex timing logic

## Dynamic Typography System

### Font Weight Progression (9 Levels)
```swift
var fontWeight: Font.Weight {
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
```

### Dynamic Ring Sizing
The progress ring maintains a consistent 320px diameter for all timer durations, providing optimal space for both short and long timers without visual distraction.

```swift
var ringSize: CGFloat {
    return 320 // Consistent ring size for all timers
}
```

**Typography Philosophy:**
- More time = heavier typography = greater visual commitment
- Consistent 320px ring provides optimal spacing for all timer durations
- Consistent 120pt font size with 8pt letter spacing

## Persistent Timer Memory

### UserDefaults Integration
```swift
func adjustTime(hours: Int, minutes: Int) {
    // ... adjustment logic ...
    
    // Save immediately after every change
    userDefaults.set(currentSeconds, forKey: lastTimerKey)
}
```

**Memory Features:**
- Saves on every adjustment (tap)
- Saves on reset (shake to cancel)  
- Loads automatically on app launch
- Survives force-quit and backgrounding

## Haptic Feedback System

### Crescendo Start Haptics
Musical haptic sequence building anticipation for timer start.

```swift
private func playStartTimerCrescendo() {
    let lightImpact = UIImpactFeedbackGenerator(style: .light)
    let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    
    // Prepare for lower latency
    lightImpact.prepare()
    mediumImpact.prepare()
    heavyImpact.prepare()
    
    // 0.3-second crescendo sequence
    lightImpact.impactOccurred(intensity: 0.3)
    
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
        lightImpact.impactOccurred(intensity: 0.5)
    }
    // ... continues with increasing intensity
}
```

### Haptic Categories
- **Light**: Single minute adjustments
- **Heavy**: Major state changes (pause)
- **Crescendo**: Musical buildup for starting
- **Notification Warning**: Destructive actions (shake to cancel)
- **Notification Success**: Timer completion

## Visual State System

### Three-State Design with Pulsing
```swift
// Background colors
(timerViewModel.isRunning ? Color.black : 
 timerViewModel.isPaused ? 
    Color.gray.opacity(pausePulse ? 1.0 : 0.75) : 
    Color.white)
```

**States:**
- **Running**: Pure black (#000000) - focused intensity
- **Paused**: Pulsing grey (75% ↔ 100% opacity, 2.8s cycle)
- **Stopped**: Pure white (#FFFFFF) - clean setup

### Pulsing Animation Implementation
```swift
private func startPulsing() {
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
}
```

## Smart Time Display

### Dynamic Formatting Logic
```swift
var formattedTime: String {
    let hours = currentSeconds / 3600
    let minutes = (currentSeconds % 3600) / 60
    let seconds = currentSeconds % 60
    
    if hours > 0 {
        return String(format: "%d:%02d", hours, minutes)
    } else if minutes > 0 {
        return String(format: "%d", minutes)
    } else {
        return String(format: "%d", seconds) // Final countdown
    }
}
```

### Session-Based Progress Tracking
```swift
var progress: Double {
    guard sessionTotalSeconds > 0 else { return 0.0 }
    let effectiveElapsedTime = sessionTotalSeconds - currentSeconds
    return Double(effectiveElapsedTime) / Double(sessionTotalSeconds)
}
```

## Advanced Features

### Natural Timer Start Experience
```swift
func startTimer() {
    isRunning = true
    isPaused = false
    
    // Delay first tick by 1 second for natural feel
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        guard self.isRunning else { return }
        self.tick()
        
        // Start regular timer for subsequent ticks
        self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async { self.tick() }
        }
    }
}
```

### Perfect Text Centering
```swift
Text(timeString)
    .font(.system(size: 120, weight: fontWeight, design: .default))
    .multilineTextAlignment(.center)
    .frame(maxWidth: .infinity, alignment: .center)
```

## Technical Specifications

### Performance Optimizations
- 60fps animations with optimized easing curves
- Battery-efficient haptics with generator preparation
- Precise 1-second timing intervals
- Memory management with automatic cleanup

### iOS Integration
- **CoreMotion**: Shake detection with 2.5g threshold
- **Combine**: Reactive state management
- **SwiftUI**: MVVM architecture with clean separation
- **UserDefaults**: Persistent timer memory

### Error Handling
```swift
guard motionManager.isAccelerometerAvailable else { return }
guard self.isRunning else { 
    timer.invalidate()
    return 
}
```

## Development Patterns

### Reactive State Management
```swift
@Published var currentSeconds: Int = 300 {
    didSet {
        // Automatic UI updates via Combine
        // Dynamic properties recalculate automatically
    }
}
```

### Safe Timer Management
```swift
timer?.invalidate()
timer = nil
// Always cleanup before creating new timers
```

### Animation Coordination
```swift
withAnimation(.easeInOut(duration: 0.3)) {
    timerViewModel.toggleTimer()
}
// Coordinate haptics with visual changes
```

## Usage Examples

### Basic Timer Setup
```swift
let viewModel = TimerViewModel()
viewModel.adjustTime(hours: 0, minutes: 20) // 25-minute total
viewModel.startTimer()
```

### Gesture Integration
```swift
// Simple +/- 1 minute adjustments
let minutes = location.y < midpoint ? 1 : -1
timerViewModel.adjustTime(hours: 0, minutes: minutes)
```

### Haptic Integration
```swift
// Different haptics for different actions
UIImpactFeedbackGenerator(style: .light).impactOccurred() // Adjustments
playStartTimerCrescendo() // Starting timer
UINotificationFeedbackGenerator().notificationOccurred(.success) // Completion
```

## Key Improvements from V1

1. **Added manual time input** - Single tap numbers for direct entry with live weight preview
2. **Enhanced touch targets** - Expanded number area (160px) with precise gesture zones
3. **Unit display control** - Tap units to cycle between auto/seconds/minutes/hours
4. **Real-time weight updates** - Font weight changes instantly during manual input
5. **Smart value pre-population** - Shows current time in input field until editing
6. **Improved gesture separation** - Distinct areas for +/- vs manual input
7. **Persistent unit preferences** - Remembers display format across sessions
8. **Keyboard integration** - Number pad with Done button and proper dismissal
9. **Consistent visual positioning** - No UI shifts between input and display modes
10. **Enhanced haptic feedback** - Light confirmation for manual input actions

## Best Practices

1. Always prepare haptic generators for lower latency
2. Use session-based progress for accurate tracking
3. Implement proper cleanup for timers and observers
4. Coordinate animations with haptic feedback
5. Test all gesture thresholds for natural feel
6. Handle edge cases gracefully
7. Save state immediately after changes

This documentation provides complete coverage of StartAgain's sophisticated timer implementation, suitable for developer reference or technical integration guides.
