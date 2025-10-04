import SwiftUI

// MARK: - Today's Expenses Popup View
struct TodayExpensesView: View {
    let expenses: [Expense]
    @ObservedObject var dataManager: BudgetDataManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExpenseForDetail: Expense? = nil
    @State private var selectedCardID: String? = nil
    @State private var selectedCategoryForDetail: CustomCategory? = nil
    @State private var showingCategoryDetail = false

    // MARK: - Insights Calculations
    private var todaySpent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private var dailyBudget: Double {
        guard let budget = dataManager.budget else { return 0 }
        switch budget.period {
        case .daily:
            return budget.amount
        case .weekly:
            return budget.amount / 7
        case .monthly:
            return budget.amount / 30
        case .yearly:
            return budget.amount / 365
        }
    }

    private var trendValue: String {
        // Calculate yesterday's spending for comparison
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        let yesterdayExpenses = dataManager.expenses.filter {
            calendar.isDate($0.date, inSameDayAs: yesterday)
        }
        let yesterdaySpent = yesterdayExpenses.reduce(0) { $0 + $1.amount }

        let difference = todaySpent - yesterdaySpent
        let prefix = difference >= 0 ? "+" : "-"
        return "\(prefix)\(abs(difference).formattedCurrency())"
    }

    private var trendSubtitle: String {
        return "Vs yesterday"
    }

    private var topCategoryValue: String {
        guard !expenses.isEmpty else { return "$0" }

        let categoryTotals = Dictionary(grouping: expenses, by: { $0.effectiveCategory.name })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }

