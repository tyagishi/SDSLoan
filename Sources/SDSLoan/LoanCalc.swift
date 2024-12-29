//
//  LoanCalc.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation
import SDSFoundationExtension
import SDSSwiftExtension

public class LoanCalc {
    public static func paymentDates(start startDate: Date, num: Int, frequency: PaymentDateFrequency) -> [Date] {
        var retDates: [Date] = []
        
        var foolProof = 0
        var currentDate = startDate
        while retDates.count < num {
            if let nextDate = frequency.nextDate(from: currentDate) {
                retDates.append(nextDate)
                currentDate = nextDate
            }
            foolProof += 1
            guard foolProof < num * 100 else { fatalError("failed to find dates") }
        }
        return retDates
    }
    
    public static func payments(bundle: LoanBundle, condition: LoanCondition) -> [LoanOnePayment] {
        let pDates = paymentDates(start: bundle.startDate, num: condition.numOfPayment, frequency: condition.frequency)
        guard var payDate = pDates.first else { return [] }
        
        let onePaymentAmount = bundle.onePaymentAmount(condition)

        var interest = bundle.calcInterest(lastDate: bundle.startDate, nextDate: payDate, balance: condition.loanAmount, way: .day, rounding: .down)
        var principal = onePaymentAmount - interest
        var balance = condition.loanAmount - principal

        var payments: [LoanOnePayment] = []
        
        // first
        var payment = Payment(principal: principal, interest: interest, balanceAfterThisPayment: balance)
        var onePayment = LoanOnePayment(date: payDate, payments: [condition.name: payment])
        payments.append(onePayment)


        var ite = pDates.makePairIterator()
        _ = ite.next() // since first pay proccessed
        while let (current, next) = ite.next() {
            interest = bundle.calcInterest(lastDate: payDate, nextDate: current, balance: balance, way: .month, rounding: .down)
            if next != nil {
                principal = onePaymentAmount - interest
                balance = balance - principal
            } else {
                // last payment
                principal = balance
                balance = 0
            }
            payment = Payment(principal: principal, interest: interest, balanceAfterThisPayment: balance)
            onePayment = LoanOnePayment(date: current, payments: [condition.name: payment])

            payments.append(onePayment)
            payDate = current
        }

        return payments
    }
    
    public static func payments(bundle: LoanBundle, conditionKeys: [String]) -> LoanPaymentBundle {
        let pays: [LoanOnePayment] = payments(bundle: bundle, conditionKeys: conditionKeys)
        return LoanPaymentBundle(payments: pays)
    }
    
