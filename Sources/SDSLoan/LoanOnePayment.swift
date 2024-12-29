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

public struct LoanPaymentBundle: Identifiable, Equatable, Sendable, Codable {
    public static func == (lhs: LoanPaymentBundle, rhs: LoanPaymentBundle) -> Bool {
        lhs.id == rhs.id &&
        lhs.payments == rhs.payments
    }
    public var id: UUID
    
    public var payments: [LoanOnePayment]
    
    public init(id: UUID = UUID(), payments: [LoanOnePayment]) {
        self.id = id
        self.payments = payments
    }
    
    public func historycalPaidRecord() -> ChartMarkData<[PaidAmount], [PaidAmount]> {
        var monthly: [PaidAmount] = []
        var bonus: [PaidAmount] = []

        _ =  payments.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let mPrincipal = newOne.principal("monthly"),
               let mInterest = newOne.interest("monthly") {
                let mPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + mPrincipal, interest: partialResult.interest + mInterest)
                monthly.append(mPaid)
                return mPaid
            }
            return partialResult
        }
        _ =  payments.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let bPrincipal = newOne.principal("bonus"),
               let bInterest = newOne.interest("bonus") {
                let bPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + bPrincipal, interest: partialResult.interest + bInterest)
                bonus.append(bPaid)
                return bPaid
            }
            return partialResult
        }
        
        return ChartMarkData(montly: monthly, bonus: bonus)
    }
    
}

public struct LoanOnePayment: Identifiable, Equatable, Sendable, Codable, CustomStringConvertible{
    public static func == (lhs: LoanOnePayment, rhs: LoanOnePayment) -> Bool {
        lhs.date == rhs.date &&
        lhs.payments == rhs.payments
    }
    public var id: UUID
    public let date: Date // 0:00
    
    var payments: [String: Payment] = [:]
    
    public init(id: UUID = UUID(), date: Date, payments: [String:Payment]) {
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
    
    public func principal(_ key: String) -> Decimal? {
        return payments[key]?.principal
    }

    public func interest(_ key: String) -> Decimal? {
        return payments[key]?.interest
    }

    public var totalPayment: Decimal {
        return payments.values.map({ $0.principal + $0.interest }).reduce(0, +)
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
    
    public func paymentSum(_ key: String) -> (total: Decimal, principal: Decimal, interest: Decimal) {
        var principal = Decimal(0)
        var interest = Decimal(0)
        self.forEach({
            principal += $0.principal(key) ?? 0
            interest += $0.interest(key) ?? 0
        })
        return (principal+interest, principal, interest)
    }
    
    public func debugPrint() {
        forEach({
            print($0.description)
        })
    }
}

extension Array where Element == LoanOnePayment {

    public func historycalPaidRecord() -> ChartMarkData<[PaidAmount], [PaidAmount]> {
        var monthly: [PaidAmount] = []
        var bonus: [PaidAmount] = []

        _ =  self.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let mPrincipal = newOne.principal("monthly"),
               let mInterest = newOne.interest("monthly") {
                let mPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + mPrincipal, interest: partialResult.interest + mInterest)
                monthly.append(mPaid)
                return mPaid
            }
            return partialResult
        }
        _ =  self.reduce(PaidAmount.zero) { (partialResult, newOne) in
            if let bPrincipal = newOne.principal("bonus"),
               let bInterest = newOne.interest("bonus") {
                let bPaid = PaidAmount(date: newOne.date, principal: partialResult.principal + bPrincipal, interest: partialResult.interest + bInterest)
                bonus.append(bPaid)
                return bPaid
            }
            return partialResult
        }
        
        return ChartMarkData(montly: monthly, bonus: bonus)
    }
}
