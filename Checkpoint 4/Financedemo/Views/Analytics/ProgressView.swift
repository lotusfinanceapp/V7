import SwiftUI

// MARK: - Progress Screen - BUDGET OVERVIEW AND STATISTICS
struct ProgressView: View {
    @ObservedObject var dataManager: BudgetDataManager
    @EnvironmentObject var themeManager: ThemeManager
    let isActiveTab: Bool
    @State private var showElements = false        // Controls entrance animations
    @State private var showingCategoryDetail = false
    @State private var selectedCategoryForDetail: CustomCategory? = nil
    @State private var selectedExpenseForDetail: Expense? = nil
    @State private var showingBudgetEdit = false
    @State private var showingSpendingView = false
    @State private var showingAllExpenses = false
    @State private var showingSpendingGraph = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 30) {
                if let budget = dataManager.budget {
                    // === TOP SPACING ===
                    Color.clear.frame(height: 80) // Space for fixed logo
                
                // === HEADER SECTION ===
                VStack(spacing: 15) {
                    // Chart icon (edit color with colChartIcon)
                    Image(systemName: "house.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.colChartIcon)
                        .opacity(showElements ? 1.0 : 0.0)
                        .scaleEffect(showElements ? 1.0 : 0.8)
                        .animation(.easeOut(duration: 0.6), value: showElements)
                    
                    // Main heading
                    Text("Budget Overview")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.colPrimaryText)
                }
                .opacity(showElements ? 1.0 : 0.0)
                .offset(y: showElements ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.1), value: showElements)
                
                // === TODAY VIEW ===
                TodayView(dataManager: dataManager)
                    .opacity(showElements ? 1.0 : 0.0)
                    .offset(y: showElements ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.15), value: showElements)
                
                // === BUDGET OVERVIEW CARD ===
                BudgetOverviewCard(dataManager: dataManager, showElements: showElements)
                .padding(.horizontal, 8)
               // .padding(.top, )
                .padding(.bottom, 17)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.colCardBackground)
                )
                .opacity(showElements ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.5).delay(0.2), value: showElements)
                .onTapGesture {
                    selectedCategoryForDetail = nil  // No specific category selected
                    showingCategoryDetail = true
                }
                    
                // === STATS CARDS SECTION WITH EXPLOSIVE ENTRANCE ===
                // Edit colors: colStatBudget, colStatSpent, colStatRemaining
                /* Remove these 3 for now
                 
                 VStack(spacing: 15) {
                    // Top row: Budget and Spent cards
                    HStack(spacing: 15) {
                        Button(action: {
                            showingBudgetEdit = true
                        }) {
                            StatCard(
                                title: "Budget",
                                value: budget.amount.formattedCurrency(),
                                color: .colStatBudget // Edit with colStatBudget
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .opacity(showElements ? 1.0 : 0.0)
                        .offset(y: showElements ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: showElements)
                        
                        Button(action: {
                            showingSpendingView = true
                        }) {
                            StatCard(
                                title: "Spent",
                                value: dataManager.totalSpent.formattedCurrency(),
                                color: .colStatSpent // Edit with colStatSpent
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .opacity(showElements ? 1.0 : 0.0)
                        .offset(y: showElements ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.2), value: showElements)
                    }
                    
                    // Bottom row: Remaining card (full width)
                    StatCard(
                        title: "Remaining",
                        value: dataManager.remainingAmount.formattedCurrency(),
                        color: .colStatRemaining // Edit with colStatRemaining
                    )
                    .opacity(showElements ? 1.0 : 0.0)
                    .offset(y: showElements ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.3), value: showElements)
                }
                    */
                // === RECENT EXPENSES LIST (shows last 3 expenses) ===
                if !dataManager.expenses.isEmpty {
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Recent Expenses")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.colPrimaryText)
                            
                            Spacer()
                            
                            // Modern See All button
                            Button(action: {
                                showingAllExpenses = true
                            }) {
                                HStack(spacing: 6) {
                                    Text("See All")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 16))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.colGradient2, .colGradient1]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: .colAccent.opacity(0.3), radius: 4, x: 0, y: 2)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        
                        // Group expenses by category for consistent styling
                        let recentExpenses = Array(dataManager.expenses.suffix(3).reversed())
                        let groupedExpenses = Dictionary(grouping: recentExpenses) { expense in
                            expense.effectiveCategory
                        }
                        
                        // Sort categories by total amount
                        let sortedCategories = Array(groupedExpenses.keys).sorted { category1, category2 in
                            let total1 = groupedExpenses[category1]?.reduce(0) { sum, expense in 
                                sum + expense.amount 
                            } ?? 0
                            let total2 = groupedExpenses[category2]?.reduce(0) { sum, expense in 
                                sum + expense.amount 
                            } ?? 0
                            return total1 > total2
                        }
                        
                        ForEach(sortedCategories, id: \.self) { category in
                            let categoryExpenses = groupedExpenses[category] ?? []
                            let categoryTotal = categoryExpenses.reduce(0) { sum, expense in 
                                sum + expense.amount 
                            }
                            
                            VStack(alignment: .leading, spacing: 10) {
                                // Category header with total
                                HStack(spacing: 12) {
                                    Image(systemName: category.icon)
                                        .font(.title3)
                                        .foregroundColor(category.color)
                                        .frame(width: 24, height: 24)
                                    
                                    Text(category.name)
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.colPrimaryText)
                                    
                                    Spacer()
                                    
                                    Text(categoryTotal.formattedCurrency())
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(category.color)
                                }
                                
                                // Individual expenses in this category
                                ForEach(categoryExpenses.sorted(by: { $0.date > $1.date }), id: \.id) { expense in
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text({
                                            let text = expense.note.isEmpty ? "No note" : expense.note
                                            return text.count > 26 ? String(text.prefix(26)) + "..." : text
                                        }())
                                            .font(.body)
                                            .foregroundColor(.colSecondaryText)

                                        HStack {
                                            Text("$\(expense.amount, specifier: "%.2f")")
                                                .font(.body)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.colPrimaryText)

                                            Spacer()

                                            Text(expense.date, style: .date)
                                                .font(.caption)
                                                .foregroundColor(.colSecondaryText)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 16)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(20)
                                    .onTapGesture {
                                        selectedCategoryForDetail = expense.effectiveCategory
                                        showingCategoryDetail = true
                                    }
                                }
                            }
                            .padding()
                            .background(Color.colCardBackground)
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.colCardBackground.opacity(0.7), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.top)
                }
                    
                
                } else {
                    // === NO BUDGET SET MESSAGE ===
                    Text("No budget set")
                        .font(.title)
                        .foregroundColor(.colEmptyStateText)
                        .padding(.top, 100)
                }
                
                // Add bottom padding for safe scrolling
                Color.clear.frame(height: 100)
            }
            .padding(.horizontal)
        }
        .background(Color.colBackground.ignoresSafeArea(.container, edges: .top))
        .onChange(of: isActiveTab) { isActive in
            if !isActive {
                // Tab switched away - reset after tiny delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    showElements = false
                }
            } else {
                // Tab became active - reset then animate in
                showElements = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation {
                        showElements = true
                    }
                }
            }
        }
        .onAppear {
            if isActiveTab {
                // Reset state immediately without animation
                showElements = false
                selectedExpenseForDetail = nil
                selectedCategoryForDetail = nil

                // Small delay to ensure clean reset, then animate in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    withAnimation {
                        showElements = true
                    }
                }

                // Set global background color to prevent white flashes during sheet transitions
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first {
                    window.backgroundColor = UIColor(Color.colBackground)
                }
            }
        }
        .sheet(item: $selectedExpenseForDetail, onDismiss: {
            // Explicitly clear the selected expense to prevent state issues
            selectedExpenseForDetail = nil
        }) { expense in
            ZStack {
                Color.colBackground.ignoresSafeArea(.all)
                ExpenseDetailView(dataManager: dataManager, expense: expense)
            }
        }
        .fullScreenCover(isPresented: $showingCategoryDetail, onDismiss: {
            // Clear the selected category when dismissed
            selectedCategoryForDetail = nil
        }) {
            CircleExpansionView(dataManager: dataManager, initialCategory: selectedCategoryForDetail, dateRange: nil, historicalBudget: nil)
        }
        .sheet(isPresented: $showingBudgetEdit) {
            BudgetEditView(dataManager: dataManager, isPresented: $showingBudgetEdit)
        }
        .sheet(isPresented: $showingSpendingView) {
            SpendingGraphView(dataManager: dataManager)
        }
        .sheet(isPresented: $showingAllExpenses) {
            AllExpensesView(dataManager: dataManager)
        }
        .sheet(isPresented: $showingSpendingGraph) {
            SpendingGraphView(dataManager: dataManager)
        }
    }
}

