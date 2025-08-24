//
//  StatusIndicatorView.swift
//  StartAgain
//
//  Created by Adam Agostino on 8/22/25.
//

import SwiftUI

struct StatusIndicatorView: View {
    let isRunning: Bool
    let isPaused: Bool
    
    var body: some View {
        HStack(spacing: 20) {
            if isRunning {
                Text("long press to pause")
                    .font(.system(size: 14, weight: .light, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .tracking(2)
            } else if isPaused {
                // Paused indicator with adjustment hint
                VStack(spacing: 6) {
                    Text("paused")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.black.opacity(0.8))
                        .tracking(2)
                    
                    VStack(spacing: 4) {
                        Text("long press to resume")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.black.opacity(0.7))
                            .tracking(1)
                        
                        Text("shake to cancel")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(.black.opacity(0.7))
                            .tracking(0.5)
                    }
                }
            } else {
                // Ready to start - hints about controls
                VStack(spacing: 4) {
                    Text("long press to start")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.black.opacity(0.6))
                        .tracking(1)
                    
                    Text("tap time to input")
                        .font(.system(size: 11, weight: .light, design: .rounded))
                        .foregroundColor(.black.opacity(0.4))
                        .tracking(0.5)
                }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: isRunning)
        .animation(.easeInOut(duration: 0.4), value: isPaused)
    }
}

#Preview {
    VStack(spacing: 40) {
        StatusIndicatorView(isRunning: true, isPaused: false)
            .padding()
            .background(Color.black)
        
        StatusIndicatorView(isRunning: false, isPaused: true)
            .padding()
            .background(Color.white)
        
        StatusIndicatorView(isRunning: false, isPaused: false)
            .padding()
            .background(Color.white)
    }
}
