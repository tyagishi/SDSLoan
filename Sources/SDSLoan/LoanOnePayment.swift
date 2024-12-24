//
//  LoanPayment.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation

public struct LoanOnePayment: Identifiable, Equatable, Sendable, Codable, CustomStringConvertible{
    public static func == (lhs: LoanOnePayment, rhs: LoanOnePayment) -> Bool {
        lhs.date == rhs.date &&
        lhs.monthlyPayment == rhs.monthlyPayment &&
        lhs.bonusPayment == rhs.bonusPayment
    }
    public var id: UUID
    public let date: Date // 0:00
    public var monthlyPayment: Payment
    public var bonusPayment: Payment?
    
    var payments: [String: Payment] = [:]
    
    init(id: UUID = UUID(), date: Date, monthlyPayment: Payment, bonusPayment: Payment? = nil) {
        self.id = id
        self.date = date
        self.monthlyPayment = monthlyPayment
        self.bonusPayment = bonusPayment
    }
    
    public init(id: UUID = UUID(), date: Date, payments: [String:Payment]) {
        self.id = id
        self.date = date
        self.payments = payments
        
        // dummy
        self.monthlyPayment = Payment(principal: 0, interest: 0, balanceAfterThisPayment: 0)
        self.bonusPayment = nil
    }
    
    public var description: String {
        var desc = "(date: \(date.formatted(date: .numeric, time: .shortened))" +
        " month: \(monthlyPayment.description)"
        if let bonusPayment = bonusPayment {
            desc += " bonus: \(bonusPayment.description)"
        }
        return desc + ")"
    }
    
    public mutating func addPayment(key: String, payment: Payment) -> Payment? {
        let oldValue = payments[key]
        payments[key] = payment
        return oldValue
    }
    
    public mutating func addOnePayment(_ onePayment: LoanOnePayment) {
        for key in onePayment.payments.keys {
            guard let payment = onePayment.payments[key] else { continue }
            self.payments[key] = payment
        }
    }
    
    
    public mutating func mergeBonusPayment(_ bonusPayment: LoanOnePayment) {
        self.bonusPayment = bonusPayment.monthlyPayment
    }
    
    public var totalPayment: Decimal {
        monthlyPayment.principal + monthlyPayment.interest + (bonusPayment?.principal ?? 0) + (bonusPayment?.interest ?? 0)
    }
}

public struct Payment: Equatable, Sendable, Codable, CustomStringConvertible {
    public static func == (lhs: Payment, rhs: Payment) -> Bool {
        lhs.principal == rhs.principal &&
        lhs.interest == rhs.interest &&
        lhs.balanceAfterThisPayment == rhs.balanceAfterThisPayment
    }
    public let principal: Decimal
    public let interest: Decimal
    public let balanceAfterThisPayment: Decimal
    
    public var payAmount: Decimal {
        principal + interest
    }
    
    public var description: String {
        return "\(principal.formatted(.currency(code: "JPY"))), \(interest.formatted(.currency(code: "JPY"))), \(balanceAfterThisPayment.formatted(.currency(code: "JPY")))"
    }
}

public struct PaidAmount: Identifiable, Equatable, Sendable, Codable {
    public var id: UUID
    public let date: Date
    public let principal: Decimal
    public let interest: Decimal
    public let total: Decimal // incl. this payment

    public init(id: UUID = UUID(), date: Date, principal: Decimal, interest: Decimal) {
        self.id = id
        self.date = date
        self.principal = principal
        self.interest = interest
        self.total = principal + interest
    }
    
    public static let zero = PaidAmount(date: Date.distantPast, principal: 0, interest: 0)
}

extension Array where Element == LoanOnePayment {
    public func payment(at date: Date) -> LoanOnePayment? {
        self.first(where: { $0.date == date })
    }
    
    public func paymentSum() -> (total: Decimal, principal: Decimal, interest: Decimal) {
        var principal = Decimal(0)
        var interest = Decimal(0)
        self.forEach({
            principal += $0.monthlyPayment.principal
            interest += $0.monthlyPayment.interest
        })
        return (principal+interest, principal, interest)
    }
    
    public func debugPrint() {
        forEach({
            print("\($0.date), \($0.monthlyPayment.principal), \($0.monthlyPayment.interest), \($0.monthlyPayment.balanceAfterThisPayment)")
        })
    }
}
