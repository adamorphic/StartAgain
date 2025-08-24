# StartAgain ⏱️

A sophisticated minimalist countdown timer for iOS with intelligent gestures, dynamic typography, manual input, and persistent memory.

## Features

### Intelligent Gesture Controls
- **Single Tap**: Upper screen +1 min, lower screen -1 min
- **Tap Numbers**: Manual time input with live font weight preview
- **Tap Units**: Cycle display format (auto/seconds/minutes/hours)
- **Long Press**: Start, pause, or resume timer
- **Shake to Cancel**: Reset timer when paused

### Manual Time Input
- **Expanded Touch Area**: Easy number selection with extended targets
- **Live Preview**: Font weight updates as you type
- **Current Value Display**: Shows existing time until editing
- **Smart Pre-population**: Paused timers show current value

### Dynamic Typography System  
- **9 Font Weight Levels**: Typography gets bolder as time increases
- **Smart Scaling**: 0-30s ultralight → 60+ min black weight
- **Consistent Design**: 120pt size, 320px ring for all timers
- **Real-time Updates**: Weight changes instantly during input

### Unit Display Control
- **Tap to Cycle**: Switch between seconds/minutes/hours/auto
- **Auto Mode**: Context-aware formatting based on time length
- **Fixed Mode**: Lock to specific unit regardless of duration
- **Persistent Setting**: Remembers unit preference

### Sophisticated Visual States
- **Running**: Pure black background with white progress ring
- **Paused**: Pulsing grey background (breathing effect)
- **Stopped**: Clean white background for setup

### Advanced Haptic Feedback
- **Crescendo Start**: Musical haptic buildup when starting
- **Contextual Feedback**: Different haptics for different actions
- **Input Confirmation**: Light feedback for manual entry
- **Professional Polish**: Prepared generators for low latency

### Persistent Memory
- **Remembers Last Timer**: App opens with your previous setting
- **Instant Save**: Every adjustment automatically saved
- **Survives Restarts**: Timer preference persists across sessions
- **Unit Persistence**: Display format preferences maintained

### Smart Time Display
- **Context-Aware Formatting**: Shows minutes, hours:minutes, or seconds
- **Perfect Centering**: All numbers stay centered in progress ring
- **Session Progress**: Accurate progress tracking with time adjustments
- **Manual Override**: Force specific unit display when needed

## Technical Highlights

- **SwiftUI + Combine**: Reactive MVVM architecture
- **CoreMotion Integration**: Shake detection with 2.5g threshold  
- **60fps Animations**: Optimized easing curves and spring physics
- **Battery Efficient**: Smart timer management and haptic optimization
- **iOS 17.0+ Target**: Modern SwiftUI features and APIs

## User Experience Philosophy

StartAgain transforms a simple countdown into an elegant, tactile experience:

- **Visual Weight = Time Weight**: Longer timers get heavier typography
- **Intuitive Touch Areas**: Distinct zones for different interactions
- **Live Input Feedback**: Real-time weight preview during manual entry
- **Persistent Intelligence**: App learns and remembers your preferences
- **Sophisticated Feedback**: Every interaction feels intentional and polished

## Installation

Clone the repository and open in Xcode 15+:

```bash
git clone https://github.com/username/StartAgain.git
cd StartAgain
open StartAgain.xcodeproj
```

## Architecture Overview

### Core Components
- **TimerViewModel**: State management with persistent storage
- **ContentView**: Gesture handling and UI orchestration  
- **TimeDisplayView**: Dynamic typography and ring rendering
- **ShakeDetector**: CoreMotion-based gesture recognition
- **StatusIndicatorView**: Context-aware user guidance

### Key Design Patterns
- **Reactive State**: `@Published` properties drive UI updates
- **Gesture Coordination**: Unified gesture system with haptic feedback
- **Progressive Enhancement**: Features scale with user expertise
- **Graceful Degradation**: Robust error handling and edge cases

See [DOCUMENTATION.md](DOCUMENTATION.md) for complete technical reference.
