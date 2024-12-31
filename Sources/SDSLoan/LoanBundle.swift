//
//  LoanCondition.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation
import SwiftUI

public enum LoanType: Identifiable, Sendable, Codable, Hashable {
    public var id: Self { self }
    case monthly, bonus
    
    public var key: String {
        switch self {
        case .monthly: return "monthly"
        case .bonus: return "bonus"
        }
    }
    
    public var loanTitle: String {
        switch self {
        case .monthly: return "月払"
        case .bonus: return "ボーナス払"
        }
    }
    
    public var principalTitle: String {
        switch self {
        case .monthly: return "月払元本"
        case .bonus: return "ボーナス払元本"
        }
    }
    
    public var interestTitle: String {
        switch self {
        case .monthly: return "月払利息"
        case .bonus: return "ボーナス払利息"
        }
    }
    
    public var totalAmountTitle: String {
        switch self {
        case .monthly: return "月払総額"
        case .bonus: return "ボーナス払総額"
        }
    }
    
    public var monthlyPaymentTitle: String {
        switch self {
        case .monthly: return "月額"
        case .bonus: return "ボーナス払追加額"
        }
    }
}

public struct LoanBundle: Identifiable, Codable, Hashable, Equatable, Sendable {
    public static func == (lhs: LoanBundle, rhs: LoanBundle) -> Bool {
        lhs.startDate == rhs.startDate &&
        lhs.ratePerYear == rhs.ratePerYear &&
        lhs.conditions == rhs.conditions
    }
    
    public var id = UUID()
    public var startDate: Date // not first pay, contract start day
    public var ratePerYear: Decimal // 0.01 = 1%
    public private(set) var payday: Int // payment day for every condition

    public var conditions: [LoanType: LoanCondition] = [:]
    
    public var paymentPlans: [LoanPaymentPlan] = []
    public var payDurationInYear: Int = 10
    
    public let calendar: Calendar

    public init(id: UUID = UUID(),
                ratePerYear: Decimal,
                startDate: Date = Date(),
                payday: Int = 10,
                conditions: [LoanCondition] = [],
                calendar: Calendar = Calendar.current) {
        self.id = id
        self.startDate = startDate
        self.ratePerYear = ratePerYear
        self.payday = payday
        self.calendar = calendar
        for condition in conditions {
            self.conditions[condition.type] = condition
        }
    }
    
    public mutating func updatePayday(_ day: Int) {
        self.payday = day
        for key in conditions.keys {
            guard let oldFreq = conditions[key]?.frequency else { continue }
            conditions[key]?.frequency = oldFreq.dayReplacedFrequency(newDay: day)
        }
    }
    
    public var payDuration: ClosedRange<Date> {
        let startDC = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: startDate)
        let endDC = DateComponents(year: startDC.year! + self.payDurationInYear, month: startDC.month, day: startDC.month,
                                   hour: startDC.hour, minute: startDC.minute, second: startDC.second)
        let endDate = Calendar.current.date(from: endDC)!
        return startDate...endDate
    }
    
    public mutating func updateDuration(_ year: Int) {
        self.payDurationInYear = year
        let duration = payDuration
        for key in conditions.keys {
            guard let condition = conditions[key] else { continue }
            let payNum = condition.frequency.payNum(duration)
            conditions[key]?.numOfPayment = payNum
        }
    }
    
    public mutating func addCodition(_ condition: LoanCondition) {
        self.conditions[condition.type] = condition
    }

    public mutating func removeCodition(_ type: LoanType) {
        self.conditions.removeValue(forKey: type)
    }
    
    public mutating func addPayPlan(_ plan: LoanPaymentPlan) {
        self.paymentPlans.append(plan)
    }
    public mutating func removePayPlan(name: String) {
        self.paymentPlans.removeAll(where: { $0.name == name})
    }
    
    public func onePaymentAmount(_ condition: LoanCondition) -> Decimal {
        let monthlyRate = rate(for: condition.frequency)
        let p = pow(1 + monthlyRate, condition.numOfPayment)
        let amount = condition.loanAmount * monthlyRate * p / (p - 1.0)
        return amount.rounding(.down)
    }
    
    public func rate(for frequency: PaymentDateFrequency) -> Decimal {
        ratePerYear / 12 * Decimal(frequency.onePaymentMonthValue)
    }
    
    public var ratePerMonth: Decimal {
        ratePerYear / 12
    }
    

    public func calcRate(for way: CalcMethod) -> Decimal {
        switch way {
        case .day: return ratePerYear / 365
        case .month: return ratePerYear / 12
        }
    }

    public enum CalcMethod {
        case day   // rate/365 * days
        case month // rate/ 12 * months
    }
    
    func calcInterest(lastDate: Date, nextDate: Date, balance: Decimal, way: CalcMethod = .month, rounding mode: NSDecimalNumberHandler) -> Decimal {
        guard let length = (lastDate..<nextDate).length(way, self.calendar) else { fatalError("error in calendar.month") }
        return (balance * calcRate(for: way) * Decimal(length)).rounding(mode)
    }
}

extension LoanBundle {
    public static let example = LoanBundle(ratePerYear: 0.0315, startDate: Calendar.date(2025, 1, 1),
                                               conditions: [ LoanCondition.monthlyLoanConditionExample])
    public static let bonusExample = LoanBundle(ratePerYear: 0.0315, startDate: Calendar.date(2025, 1, 1),
                                                    conditions: [ LoanCondition.monthlyLoanConditionExample,
                                                                  LoanCondition.bonusLoanConditionExample ])
}

extension Decimal {
    public func rounding(_ behavior: NSDecimalNumberHandler) -> Decimal {
        ((self as NSDecimalNumber).rounding(accordingToBehavior: behavior)) as Decimal
    }
}

extension NSDecimalNumberHandler {
    public convenience init(roundingMode: NSDecimalNumber.RoundingMode, scale: Int16) {
        self.init(roundingMode: roundingMode, scale: scale,
                  raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: true)
    }
    public static let plain = NSDecimalNumberHandler(roundingMode: .plain, scale: 0)
    public static let up = NSDecimalNumberHandler(roundingMode: .up, scale: 0)
    public static let down = NSDecimalNumberHandler(roundingMode: .down, scale: 0)
    public static let bankers = NSDecimalNumberHandler(roundingMode: .bankers, scale: 0)
}
