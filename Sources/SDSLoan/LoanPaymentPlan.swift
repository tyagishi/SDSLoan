//
//  LoanPayment.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation
import Combine

public struct ChartMarkData<MT: Sequence, BT: Sequence> {
    public var montly: MT
    public var bonus: BT
}

public struct LoanPaymentPlan: Identifiable, Equatable, Sendable, Codable, Hashable {
    public static func == (lhs: LoanPaymentPlan, rhs: LoanPaymentPlan) -> Bool {
        lhs.id == rhs.id &&
        lhs.payments == rhs.payments
    }
    public var id: UUID
    public var name: String
    
    public var loan: LoanBundle // base condition
    public var payments: [LoanOnePayment]
    
    public init(id: UUID = UUID(), name: String, bundle: LoanBundle, payments: [LoanOnePayment]) {
        self.id = id
        self.name = name
        self.loan = bundle
        self.payments = payments
    }
    
    public mutating func rename(_ newName: String) {
        self.name = newName
    }
    
    public func contains(_ type: LoanType) -> Bool {
        payments.first(where: { $0.contains(type) }) != nil
    }
    
    public func paymentSum(_ type: LoanType) -> (total: Decimal, principal: Decimal, interest: Decimal) {
        var principal = Decimal(0)
        var interest = Decimal(0)
        payments.forEach({
            principal += $0.principal(type) ?? 0
            interest += $0.interest(type) ?? 0
        })
        return (principal+interest, principal, interest)
    }
    
    public func historycalPaidRecord() -> ChartMarkData<[PaidAmount], [PaidAmount]> {
        var monthly: [PaidAmount] = []
        var bonus: [PaidAmount] = []

        _ =  payments.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let mPrincipal = newOne.principal(.monthly),
                let mInterest = newOne.interest(.monthly) {
                let mPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + mPrincipal, interest: partialResult.interest + mInterest)
                monthly.append(mPaid)
                return mPaid
            }
            return partialResult
        }
        _ =  payments.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let bPrincipal = newOne.principal(.bonus),
               let bInterest = newOne.interest(.bonus) {
                let bPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + bPrincipal, interest: partialResult.interest + bInterest)
                bonus.append(bPaid)
                return bPaid
            }
            return partialResult
        }
        
        return ChartMarkData(montly: monthly, bonus: bonus)
    }
    
    public func balance(for type: LoanType, till date: Date) -> Decimal? {
        guard var balance = loan.conditions[type]?.loanAmount else { return nil }
        for payment in payments {
            guard payment.date <= date else { continue }
            guard let paidPrincipal = payment.principal(type) else { continue }
            balance -= paidPrincipal
        }
        return balance
    }
    
    public mutating func changeInterestThenCalc(for type: LoanType, date: Date, newInterest: Decimal) {
        guard let payIndex = payments.firstIndex(where: { $0.date == date }) else { return }
        let onePayAmount = (payments[payIndex].payments[type]?.principal ?? 0) + (payments[payIndex].payments[type]?.interest ?? 0)
        payments[payIndex].payments[type]?.interest = newInterest
        payments[payIndex].payments[type]?.principal = onePayAmount - newInterest
        
        recalc(for: type, from: payIndex)
    }
    
    // re-calc all payment after index (incl. index's balanceAfterThisPayment)
    public mutating func recalc(for type: LoanType, from index: Int) {
        
    }
    
    public func onePayAmount(for type: LoanType) -> Decimal? {
        guard let condition = loan.conditions[type] else { return nil }
        return loan.onePaymentAmount(condition)
    }
}

public struct LoanOnePayment: Identifiable, Equatable, Sendable, Codable, CustomStringConvertible, Hashable {
    public static func == (lhs: LoanOnePayment, rhs: LoanOnePayment) -> Bool {
        lhs.date == rhs.date &&
        lhs.payments == rhs.payments
    }
    public var id: UUID
    public let date: Date // 0:00
    
    public var payments: [LoanType: Payment] = [:]
    
    public init(id: UUID = UUID(), date: Date, payments: [LoanType:Payment]) {
        self.id = id
        self.date = date
        self.payments = payments
    }
    
    public var description: String {
        var desc = "(date: \(date.formatted(date: .numeric, time: .shortened))"
        for key in payments.keys {
            desc += " \(key): \(payments[key]!.description)"
        }
        return desc + ")"
    }
    
    public mutating func addPayment(type: LoanType, payment: Payment) -> Payment? {
        let oldValue = payments[type]
        payments[type] = payment
        return oldValue
    }
    
    public mutating func addOnePayment(_ onePayment: LoanOnePayment) {
        for key in onePayment.payments.keys {
            guard let payment = onePayment.payments[key] else { continue }
            self.payments[key] = payment
        }
    }
    
    public func principal(_ type: LoanType) -> Decimal? {
        return payments[type]?.principal
    }

    public func interest(_ type: LoanType) -> Decimal? {
        return payments[type]?.interest
    }

    public var totalPayment: Decimal {
        return payments.values.map({ $0.principal + $0.interest }).reduce(0, +)
    }
    
    public func contains(_ type: LoanType) -> Bool {
        payments.keys.contains(type)
    }
}

public struct Payment: Equatable, Sendable, Codable, CustomStringConvertible, Hashable {
    public static func == (lhs: Payment, rhs: Payment) -> Bool {
        lhs.principal == rhs.principal &&
        lhs.interest == rhs.interest &&
        lhs.balanceAfterThisPayment == rhs.balanceAfterThisPayment
    }
    public var principal: Decimal
    public var interest: Decimal
    public var balanceAfterThisPayment: Decimal
    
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
    
    public func debugPrint() {
        forEach({
            print($0.description)
        })
    }
}
