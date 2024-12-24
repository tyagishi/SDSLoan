//
//  LoanConditions_CalcInterest_Tests.swift
//  SDSLoan
//
//  Created by Tomoaki Yagishita on 2024/12/23.
//

import XCTest
@testable import SDSLoan

final class LoanConditions_CalcInterest_Tests: XCTestCase {
    
    func test_calcInterest_oneMonth() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let jan5 = Calendar.date(2024, 1, 5)
        let feb5 = Calendar.date(2024, 2, 5)

        let intereset = sut.calcInterest(lastDate: jan5, nextDate: feb5, balance: 959519, way: .month, rounding: .down)
        XCTAssertEqual(intereset, 2398)
    }

    func test_calcInterest_halfYear() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let jan5 = Calendar.date(2024, 1, 5)
        let jul5 = Calendar.date(2024, 7, 5)

        let intereset = sut.calcInterest(lastDate: jan5, nextDate: jul5, balance: 906566, way: .month, rounding: .down)

        XCTAssertEqual(intereset, 13598)
    }
    
    func test_calcInterset_calcMethod_day_9() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let jan10 = Calendar.date(2024, 1, 10)
        
        let interest = sut.calcInterest(lastDate: jan1, nextDate: jan10, balance: 1_000_000, way: .day, rounding: .down)
        
        XCTAssertEqual(interest, 739)
    }
    
    func test_calcInterset_calcMethod_day_41() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let feb11 = Calendar.date(2024, 2, 11)

        let interest = sut.calcInterest(lastDate: jan1, nextDate: feb11, balance: 1_000_000, way: .day, rounding: .down)

        XCTAssertEqual(interest, 3369)
    }

    func test_calcInterset_calcMethod_month_3() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let apr1 = Calendar.date(2024, 4, 1)

        let interest = sut.calcInterest(lastDate: jan1, nextDate: apr1, balance: 1_000_000, way: .month, rounding: .down)

        XCTAssertEqual(interest, 7500)
    }

    func test_calcInterset_calcMethod_month_3_more() async throws {
        let jan1 = Calendar.date(2024, 1, 1)
        let sut = LoanConditions(ratePerYear: 0.03, startDate: jan1)
        let apr1 = Calendar.date(2024, 4, 5)

        let interest = sut.calcInterest(lastDate: jan1, nextDate: apr1, balance: 1_000_000, way: .month, rounding: .down)

        XCTAssertEqual(interest, 7500)
    }
}