    static func payments(bundle: LoanBundle, conditionKeys: [String]) -> [LoanOnePayment] {
        var keyedPayments: [String: [LoanOnePayment]] = [:]
        for key in conditionKeys {
            guard let condition = bundle.conditions[key] else { continue }
            let payments = payments(bundle: bundle, condition: condition)
            keyedPayments[key] = payments
        }
        
        var results: [LoanOnePayment] = []
        
        while !keyedPayments.isEmpty {
            // find most young date from keyedpayments tops
            var oldestDate: Date = Date.distantFuture
            for payments in keyedPayments.values {
                guard let carePayment = payments.first else { continue }
                if carePayment.date < oldestDate {
                    oldestDate = carePayment.date
                }
            }
            
            var onePayment = LoanOnePayment(date: oldestDate, payments: [:])
            for key in keyedPayments.keys {
                guard let paymentArray = keyedPayments[key],
                      let topPayment = paymentArray.first else { continue }
                guard fabs(oldestDate.distance(to: topPayment.date)) < Duration.days(1).timeInterval else { continue }
                onePayment.addOnePayment(topPayment)
                keyedPayments[key]?.removeFirst()
                if keyedPayments[key]?.isEmpty ?? false {
                    keyedPayments.removeValue(forKey: key)
                }
            }
            results.append(onePayment)
        }
        return results
    }
//    
//    // monthly, bonus parallel payments
//    public static func payments(condition: LoanConditions, bonus: LoanConditions) -> [LoanOnePayment] {
//        let monthlyPayments = Self.payments(condition: condition)
//        let bonusPayments = Self.payments(condition: bonus)
//        
//        var monthlyIte = monthlyPayments.makeIterator()
//        var bonusIte = bonusPayments.makeIterator()
//        
//        var monthlyPayment = monthlyIte.next()
//        var bonusPayment = bonusIte.next()
//        
//        var result: [LoanOnePayment] = []
//        
//        while var localMonthlyPayment = monthlyPayment {
//            if let localBonusPayment = bonusPayment,
//               fabs(localBonusPayment.date.distance(to: localMonthlyPayment.date)) < Duration.days(1).timeInterval {
//                localMonthlyPayment.mergeBonusPayment(localBonusPayment)
//                result.append(localMonthlyPayment)
//                bonusPayment = bonusIte.next()
//            } else {
//                result.append(localMonthlyPayment)
//            }
//            monthlyPayment = monthlyIte.next()
//        }
//        
//        return result
//    }
//    
////    public static func payments(firstPayDay: Date, condition: LoanConditions) -> [LoanOnePayment] {
////        let dummyPay = LoanOnePayment(date: condition.startDate, monthlyPayment: Payment(principal: 0, interest: 0, balanceAfterThisPayment: condition.loanAmount))
////        let firstInterest = condition.calcInterest(lastPay: dummyPay, nextDate: firstPayDay, rounding: .down)
////        let firstPrincipal = condition.onePaymentAmount - firstInterest
////        return Self.payments(firstPrincipal: firstPrincipal, condition: condition)
////    }
//    
//    public static func payments(firstPrincipal: Decimal, condition: LoanConditions) -> [LoanOnePayment] {
//        var payments: [LoanOnePayment] = []
//        
//        let pdates = paymentDates(start: condition.startDate, num: condition.numOfPayment,
//                                  frequency: condition.frequency)
//        guard !pdates.isEmpty else { return []}
//        
//        // first
//        var interest = condition.onePaymentAmount - firstPrincipal
//        var balance = condition.loanAmount - firstPrincipal
//        var lastPayDate = pdates.first!
//        var lastPay = LoanOnePayment(date: lastPayDate, monthlyPayment: Payment(principal: firstPrincipal, interest: interest, balanceAfterThisPayment: balance))
//        payments.append(lastPay)
//
//        var ite = pdates.makePairIterator()
//        _ = ite.next() // since first pay processed
//        while let (current, next) = ite.next() {
//            interest = condition.calcInterest(lastDate: lastPayDate, nextDate: current, balance: balance, way: .month, rounding: .down)
//            //calcInterest(lastPay: lastPay, nextDate: current, rounding: .down)
//            let principal: Decimal
//            if next != nil {
//                principal = condition.onePaymentAmount - interest
//                balance = lastPay.monthlyPayment.balanceAfterThisPayment - principal
//            } else {
//                // last payment
//                principal = lastPay.monthlyPayment.balanceAfterThisPayment
//                balance = 0
//            }
//            let currentPay = LoanOnePayment(date: current, monthlyPayment: Payment(principal: principal, interest: interest, balanceAfterThisPayment: balance))
//            payments.append(currentPay)
//            lastPay = currentPay
//            lastPayDate = current
//        }
//        
//        return payments
//    }
//    
//    public static func payments(conditions: [LoanConditions]) -> [LoanOnePayment] {
//        guard (conditions.count == 1) || (conditions.count == 2) else { fatalError("invlid input") }
//        switch conditions.count {
//        case 1:
//            return Self.payments(condition: conditions[0])
//        case 2:
//            return Self.payments(condition: conditions[0], bonus: conditions[1])
//        default:
//            fatalError("invalid input")
//        }
//    }
}