// MARK: - All Expenses View
struct AllExpensesView: View {
    @ObservedObject var dataManager: BudgetDataManager
    @StateObject private var categoryManager = CategoryManager()
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExpenseForDetail: Expense? = nil
    @State private var selectedCategoryForDetail: CustomCategory? = nil
    @State private var showingCategoryDetail = false
    @AppStorage("selectedTimeFrame") private var selectedTimeFrame: TimeFrame = .currentPeriod
    @State private var selectedCategories: [CustomCategory] = []
    @State private var showingCategoryPicker = false
    @State private var showingAmountFilter = false
    @AppStorage("minAmount") private var minAmount: String = ""
    @AppStorage("maxAmount") private var maxAmount: String = ""
    @State private var showingSortPicker = false
    @AppStorage("selectedSort") private var selectedSort: SortOption = .date
    @AppStorage("selectedCategoryIDs") private var selectedCategoryIDsString: String = ""
    @State private var isEditMode = false
    @State private var selectedExpenseForEdit: Expense? = nil
    
    enum SortOption: String, CaseIterable {
        case date = "Date"
        case category = "Category"
        case amount = "Amount"
        
        var icon: String {
            switch self {
            case .date: return "calendar"
            case .category: return "tag"
            case .amount: return "dollarsign"
            }
        }
    }
    
