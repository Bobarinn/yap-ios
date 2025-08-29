//
//  ContentView.swift
//  Xophie
//
//  Created by Kolade Abobarin on 23/08/2025.
//

import SwiftUI

enum AppPhase { case idle, connecting, inCall }

struct ContentView: View {
  @StateObject private var vm = CallViewModel()
  @EnvironmentObject private var notificationHandler: NotificationHandler

  var body: some View {
    Group {
      switch vm.phase {
      case .idle:
        StartView(vm: vm)
      case .connecting:
        VStack(spacing: 12) {
          ProgressView()
          Text("Connecting…").font(.headline)
          Button("Cancel") { Task { await vm.leave() } }.buttonStyle(.bordered)
        }
        .padding()
      case .inCall:
        CallView(vm: vm)
      }
    }
    .onReceive(NotificationCenter.default.publisher(for: .endSession)) { _ in
      Task { await vm.leave() }
    }
  }
}

// MARK: - Start (picker + start button)
private struct StartView: View {
  @ObservedObject var vm: CallViewModel
  @State private var showPicker = false

  var body: some View {
    VStack(spacing: 24) {
      Text("Xophie").font(.largeTitle).bold()

      Button {
        showPicker.toggle()
      } label: {
        HStack {
          Text(vm.scenario.displayName)
          Spacer()
          Image(systemName: "chevron.up.chevron.down")
        }
        .padding()
        .frame(maxWidth: 320)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
      }

      Button {
        Task { await vm.startSession() }
      } label: {
        Text("Start")
          .frame(maxWidth: .infinity).padding(.vertical, 14)
      }
      .frame(maxWidth: 320)
      .buttonStyle(.borderedProminent)

      Text("Pick a scenario, then Start.\nThe agent's system instructions are set from your selection.")
        .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
    }
    .padding()
    .sheet(isPresented: $showPicker) {
      ScenarioPicker(selected: $vm.scenario)
        .presentationDetents([.fraction(0.5), .large])
    }
  }
}

private struct ScenarioPicker: View {
  @Binding var selected: Scenario
  var body: some View {
    NavigationStack {
      List {
        ForEach(Scenario.allCases, id: \.self) { s in
          HStack {
            Text(s.displayName)
            Spacer()
            if s == selected { Image(systemName: "checkmark") }
          }
          .contentShape(Rectangle())
          .onTapGesture { selected = s }
        }
      }
      .navigationTitle("Select Scenario")
    }
  }
}

// MARK: - In‑Call screen (gradient circle + end "X" button)
private struct CallView: View {
  @ObservedObject var vm: CallViewModel

  var body: some View {
    ZStack(alignment: .bottom) {
      VStack { Spacer() }
      // center circle visual with animation
      ZStack {
        AnimatedGradientCircle(isAISpeaking: vm.isAISpeaking)
          .frame(width: 260, height: 260)
          .shadow(radius: 16, y: 8)
        
        // Elapsed time overlay
        VStack(spacing: 8) {
          Text(timeString(vm.elapsedSeconds))
            .font(.system(size: 32, weight: .medium, design: .monospaced))
            .foregroundStyle(.primary)
          
          Text(vm.scenario.displayName)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
      }
      .frame(maxHeight: .infinity, alignment: .center)

      // End button
      Button {
        Task { await vm.leave() }
      } label: {
        Image(systemName: "xmark.circle.fill")
          .font(.system(size: 44, weight: .semibold))
      }
      .tint(.primary)
      .padding(.bottom, 40)
    }
    .ignoresSafeArea(edges: .bottom)
  }
  
  private func timeString(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let remainingSeconds = seconds % 60
    return String(format: "%d:%02d", minutes, remainingSeconds)
  }
}

// Visual like your screenshot (simple gradient blend) with AI speaking animation
private struct AnimatedGradientCircle: View {
  let isAISpeaking: Bool
  @State private var animationPhase: CGFloat = 0
  
  var body: some View {
    Circle()
      .fill(
        RadialGradient(
          gradient: Gradient(colors: [
            Color.white.opacity(0.9),
            Color(red: 0.75, green: 0.90, blue: 1.0),
            Color(red: 0.20, green: 0.60, blue: 1.0)
          ]),
          center: .topLeading,
          startRadius: 10,
          endRadius: 200
        )
      )
      .overlay(
        // Animated rings when AI is speaking
        ZStack {
          if isAISpeaking {
            ForEach(0..<3, id: \.self) { index in
              Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                .scaleEffect(1.0 + CGFloat(index) * 0.2 + animationPhase)
                .opacity(1.0 - animationPhase)
                .animation(
                  .easeOut(duration: 2.0)
                  .repeatForever(autoreverses: false)
                  .delay(Double(index) * 0.3),
                  value: animationPhase
                )
            }
          }
        }
      )
      .onAppear {
        if isAISpeaking {
          animationPhase = 1.0
        }
      }
      .onChange(of: isAISpeaking) { oldValue, newValue in
        if newValue {
          animationPhase = 1.0
        } else {
          animationPhase = 0.0
        }
      }
  }
}
