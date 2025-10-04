import Foundation

// MARK: - Recurring Expense Models
enum RecurrenceType: String, CaseIterable, Codable {
    case singleTime = "Single-time"
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"

    var icon: String {
        switch self {
        case .singleTime:
            return "1.circle.fill"
        case .daily:
            return "calendar.circle.fill"
        case .weekly:
            return "calendar.badge.clock"
        case .monthly:
            return "calendar"
        case .yearly:
            return "calendar.badge.plus"
        }
    }

    var description: String {
        switch self {
        case .singleTime:
            return "One-time expense"
        case .daily:
            return "Repeats every day"
        case .weekly:
            return "Repeats every week"
        case .monthly:
            return "Repeats every month"
        case .yearly:
            return "Repeats every year"
        }
    }

    var displayText: String {
        switch self {
        case .singleTime:
            return "One-time"
        case .daily:
            return "Daily"
        case .weekly:
            return "Weekly"
        case .monthly:
            return "Monthly"
        case .yearly:
            return "Yearly"
        }
    }
}

struct RecurringExpense: Identifiable, Codable {
    let id = UUID()
    let amount: Double
    let note: String
    let category: ExpenseCategory?
    let customCategory: CustomCategory?
    let recurrenceType: RecurrenceType
    let startDate: Date
    let createdDate: Date
    var isActive: Bool
    var lastProcessedDate: Date?

    init(amount: Double, note: String, category: ExpenseCategory? = nil, customCategory: CustomCategory? = nil, recurrenceType: RecurrenceType, startDate: Date = Date()) {
        self.amount = amount
        self.note = note
        self.category = category
        self.customCategory = customCategory
        self.recurrenceType = recurrenceType
        self.startDate = startDate
        self.createdDate = Date()
        self.isActive = true
        self.lastProcessedDate = nil
    }

    var effectiveCategory: CustomCategory {
        return customCategory ?? CustomCategory.fromExpenseCategory(category ?? .other)
    }

    // Calculate next occurrence date
    func nextOccurrenceAfter(date: Date) -> Date? {
        guard isActive else { return nil }

        let calendar = Calendar.current
        let baseDate = lastProcessedDate ?? startDate

        switch recurrenceType {
        case .singleTime:
            return lastProcessedDate == nil ? startDate : nil
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: baseDate)
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: baseDate)
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: baseDate)
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: baseDate)
        }
    }

    // Check if expense should be processed on a given date
    func shouldProcessOn(date: Date) -> Bool {
        guard isActive else { return false }

        if recurrenceType == .singleTime {
            return lastProcessedDate == nil && Calendar.current.isDate(date, inSameDayAs: startDate)
        }

        if let nextDate = nextOccurrenceAfter(date: lastProcessedDate ?? startDate) {
            return Calendar.current.isDate(date, inSameDayAs: nextDate) || date >= nextDate
        }

        return false
    }
}