    enum TimeFrame: String, CaseIterable {
        case currentPeriod = "This Period"
        case all = "All Time"
        
        var icon: String {
            switch self {
            case .currentPeriod: return "calendar"
            case .all: return "clock.arrow.circlepath"
            }
        }
        
        var displayName: String {
            switch self {
            case .currentPeriod:
                guard let budget = BudgetDataManager().budget else { return "This Period" }
                switch budget.period {
                case .daily: return "Today"
                case .weekly: return "This Week"
                case .monthly: return "This Month"
                case .yearly: return "This Year"
                }
            case .all:
                return "All Time"
            }
        }
    }
    
    private var filteredExpenses: [Expense] {
        let baseExpenses = selectedTimeFrame == .currentPeriod ? dataManager.currentPeriodExpenses : dataManager.expenses
        
        var filtered = baseExpenses
        
        // Filter by categories
        if !selectedCategories.isEmpty {
            filtered = filtered.filter { expense in
                selectedCategories.contains { $0.id == expense.effectiveCategory.id }
            }
        }
        
        // Filter by amount range
        let minAmountValue = Double(minAmount) ?? 0
        let maxAmountValue = Double(maxAmount) ?? Double.greatestFiniteMagnitude
        
        if !minAmount.isEmpty || !maxAmount.isEmpty {
            filtered = filtered.filter { expense in
                expense.amount >= minAmountValue && expense.amount <= maxAmountValue
            }
        }
        
        return filtered
    }
    
    private var sortedExpenses: [Expense] {
        switch selectedSort {
        case .date:
            return filteredExpenses.sorted(by: { $0.date > $1.date })
        case .category:
            return filteredExpenses.sorted(by: { $0.effectiveCategory.name < $1.effectiveCategory.name })
        case .amount:
            return filteredExpenses.sorted(by: { $0.amount > $1.amount })
        }
    }
    
