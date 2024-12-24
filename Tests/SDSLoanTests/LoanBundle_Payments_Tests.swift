//
//  LoanBundle_Payments_Tests.swift
//  SDSLoan
//
//  Created by Tomoaki Yagishita on 2024/12/24.
//

import XCTest
@testable import SDSLoan

final class LoanBundle_Payments_Tests: XCTestCase {




    
    func test_payments_oneCondition_monthlyBonusDiffday() async throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.date(2024, 1, 1)
        var bundle = LoanBundle(ratePerYear: 0.03, startDate: jan1)
        let mCondition = LoanCondition(name: "monthly", loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
        let bCondition = LoanCondition(name: "bonus", loanAmount: 1_000_000, numOfPayment: 4, frequency: .twiceAYearAt(month: 1, 10, .noAdjustment))
        bundle.addCodition(mCondition)
        bundle.addCodition(bCondition)
        
        let payments = sut.payments(bundle: bundle, conditionKeys: ["monthly", "bonus"])
        XCTAssertEqual(payments.count, 28)
    }

}
