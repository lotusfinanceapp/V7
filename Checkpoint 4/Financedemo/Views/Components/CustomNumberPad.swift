import SwiftUI

// MARK: - Custom Number Pad Component
struct CustomNumberPad: View {
    @Binding var text: String
    @Binding var isPresented: Bool
    let onDismiss: () -> Void

    @State private var slideOffset: CGFloat = 500
    @State private var deleteTimer: Timer?
    @State private var pressedButton: String? = nil

    private let numbers = [
        ["1", "2", "3", "⌫"],
        ["4", "5", "6", ""],
        ["7", "8", "9", ""],
        [".", "0", "🗑️", "✓"]
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background overlay
                Color.black.opacity(0.2)
                    .onTapGesture {
                        dismissPad()
                    }

                VStack(spacing: 0) {
                    Spacer()

                    // Number pad container
                    VStack(spacing: 0) {
                    // Current amount display
                    HStack {
                        Text("$")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.colSecondaryText)
                            .background(Color.clear)

                        Text(text.isEmpty ? "0.00" : text)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.colPrimaryText)
                            .animation(.easeInOut(duration: 0.2), value: text)

                        Spacer()
                    }
                    .allowsHitTesting(false)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.colCardBackground)

                    // Number buttons grid (4x3)
                    VStack(spacing: 12) {
                        ForEach(Array(numbers.enumerated()), id: \.offset) { rowIndex, row in
                            HStack(spacing: 12) {
                                ForEach(Array(row.enumerated()), id: \.offset) { colIndex, number in
                                    if number.isEmpty {
                                        // Empty space
                                        Spacer()
                                            .frame(width: 60, height: 60)
                                    } else {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(getButtonColor(for: number))
                                                .frame(width: 60, height: 60)

                                            if number == "⌫" {
                                                Image(systemName: "delete.left")
                                                    .font(.title3)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.colPrimaryText)
                                            } else if number == "🗑️" {
                                                Image(systemName: "trash")
                                                    .font(.title3)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.red)
                                            } else if number == "✓" {
                                                Image(systemName: "checkmark")
                                                    .font(.title3)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.white)
                                            } else {
                                                Text(number)
                                                    .font(.title3)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.colPrimaryText)
                                            }
                                        }
                                        .scaleEffect(pressedButton == number ? 0.9 : 1.0)
                                        .opacity(pressedButton == number ? 0.7 : 1.0)
                                        .animation(.easeInOut(duration: 0.15), value: pressedButton == number)
                                        .onTapGesture {
                                            buttonTapped(number)
                                        }
                                        .onLongPressGesture(minimumDuration: 0.5, maximumDistance: 50) {
                                            // Long press completed - start continuous delete
                                            if number == "⌫" {
                                                startContinuousDelete()
                                            }
                                        } onPressingChanged: { pressing in
                                            if pressing {
                                                pressedButton = number
                                            } else {
                                                pressedButton = nil
                                                if number == "⌫" {
                                                    // Always stop when finger is lifted
                                                    stopContinuousDelete()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .padding(.bottom, max(20, geometry.safeAreaInsets.bottom + 10))
                }
                .background(Color.colCardBackground)
                .cornerRadius(16, corners: [.topLeft, .topRight])
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                .offset(y: slideOffset)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: slideOffset)
                }
            }
        }
        .ignoresSafeArea(.all)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                slideOffset = 0
            }
        }
    }

    private func buttonTapped(_ number: String) {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()

        switch number {
        case "⌫":
            if !text.isEmpty {
                text.removeLast()
            }
        case "🗑️":
            text = ""
        case "✓":
            dismissPad()
        case ".":
            if !text.contains(".") {
                if text.isEmpty {
                    text = "0."
                } else {
                    text += "."
                }
            }
        default:
            // Limit to reasonable length and decimal places
            if text.contains(".") {
                let parts = text.split(separator: ".")
                if parts.count > 1 && parts[1].count >= 2 {
                    return // Already have 2 decimal places
                }
            }

            if text.count < 10 { // Reasonable limit
                if text == "0" && number != "." {
                    text = number
                } else {
                    text += number
                }
            }
        }
    }

    private func getButtonColor(for number: String) -> Color {
        switch number {
        case "✓":
            return .colAccent
        case "🗑️":
            return Color.red.opacity(0.1)
        case "⌫":
            return Color.colSecondaryText.opacity(0.1)
        default:
            return Color.colInputBackground
        }
    }

    private func startContinuousDelete() {
        guard text.count > 0 else { return }

        // Provide haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()

        // Delete first character immediately
        if !text.isEmpty {
            text.removeLast()
        }

        // Start timer for continuous deletion
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if !text.isEmpty {
                text.removeLast()
                // Light haptic feedback for each deletion
                let softFeedback = UIImpactFeedbackGenerator(style: .light)
                softFeedback.impactOccurred()
            } else {
                stopContinuousDelete()
            }
        }
    }

    private func stopContinuousDelete() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }

    private func dismissPad() {
        stopContinuousDelete() // Stop any ongoing deletion

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            slideOffset = 500
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            isPresented = false
            onDismiss()
        }
    }
}

// MARK: - Custom Button Style
struct NumberPadButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
struct CustomNumberPad_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.colBackground.ignoresSafeArea()

            CustomNumberPad(
                text: .constant("123.45"),
                isPresented: .constant(true),
                onDismiss: {}
            )
        }
    }
}