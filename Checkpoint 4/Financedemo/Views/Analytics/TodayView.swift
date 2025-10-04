import SwiftUI

// MARK: - Today View Component
struct TodayView: View {
    @ObservedObject var dataManager: BudgetDataManager
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var categoryManager = CategoryManager()
    @State private var showingSpendingGraph = false
    @State private var showingTodayExpenses = false
    @State private var currentDate = Date()
    @State private var timer: Timer?

    private var todayExpenses: [Expense] {
        let today = Calendar.current.startOfDay(for: currentDate)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) ?? today
        return dataManager.expenses.filter { expense in
            expense.date >= today && expense.date < tomorrow
        }
    }

    private var todaySpending: Double {
        todayExpenses.reduce(0) { $0 + $1.amount }
    }

    private var dailyBudgetTarget: Double? {
        guard let budget = dataManager.budget else { return nil }
        switch budget.period {
        case .daily:
            return budget.amount
        case .weekly:
            return budget.amount / 7
        case .monthly:
            return budget.amount / 30.44
        case .yearly:
            return budget.amount / 365
        }
    }

    private var completionPercentage: Int {
        guard let dailyTarget = dailyBudgetTarget, dailyTarget > 0 else { return 0 }
        let percentage = (todaySpending / dailyTarget) * 100
        return min(Int(percentage), 100)
    }

    private var cardColor: Color {
        guard let dailyTarget = dailyBudgetTarget, dailyTarget > 0 else {
            return Color.yellow.opacity(0.9)
        }
        let ratio = todaySpending / dailyTarget
        if ratio <= 0.6 {
            return Color.green.opacity(0.9)
        } else if ratio <= 1.0 {
            return Color.yellow.opacity(0.9)
        } else {
            return Color.red.opacity(0.9)
        }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Main card content - on the left, centered vertically
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Daily")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)

                    HStack(spacing: 4) {
                        Text("\(todayExpenses.count)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                        Text("transaction\(todayExpenses.count == 1 ? "" : "s") completed")
                            .font(.system(size: 15))
                            .foregroundColor(.black.opacity(0.7))
                    }
                }
                .padding(.leading, 24)

                Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(cardColor)
            )

            // Right side - Circular percentage indicator
            ZStack {
                // Background circle (lighter)
                Circle()
                    .stroke(Color.black.opacity(0.1), lineWidth: 10)
                    .frame(width: 90, height: 90)

                // Progress circle (thick black stroke)
                Circle()
                    .trim(from: 0, to: CGFloat(completionPercentage) / 100)
                    .stroke(Color.black, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(-90))

                // Percentage text
                Text("\(completionPercentage)%")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
            }
            .padding(.trailing, 20)
            .padding(.top, 20)
        }
        .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
        .onTapGesture {
            showingTodayExpenses = true
        }
        .sheet(isPresented: $showingSpendingGraph) {
            SpendingGraphView(dataManager: dataManager, initialSelectedIndex: 6)
        }
        .sheet(isPresented: $showingTodayExpenses) {
            TodayExpensesView(expenses: todayExpenses, dataManager: dataManager)
        }
        .onAppear {
            startDateUpdateTimer()
        }
        .onDisappear {
            stopDateUpdateTimer()
        }
    }

    private func startDateUpdateTimer() {
        stopDateUpdateTimer()

        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            let newDate = Date()
            let currentDay = Calendar.current.startOfDay(for: currentDate)
            let newDay = Calendar.current.startOfDay(for: newDate)

            if currentDay != newDay {
                currentDate = newDate
            }
        }
    }

    private func stopDateUpdateTimer() {
        timer?.invalidate()
        timer = nil
    }
}

// MARK: - Lotus Health View with SF Symbol
struct LotusHealthView: View {
    let spendingRatio: Double

    private var lotusState: LotusState {
        if spendingRatio <= 0.6 {
            return .healthy
        } else if spendingRatio <= 1.0 {
            return .warning
        } else {
            return .overspent
        }
    }

    private enum LotusState {
        case healthy, warning, overspent

        var color: Color {
            switch self {
            case .healthy: return .green
            case .warning: return .orange
            case .overspent: return .red
            }
        }

        var scale: Double {
            switch self {
            case .healthy: return 1.0
            case .warning: return 0.85
            case .overspent: return 0.7
            }
        }

        var opacity: Double {
            switch self {
            case .healthy: return 1.0
            case .warning: return 0.8
            case .overspent: return 0.6
            }
        }
    }

    var body: some View {
        Image(systemName: "leaf.fill")
            .font(.system(size: 32))
            .foregroundColor(lotusState.color)
            .scaleEffect(lotusState.scale)
            .opacity(lotusState.opacity)
            .animation(.easeInOut(duration: 1.5), value: lotusState.scale)
            .animation(.easeInOut(duration: 1.5), value: lotusState.opacity)
            .animation(.easeInOut(duration: 1.5), value: lotusState.color)
    }
}