        if let topCategory = categoryTotals.max(by: { $0.value < $1.value }) {
            return topCategory.value.formattedCurrency()
        }
        return "$0"
    }

    private var topCategorySubtitle: String {
        guard !expenses.isEmpty else { return "No expenses" }

        let categoryTotals = Dictionary(grouping: expenses, by: { $0.effectiveCategory.name })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }

        if let topCategory = categoryTotals.max(by: { $0.value < $1.value }) {
            return topCategory.key
        }
        return "No data"
    }

    private var biggestPurchaseValue: String {
        guard !expenses.isEmpty else { return "$0" }

        if let biggestExpense = expenses.max(by: { $0.amount < $1.amount }) {
            return biggestExpense.amount.formattedCurrency()
        }
        return "$0"
    }

    private var biggestPurchaseSubtitle: String {
        guard !expenses.isEmpty else { return "No purchases" }

        if let biggestExpense = expenses.max(by: { $0.amount < $1.amount }) {
            let note = biggestExpense.note.isEmpty ? "No description" : biggestExpense.note
            return note.count > 20 ? String(note.prefix(20)) + "..." : note
        }
        return "No data"
    }

    private var streakValue: String {
        let isUnderBudget = todaySpent <= dailyBudget
        let streak = isUnderBudget ? calculateUnderBudgetStreak() : calculateOverBudgetStreak()
        return "\(streak) day\(streak == 1 ? "" : "s")"
    }

    private var streakSubtitle: String {
        let isUnderBudget = todaySpent <= dailyBudget
        return isUnderBudget ? "Under budget" : "Over budget"
    }

    private func calculateUnderBudgetStreak() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var currentDate = today

        // Check today first
        let todayExpenses = dataManager.expenses.filter {
            calendar.isDate($0.date, inSameDayAs: currentDate)
        }
        let todayTotal = todayExpenses.reduce(0) { $0 + $1.amount }

        if todayTotal <= dailyBudget {
            streak += 1
        } else {
            return 0
        }

        // Check previous days
        for _ in 1...6 { // Check up to 7 days total
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            let dayExpenses = dataManager.expenses.filter {
                calendar.isDate($0.date, inSameDayAs: currentDate)
            }
            let dayTotal = dayExpenses.reduce(0) { $0 + $1.amount }

            if dayTotal <= dailyBudget {
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    private func calculateOverBudgetStreak() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var currentDate = today

        // Check today first
        let todayExpenses = dataManager.expenses.filter {
            calendar.isDate($0.date, inSameDayAs: currentDate)
        }
        let todayTotal = todayExpenses.reduce(0) { $0 + $1.amount }

        if todayTotal > dailyBudget {
            streak += 1
        } else {
            return 0
        }

        // Check previous days
        for _ in 1...6 { // Check up to 7 days total
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            let dayExpenses = dataManager.expenses.filter {
                calendar.isDate($0.date, inSameDayAs: currentDate)
            }
            let dayTotal = dayExpenses.reduce(0) { $0 + $1.amount }

            if dayTotal > dailyBudget {
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.colBackground.ignoresSafeArea(.all)

                ScrollView {
                    LazyVStack(spacing: 16) {
                        // MARK: - Insights Section
                        VStack(spacing: 20) {
                            // Insights header
                            HStack {
                                Text("Insights")
                                    .font(.title2)
                                    .fontWeight(.bold)

                                Spacer()
                            }

                            // Insights grid
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                                UnifiedStatCard(
                                    title: "Trend",
                                    value: trendValue,
                                    subtitle: trendSubtitle,
                                    icon: "chart.line.downtrend.xyaxis",
                                    color: .colAccent,
                                    isSelected: selectedCardID == "trend",
                                    onTap: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            selectedCardID = selectedCardID == "trend" ? nil : "trend"
                                        }
                                    }
                                )

                                UnifiedStatCard(
                                    title: "Top Category",
                                    value: topCategoryValue,
                                    subtitle: topCategorySubtitle,
                                    icon: "fork.knife",
                                    color: .colAccent,
                                    isSelected: selectedCardID == "top_category",
                                    onTap: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            selectedCardID = selectedCardID == "top_category" ? nil : "top_category"
                                        }
                                    }
                                )

                                UnifiedStatCard(
                                    title: "Biggest Buy",
                                    value: biggestPurchaseValue,
                                    subtitle: biggestPurchaseSubtitle,
                                    icon: "banknote",
                                    color: .colAccent,
                                    isSelected: selectedCardID == "biggest_purchase",
                                    onTap: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            selectedCardID = selectedCardID == "biggest_purchase" ? nil : "biggest_purchase"
                                        }
                                    }
                                )

                                UnifiedStatCard(
                                    title: "Streak",
                                    value: streakValue,
                                    subtitle: streakSubtitle,
                                    icon: "bolt.fill",
                                    color: .colAccent,
                                    isSelected: selectedCardID == "streak",
                                    onTap: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            selectedCardID = selectedCardID == "streak" ? nil : "streak"
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.colCardBackground)
                                .shadow(color: themeManager.currentTheme == .midnight ? .white.opacity(0.05) : .black.opacity(0.12), radius: 12, x: 0, y: 6)
                        )
                        .padding(.horizontal)

                        // MARK: - Expenses List
                        LazyVStack(spacing: 16) {
                            ForEach(expenses.sorted(by: { $0.date > $1.date }), id: \.id) { expense in
                                HStack(spacing: 12) {
                                    Image(systemName: expense.effectiveCategory.icon)
                                        .font(.title2)
                                        .foregroundColor(expense.effectiveCategory.color)
                                        .frame(width: 24, height: 24)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(expense.note.isEmpty ? "No note" : expense.note)
                                            .font(.body)
                                            .fontWeight(.medium)
                                            .foregroundColor(.colPrimaryText)
                                            .multilineTextAlignment(.leading)

                                        HStack {
                                            Text(expense.effectiveCategory.name)
                                                .font(.caption)
                                                .foregroundColor(.colSecondaryText)

                                            Text("•")
                                                .font(.caption)
                                                .foregroundColor(.colSecondaryText)

                                            Text(expense.date.formatted(date: .omitted, time: .shortened))
                                                .font(.caption)
                                                .foregroundColor(.colSecondaryText)
                                        }
                                    }

                                    Spacer()

                                    Text(expense.amount.formattedCurrency())
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.colPrimaryText)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.colCardBackground)
                                        .shadow(color: themeManager.currentTheme == .midnight ? .white.opacity(0.03) : .black.opacity(0.08), radius: 6, x: 0, y: 3)
                                )
                                .onTapGesture {
                                    selectedCategoryForDetail = expense.effectiveCategory
                                    showingCategoryDetail = true
                                }
                            }
                        }
                        .padding(.horizontal)

                        // Bottom padding for safe scrolling
                        Color.clear.frame(height: 100)
                    }
                    .padding(.top, 16)
                }
                .background(Color.colBackground)
            }
            .navigationTitle("Today's Expenses")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.colBackButtonIcon)
                    }
                }
            }
        }
        .sheet(item: $selectedExpenseForDetail) { expense in
            ZStack {
                Color.colBackground.ignoresSafeArea(.all)
                ExpenseDetailView(dataManager: dataManager, expense: expense)
            }
        }
        .sheet(isPresented: $showingCategoryDetail) {
            CircleExpansionView(
                dataManager: dataManager,
                initialCategory: selectedCategoryForDetail
            )
        }
    }
}