    private var availableCategories: [CustomCategory] {
        let allCategories = categoryManager.allCategories
        // Sort with starred categories first, then alphabetically
        return allCategories.sorted { (cat1, cat2) in
            if cat1.isStarred && !cat2.isStarred {
                return true
            } else if !cat1.isStarred && cat2.isStarred {
                return false
            } else {
                return cat1.name < cat2.name
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with view switcher and filter
                VStack(spacing: 16) {
                    // Main view switcher (not a filter)
                    HStack(spacing: 0) {
                        ForEach(TimeFrame.allCases, id: \.self) { timeFrame in
                            Button(action: {
                                selectedTimeFrame = timeFrame
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: timeFrame.icon)
                                        .font(.subheadline)
                                    
                                    Text(timeFrame == .currentPeriod ? (dataManager.budget?.period == .daily ? "Today" : dataManager.budget?.period == .weekly ? "This Week" : dataManager.budget?.period == .monthly ? "This Month" : dataManager.budget?.period == .yearly ? "This Year" : "This Period") : timeFrame.rawValue)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(selectedTimeFrame == timeFrame ? .white : .colPrimaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(selectedTimeFrame == timeFrame ? Color.colAccent : Color.clear)
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.colCardBackground)
                    )
                    
                    // Controls row
                    HStack {
                        // Sort button
                        Button(action: {
                            showingSortPicker = true
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.arrow.down")
                                    .font(.caption)
                                    .foregroundColor(.colAccent)
                                
                                Text(selectedSort.rawValue)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.colAccent)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Spacer()
                        
                        HStack(spacing: 8) {
                            // Category filter button
                            if !availableCategories.isEmpty {
                                Button(action: {
                                    showingCategoryPicker = true
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "tag.circle")
                                            .font(.subheadline)
                                            .foregroundColor(.colSecondaryText)
                                        
                                        if !selectedCategories.isEmpty {
                                            if selectedCategories.count == 1 {
                                                Text(selectedCategories.first!.name)
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.colPrimaryText)
                                            } else {
                                                Text("\(selectedCategories.count) categories")
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.colPrimaryText)
                                            }
                                        } else {
                                            Text("Category")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                                .foregroundColor(.colSecondaryText)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(!selectedCategories.isEmpty ? Color.colAccent.opacity(0.15) : Color.colCardBackground)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(!selectedCategories.isEmpty ? Color.colAccent.opacity(0.3) : Color.colAccent.opacity(0.2), lineWidth: 1)
                                            )
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            // Amount filter button
                            Button(action: {
                                showingAmountFilter = true
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "dollarsign.circle")
                                        .font(.subheadline)
                                        .foregroundColor(.colSecondaryText)
                                    
                                    if !minAmount.isEmpty || !maxAmount.isEmpty {
                                        let rangeText = {
                                            func simplifyNumber(_ numStr: String) -> String {
                                                guard let num = Double(numStr) else { return numStr }
                                                if num >= 1000000 {
                                                    return String(format: "%.1fM", num / 1000000).replacingOccurrences(of: ".0", with: "")
                                                } else if num >= 1000 {
                                                    return String(format: "%.1fK", num / 1000).replacingOccurrences(of: ".0", with: "")
                                                } else {
                                                    return String(format: "%.0f", num)
                                                }
                                            }
                                            
                                            if !minAmount.isEmpty && !maxAmount.isEmpty {
                                                return "$\(simplifyNumber(minAmount))-$\(simplifyNumber(maxAmount))"
                                            } else if !minAmount.isEmpty {
                                                return ">$\(simplifyNumber(minAmount))"
                                            } else {
                                                return "<$\(simplifyNumber(maxAmount))"
                                            }
                                        }()
                                        Text(rangeText)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.colPrimaryText)
                                    } else {
                                        Text("Amount")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.colSecondaryText)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill((!minAmount.isEmpty || !maxAmount.isEmpty) ? Color.colAccent.opacity(0.15) : Color.colCardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke((!minAmount.isEmpty || !maxAmount.isEmpty) ? Color.colAccent.opacity(0.3) : Color.colAccent.opacity(0.2), lineWidth: 1)
                                        )
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.colBackground)
                
                Rectangle()
                    .fill(Color.colAccent.opacity(0.1))
                    .frame(height: 1)
                
                // Content
                ScrollView {
                    if filteredExpenses.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: !selectedCategories.isEmpty ? "tray" : "receipt")
                                .font(.system(size: 50, weight: .ultraLight))
                                .foregroundColor(.colSecondaryText.opacity(0.6))
                            
                            VStack(spacing: 8) {
                                Text(!selectedCategories.isEmpty ? "No expenses in selected categories" : "No expenses found")
                                    .font(.headline)
                                    .foregroundColor(.colPrimaryText)
                                
                                Text(!selectedCategories.isEmpty ? "Try selecting different categories" : "Start tracking your spending")
                                    .font(.body)
                                    .foregroundColor(.colSecondaryText)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.top, 80)
                    } else {
                        LazyVStack(spacing: 0) {
                            if selectedSort == .date {
                                // Group expenses by month when sorting by date
                                let groupedByMonth = Dictionary(grouping: sortedExpenses) { expense in
                                    Calendar.current.dateInterval(of: .month, for: expense.date)?.start ?? expense.date
                                }
                                
                                let sortedMonths = groupedByMonth.keys.sorted(by: >)
                            
                            ForEach(sortedMonths, id: \.self) { monthStart in
                                let monthExpenses = groupedByMonth[monthStart] ?? []
                                
                                VStack(spacing: 0) {
                                    // Month header
                                    HStack {
                                        Text(monthStart, format: .dateTime.month(.wide).year())
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.colPrimaryText)
                                        
                                        Spacer()
                                        
                                        Text(monthExpenses.reduce(0) { $0 + $1.amount }.formattedCurrency())
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.colSecondaryText)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.top, sortedMonths.first == monthStart ? 8 : 20)
                                    .padding(.bottom, 12)
                                    
                                    // Top border line
                                    Rectangle()
                                        .fill(Color.colAccent.opacity(0.2))
                                        .frame(height: 1)
                                        .padding(.horizontal, 20)
                                    
                                    // Month expenses
                                    ForEach(monthExpenses.sorted(by: { $0.date > $1.date }), id: \.id) { expense in
                                        ExpenseRowView(expense: expense, dataManager: dataManager, selectedExpenseForDetail: $selectedExpenseForDetail, selectedExpenseForEdit: $selectedExpenseForEdit, selectedCategoryForDetail: $selectedCategoryForDetail, showingCategoryDetail: $showingCategoryDetail, isEditMode: isEditMode)
                                    }
                                    
                                    // Bottom border line
                                    Rectangle()
                                        .fill(Color.colAccent.opacity(0.2))
                                        .frame(height: 1)
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 8)
                                }
                            }
                            } else {
                                // Simple list when sorting by category or amount
                                ForEach(sortedExpenses, id: \.id) { expense in
                                    ExpenseRowView(expense: expense, dataManager: dataManager, selectedExpenseForDetail: $selectedExpenseForDetail, selectedExpenseForEdit: $selectedExpenseForEdit, selectedCategoryForDetail: $selectedCategoryForDetail, showingCategoryDetail: $showingCategoryDetail, isEditMode: isEditMode)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .background(Color.colBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.colAccent)
                    }
                }
                
                // NOTE: Always use ToolbarItem(placement: .principal) with .foregroundColor(.white) 
                // for white navigation titles instead of .navigationTitle() + .toolbarColorScheme(.dark)
                ToolbarItem(placement: .principal) {
                    Text("Expenses")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isEditMode.toggle()
                        }

                        // Haptic feedback
                        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                        impactFeedback.impactOccurred()
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.colGradient2, .colGradient1]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 30, height: 30)
                                .shadow(color: .colAccent.opacity(0.3), radius: 4, x: 0, y: 2)

                            Image(systemName: isEditMode ? "checkmark" : "pencil")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(isEditMode ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: isEditMode)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .sheet(isPresented: $showingCategoryPicker) {
            CategoryPickerView(
                categories: availableCategories,
                selectedCategories: $selectedCategories,
                isPresented: $showingCategoryPicker
            )
        }
        .sheet(isPresented: $showingAmountFilter) {
            AmountFilterView(
                minAmount: $minAmount,
                maxAmount: $maxAmount,
                isPresented: $showingAmountFilter
            )
        }
        .sheet(isPresented: $showingSortPicker) {
            SortPickerView(
                selectedSort: $selectedSort,
                isPresented: $showingSortPicker
            )
        }
        .onAppear {
            restoreSelectedCategories()
        }
        .onChange(of: selectedCategories) { _ in
            saveSelectedCategories()
        }
        .sheet(item: $selectedExpenseForEdit) { expense in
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
    
    // MARK: - Helper Methods for Category Persistence
    private func saveSelectedCategories() {
        let categoryIDs = selectedCategories.map { $0.id.uuidString }
        selectedCategoryIDsString = categoryIDs.joined(separator: ",")
    }
    
    private func restoreSelectedCategories() {
        guard !selectedCategoryIDsString.isEmpty else { return }
        let categoryIDStrings = selectedCategoryIDsString.split(separator: ",").map(String.init)
        let categoryIDs = categoryIDStrings.compactMap { UUID(uuidString: $0) }
        selectedCategories = categoryManager.allCategories.filter { category in
            categoryIDs.contains(category.id)
        }
    }
}

// MARK: - Expense Row View
struct ExpenseRowView: View {
    let expense: Expense
    let dataManager: BudgetDataManager
    @Binding var selectedExpenseForDetail: Expense?
    @Binding var selectedExpenseForEdit: Expense?
    @Binding var selectedCategoryForDetail: CustomCategory?
    @Binding var showingCategoryDetail: Bool
    let isEditMode: Bool
    @State private var shakeOffset: CGFloat = 0
    
    var body: some View {
        HStack(spacing: 16) {
            // Delete button (only visible in edit mode)
            if isEditMode {
                Button(action: {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        deleteExpense()
                    }

                    // Haptic feedback
                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                    impactFeedback.impactOccurred()
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 32, height: 32)

                        Image(systemName: "minus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                .scaleEffect(isEditMode ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.3), value: isEditMode)
            }

            // Category icon
            ZStack {
                Circle()
                    .fill(expense.effectiveCategory.color.opacity(0.15))
                    .frame(width: 40, height: 40)

                Image(systemName: expense.effectiveCategory.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(expense.effectiveCategory.color)
            }

            // Expense details
            VStack(alignment: .leading, spacing: 4) {
                Text({
                    let text = expense.note.isEmpty ? "Untitled" : expense.note
                    return text.count > 25 ? String(text.prefix(25)) + "..." : text
                }())
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.colPrimaryText)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text({
                        let categoryName = expense.effectiveCategory.name
                        if isEditMode && categoryName.count > 12 {
                            return String(categoryName.prefix(9)) + "..."
                        }
                        return categoryName
                    }())
                        .font(.caption)
                        .foregroundColor(expense.effectiveCategory.color)
                        .lineLimit(1)

                    Text("•")
                        .font(.caption)
                        .foregroundColor(.colSecondaryText.opacity(0.5))

                    Text(expense.date, format: .dateTime.month(.abbreviated).day())
                        .font(.caption)
                        .foregroundColor(.colSecondaryText)
                }
            }

            Spacer()

            // Amount
            Text(expense.amount.formattedCurrency())
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundColor(.colPrimaryText)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.colBackground)
        .offset(x: shakeOffset)
        .onTapGesture {
            if isEditMode {
                selectedExpenseForEdit = expense
            } else {
                selectedCategoryForDetail = expense.effectiveCategory
                showingCategoryDetail = true
            }
        }
        .onAppear {
            if isEditMode {
                startShakeAnimation()
            }
        }
        .onChange(of: isEditMode) { editMode in
            if editMode {
                startShakeAnimation()
            } else {
                stopShakeAnimation()
            }
        }
    }

    private func startShakeAnimation() {
        withAnimation(Animation.linear(duration: 0.1).repeatForever(autoreverses: true)) {
            shakeOffset = 1.5
        }
    }

    private func stopShakeAnimation() {
        withAnimation(.easeOut(duration: 0.3)) {
            shakeOffset = 0
        }
    }

    private func deleteExpense() {
        if let index = dataManager.expenses.firstIndex(where: { $0.id == expense.id }) {
            dataManager.expenses.remove(at: index)
        }
    }
}

// MARK: - Category Picker Sheet
struct CategoryPickerView: View {
    let categories: [CustomCategory]
    @Binding var selectedCategories: [CustomCategory]
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 12) {
                    // Clear all filters option
                    Button(action: {
                        selectedCategories = []
                    }) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.colSecondaryText.opacity(0.1))
                                    .frame(width: 40, height: 40)
                                
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.colSecondaryText)
                            }
                            
                            Text("Clear All Filters")
                                .font(.body)
                                .fontWeight(.medium)
                                .foregroundColor(.colPrimaryText)
                            
                            Spacer()
                            
                            if selectedCategories.isEmpty {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.colAccent)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                        VStack(spacing: 0) {
                            Button(action: {
                                if selectedCategories.contains(where: { $0.id == category.id }) {
                                    selectedCategories.removeAll { $0.id == category.id }
                                } else {
                                    selectedCategories.append(category)
                                }
                            }) {
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(category.color.opacity(0.15))
                                            .frame(width: 40, height: 40)
                                        
                                        Image(systemName: category.icon)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(category.color)
                                    }
                                    
                                    Text(category.name)
                                        .font(.body)
                                        .fontWeight(.medium)
                                        .foregroundColor(.colPrimaryText)
                                    
                                    if category.isStarred {
                                        Image(systemName: "star.fill")
                                            .font(.system(size: 12))
                                            .foregroundColor(.yellow)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedCategories.contains(where: { $0.id == category.id }) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(.colAccent)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            // Separator line (except for last item)
                            if index < categories.count - 1 {
                                Rectangle()
                                    .fill(Color.colAccent.opacity(0.2))
                                    .frame(height: 1)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color.colBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.colAccent)
                    }
                }
                
                // NOTE: Always use ToolbarItem(placement: .principal) with .foregroundColor(.white) 
                // for white navigation titles instead of .navigationTitle() + .toolbarColorScheme(.dark)
                ToolbarItem(placement: .principal) {
                    Text("Filter by Category")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Amount Filter Sheet
struct AmountFilterView: View {
    @Binding var minAmount: String
    @Binding var maxAmount: String
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 20) {
                    Text("Filter by Amount")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.colPrimaryText)
                    
                    Text("Set min and max amounts")
                        .font(.body)
                        .foregroundColor(.colSecondaryText)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .padding(.top, 40)
                
                VStack(spacing: 20) {
                    // Minimum amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Minimum Amount")
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.colPrimaryText)
                        
                        HStack {
                            Text("$")
                                .font(.title3)
                                .foregroundColor(.colSecondaryText)
                            
                            TextField("0", text: $minAmount)
                                .font(.title3)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(PlainTextFieldStyle())
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.colCardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.colAccent.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    
                    // Maximum amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Maximum Amount")
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.colPrimaryText)
                        
                        HStack {
                            Text("$")
                                .font(.title3)
                                .foregroundColor(.colSecondaryText)
                            
                            TextField("1000", text: $maxAmount)
                                .font(.title3)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(PlainTextFieldStyle())
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.colCardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.colAccent.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    
                    // Clear filter button
                    Button(action: {
                        hideKeyboard()
                        minAmount = ""
                        maxAmount = ""
                    }) {
                        Text("Clear Amount Filter")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.colAccent)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.colAccent.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .background(Color.colBackground.ignoresSafeArea())
            .onTapGesture {
                hideKeyboard()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        hideKeyboard()
                        isPresented = false
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.colAccent)
                    }
                }
                
                // NOTE: Always use ToolbarItem(placement: .principal) with .foregroundColor(.white) 
                // for white navigation titles instead of .navigationTitle() + .toolbarColorScheme(.dark)
                ToolbarItem(placement: .principal) {
                    Text("Amount Filter")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Sort Picker Sheet
struct SortPickerView: View {
    @Binding var selectedSort: AllExpensesView.SortOption
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(AllExpensesView.SortOption.allCases, id: \.self) { sortOption in
                        Button(action: {
                            selectedSort = sortOption
                            isPresented = false
                        }) {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color.colAccent.opacity(0.15))
                                        .frame(width: 40, height: 40)
                                    
                                    Image(systemName: sortOption.icon)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.colAccent)
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sortOption.rawValue)
                                        .font(.body)
                                        .fontWeight(.medium)
                                        .foregroundColor(.colPrimaryText)
                                    
                                    Text({
                                        switch sortOption {
                                        case .date: return "Newest to oldest"
                                        case .category: return "Alphabetical order"
                                        case .amount: return "Highest to lowest"
                                        }
                                    }())
                                        .font(.caption)
                                        .foregroundColor(.colSecondaryText)
                                }
                                
                                Spacer()
                                
                                if selectedSort == sortOption {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.colAccent)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // Separator line (except for last item)
                        if sortOption != AllExpensesView.SortOption.allCases.last {
                            Rectangle()
                                .fill(Color.colAccent.opacity(0.2))
                                .frame(height: 1)
                                .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color.colBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.colAccent)
                    }
                }
                
                // NOTE: Always use ToolbarItem(placement: .principal) with .foregroundColor(.white) 
                // for white navigation titles instead of .navigationTitle() + .toolbarColorScheme(.dark)
                ToolbarItem(placement: .principal) {
                    Text("Sort Options")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
        }
    }
}

