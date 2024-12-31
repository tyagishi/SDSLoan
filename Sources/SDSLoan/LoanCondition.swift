//
//  File.swift
//  SDSLoan
//
//  Created by Tomoaki Yagishita on 2024/12/23.
//

import Foundation

public struct LoanCondition: Identifiable, Codable, Hashable, Equatable, Sendable {
    public var id: UUID
    public var type: LoanType
    //public var name: String // this should be key in LoanConditions
    public var loanAmount: Decimal
    public var numOfPayment: Int // 1 year loan -> 12 times
    public var frequency: PaymentDateFrequency
    
    public init(id: UUID = UUID(), type: LoanType, loanAmount: Decimal, numOfPayment: Int, frequency: PaymentDateFrequency) {
        self.id = id
        self.type = type
        self.loanAmount = loanAmount
        self.numOfPayment = numOfPayment
        self.frequency = frequency
    }
    
    public func nextDate(from fromDate: Date) -> Date? {
        frequency.nextDate(from: fromDate)
    }
    
    public mutating func updateFrequencyDate(to newFrequency: PaymentDateFrequency) {
        
    }
}

extension LoanCondition {
    public static let monthlyLoanConditionExample = LoanCondition(type: .monthly, loanAmount: 10_000_000, numOfPayment: 120, frequency: .monthly(at: 10, .noAdjustment))
    public static let bonusLoanConditionExample = LoanCondition(type: .bonus, loanAmount: 10_000_000, numOfPayment: 20, frequency: .twiceAYearAt(month: 1, 10, .noAdjustment))
    
    public static func bonusExample(_ loanBundle: LoanBundle) -> LoanCondition {
        let frequency = PaymentDateFrequency.twiceAYearAt(month: 1, loanBundle.payday, .noAdjustment)
        let payNum = frequency.payNum(loanBundle.payDuration)
        
        return LoanCondition(type: .bonus, loanAmount: 10_000_000, numOfPayment: payNum, frequency: frequency)
    }
}


extension Array where Element == LoanCondition {
    func nextPayCondition(from date: Date) -> LoanCondition? {
//        let sortedConditions = self.sorted(by: <#T##(LoanCondition, LoanCondition) throws -> Bool#>)
//
//        public func nextDate(from fromDate: Date) -> Date? {
//            var dates: Set<Date> = Set()
//            for match in matchComponent {
//                calendar.enumerateDates(startingAfter: fromDate,
//                                        matching: match,
//                                        matchingPolicy: .strict) { result, _, stop in
//                    defer { stop = true }
//                    guard let newDate = result else { return }
//                    dates.insert(newDate)
//                }
//            }
//            return dates.sorted().first
//        }
        return nil
    }
}
