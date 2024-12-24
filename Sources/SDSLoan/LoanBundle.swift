//
//  LoanCondition.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation
import SwiftUI

//extension LoanConditions {
//    public static let monthlyPayKey = "month"
//    public static let bonusPayKey = "bonus"
//}

public struct LoanBundle: Identifiable, Codable, Hashable, Equatable, Sendable {
    public static func == (lhs: LoanBundle, rhs: LoanBundle) -> Bool {
        lhs.loanAmount == rhs.loanAmount &&
        lhs.ratePerYear == rhs.ratePerYear &&
        lhs.numOfPayment == rhs.numOfPayment &&
        lhs.frequency == rhs.frequency &&
        lhs.startDate == rhs.startDate
    }
    
    public var id = UUID()
    public var startDate: Date // not first pay, contract start day
    public var ratePerYear: Decimal // 0.01 = 1%

    public var conditions: [String: LoanCondition] = [:]
    
    public var loanAmount: Decimal
    public var numOfPayment: Int // 1 year loan -> 12 times
    public var frequency: PaymentDateFrequency

    public let calendar: Calendar

    public init(id: UUID = UUID(),
                ratePerYear: Decimal,
                loanAmount: Decimal,
                numOfPayment: Int,
                frequency: PaymentDateFrequency,
                bonusLoanAmount: Decimal? = nil,
                bonusFrequency: PaymentDateFrequency? = nil,
                startDate: Date = Date(),
                calendar: Calendar = Calendar.current) {
        self.id = id
        self.ratePerYear = ratePerYear
        self.loanAmount = loanAmount
        self.numOfPayment = numOfPayment
        self.frequency = frequency
        self.startDate = startDate
        self.calendar = calendar
    }
    
    public init(id: UUID = UUID(),
                ratePerYear: Decimal,
                startDate: Date = Date(),
                conditions: [LoanCondition] = [],
                calendar: Calendar = Calendar.current) {
        self.id = id
        self.ratePerYear = ratePerYear
        self.startDate = startDate
        self.calendar = calendar
        for condition in conditions {
            self.conditions[condition.name] = condition
        }

        // dummy start
        self.loanAmount = 0
        self.numOfPayment = 10
        self.frequency = .monthly(at: 10, .noAdjustment)
    }
    
    public mutating func addCodition(_ condition: LoanCondition) {
        self.conditions[condition.name] = condition
    }

    public mutating func removeCodition(_ key: String) {
        self.conditions.removeValue(forKey: key)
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
    
    public var onePaymentAmount: Decimal {
        let monthlyRate = ratePerPayment
        let p = pow(1 + monthlyRate, numOfPayment)
        let amount = loanAmount * monthlyRate * p / (p - 1.0)
        return amount.rounding(.down)
    }

    public var ratePerPayment: Decimal {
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

    public var periodInYearMonth: (Int, Int) {
        return numOfPayment.quotientAndRemainder(dividingBy: 12)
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
