//
//  LoanConditions_PayAmount_Tests.swift
//  SDSLoan
//
//  Created by Tomoaki Yagishita on 2024/12/23.
//

import XCTest
@testable import SDSLoan

final class LoanConditions_PayAmount_Tests: XCTestCase {

    func test_onePaymentAmount() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let condition = LoanCondition(name: "monthly", loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
        let amount = sut.onePaymentAmount(condition)
        XCTAssertEqual(amount, 42981)
    }

    // MARK: bonus payment
    func test_onePaymentAmount_twiceAYear() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let condition = LoanCondition(name: "monthly", loanAmount: 1_000_000, numOfPayment: 10, frequency: .twiceAYearAt(month: 1, 5, .noAdjustment))
        let amount = sut.onePaymentAmount(condition)
        XCTAssertEqual(amount, 108434)
    }

    func test_oneBonusPaymentAmount_twiceAYear() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        
        let condition = LoanCondition(name: "monthly", loanAmount: 1_000_000, numOfPayment: 12*5, frequency: .twiceAYearAt(month: 1, 10, .noAdjustment))
        
        let amount = sut.onePaymentAmount(condition)
        XCTAssertEqual(amount, 25393)
    }
//
//    
//    func test_onePaymentAmount_() async throws {
//        let sut = LoanConditions(ratePerYear: 0.03,
//                                loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
//        let amount = sut.onePaymentAmount
//        XCTAssertEqual(amount, 42981)
//    }
//
//    func test_onePaymentAmount_twiceAYear_() async throws {
//        let sut = LoanConditions(ratePerYear: 0.03,
//                                loanAmount: 1_000_000, numOfPayment: 10, frequency: .twiceAYearAt(month: 1, 5, .noAdjustment))
//        let amount = sut.onePaymentAmount
//        XCTAssertEqual(amount, 108434)
//    }
}
