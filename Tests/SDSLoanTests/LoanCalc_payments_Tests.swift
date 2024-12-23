//
//  LoanCalc_Tests.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import XCTest
@testable import SDSLoan

final class LoanCalc_payments_Tests: XCTestCase {



    func test_payments_1Year() throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        let condition = LoanConditions(ratePerYear: 0.03,
                                      loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment), startDate: jan1)

        let results = sut.payments(firstPrincipal: Decimal(40481), condition: condition)
        
        XCTAssertEqual(results.count, 24)
        
        XCTAssertEqual(results[0..<24], [
            LoanOnePayment(date: Calendar.date(2024, 1, 5), monthlyPayment: Payment(principal: 40481, interest: 2500, balanceAfterThisPayment: 959519)),
            LoanOnePayment(date: Calendar.date(2024, 2, 5), monthlyPayment: Payment(principal: 40583, interest: 2398, balanceAfterThisPayment: 918936)),
            LoanOnePayment(date: Calendar.date(2024, 3, 5), monthlyPayment: Payment(principal: 40684, interest: 2297, balanceAfterThisPayment: 878252)),
            LoanOnePayment(date: Calendar.date(2024, 4, 5), monthlyPayment: Payment(principal: 40786, interest: 2195, balanceAfterThisPayment: 837466)),
            LoanOnePayment(date: Calendar.date(2024, 5, 5), monthlyPayment: Payment(principal: 40888, interest: 2093, balanceAfterThisPayment: 796578)),
            LoanOnePayment(date: Calendar.date(2024, 6, 5), monthlyPayment: Payment(principal: 40990, interest: 1991, balanceAfterThisPayment: 755588)),
            LoanOnePayment(date: Calendar.date(2024, 7, 5), monthlyPayment: Payment(principal: 41093, interest: 1888, balanceAfterThisPayment: 714495)),
            LoanOnePayment(date: Calendar.date(2024, 8, 5), monthlyPayment: Payment(principal: 41195, interest: 1786, balanceAfterThisPayment: 673300)),
            LoanOnePayment(date: Calendar.date(2024, 9, 5), monthlyPayment: Payment(principal: 41298, interest: 1683, balanceAfterThisPayment: 632002)),
            LoanOnePayment(date: Calendar.date(2024,10, 5), monthlyPayment: Payment(principal: 41401, interest: 1580, balanceAfterThisPayment: 590601)),
            LoanOnePayment(date: Calendar.date(2024,11, 5), monthlyPayment: Payment(principal: 41505, interest: 1476, balanceAfterThisPayment: 549096)),
            LoanOnePayment(date: Calendar.date(2024,12, 5), monthlyPayment: Payment(principal: 41609, interest: 1372, balanceAfterThisPayment: 507487)),
            LoanOnePayment(date: Calendar.date(2025, 1, 5), monthlyPayment: Payment(principal: 41713, interest: 1268, balanceAfterThisPayment: 465774)),
            LoanOnePayment(date: Calendar.date(2025, 2, 5), monthlyPayment: Payment(principal: 41817, interest: 1164, balanceAfterThisPayment: 423957)),
            LoanOnePayment(date: Calendar.date(2025, 3, 5), monthlyPayment: Payment(principal: 41922, interest: 1059, balanceAfterThisPayment: 382035)),
            LoanOnePayment(date: Calendar.date(2025, 4, 5), monthlyPayment: Payment(principal: 42026, interest:  955, balanceAfterThisPayment: 340009)),
            LoanOnePayment(date: Calendar.date(2025, 5, 5), monthlyPayment: Payment(principal: 42131, interest:  850, balanceAfterThisPayment: 297878)),
            LoanOnePayment(date: Calendar.date(2025, 6, 5), monthlyPayment: Payment(principal: 42237, interest:  744, balanceAfterThisPayment: 255641)),
            LoanOnePayment(date: Calendar.date(2025, 7, 5), monthlyPayment: Payment(principal: 42342, interest:  639, balanceAfterThisPayment: 213299)),
            LoanOnePayment(date: Calendar.date(2025, 8, 5), monthlyPayment: Payment(principal: 42448, interest:  533, balanceAfterThisPayment: 170851)),
            LoanOnePayment(date: Calendar.date(2025, 9, 5), monthlyPayment: Payment(principal: 42554, interest:  427, balanceAfterThisPayment: 128297)),
            LoanOnePayment(date: Calendar.date(2025,10, 5), monthlyPayment: Payment(principal: 42661, interest:  320, balanceAfterThisPayment:  85636)),
            LoanOnePayment(date: Calendar.date(2025,11, 5), monthlyPayment: Payment(principal: 42767, interest:  214, balanceAfterThisPayment:  42869)),
            LoanOnePayment(date: Calendar.date(2025,12, 5), monthlyPayment: Payment(principal: 42869, interest:  107, balanceAfterThisPayment:      0)),
            ])
    }
    
    func test_payments_twiceAYear() throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        let condition = LoanConditions(ratePerYear: 0.03,
                                      loanAmount: 1_000_000, numOfPayment: 10, frequency: .twiceAYearAt(month: 1, 5, .noAdjustment), startDate: jan1)

        let results = sut.payments(firstPrincipal: Decimal(93434), condition: condition)
        
        XCTAssertEqual(results.count, 10)
        print(results)
        
        XCTAssertEqual(results[0..<10], [
            LoanOnePayment(date: Calendar.date(2024, 1, 5), monthlyPayment: Payment( principal: 93434, interest: 15000, balanceAfterThisPayment: 906566)),
            LoanOnePayment(date: Calendar.date(2024, 7, 5), monthlyPayment: Payment(principal: 94836, interest: 13598, balanceAfterThisPayment: 811730)),
            LoanOnePayment(date: Calendar.date(2025, 1, 5), monthlyPayment: Payment(principal: 96259, interest: 12175, balanceAfterThisPayment: 715471)),
            LoanOnePayment(date: Calendar.date(2025, 7, 5), monthlyPayment: Payment(principal: 97702, interest: 10732, balanceAfterThisPayment: 617769)),
            LoanOnePayment(date: Calendar.date(2026, 1, 5), monthlyPayment: Payment(principal: 99168, interest:  9266, balanceAfterThisPayment: 518601)),
            LoanOnePayment(date: Calendar.date(2026, 7, 5), monthlyPayment: Payment(principal:100655, interest:  7779, balanceAfterThisPayment: 417946)),
            LoanOnePayment(date: Calendar.date(2027, 1, 5), monthlyPayment: Payment(principal:102165, interest:  6269, balanceAfterThisPayment: 315781)),
            LoanOnePayment(date: Calendar.date(2027, 7, 5), monthlyPayment: Payment(principal:103698, interest:  4736, balanceAfterThisPayment: 212083)),
            LoanOnePayment(date: Calendar.date(2028, 1, 5), monthlyPayment: Payment(principal:105253, interest:  3181, balanceAfterThisPayment: 106830)),
            LoanOnePayment(date: Calendar.date(2028, 7, 5), monthlyPayment: Payment(principal:106830, interest:  1602, balanceAfterThisPayment:      0)),
        ])
    }
    
    func test_payments_halfYear() throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        let condition = LoanConditions(ratePerYear: 0.03,
                                      loanAmount: 1_000_000, numOfPayment: 10, frequency: .monthly(at: 10, .noAdjustment), startDate: jan1)

        let results = sut.payments(condition: condition)
        results.debugPrint()
        XCTAssertEqual(results.count, 10)
        
        XCTAssertEqual(results[0..<10], [
            LoanOnePayment(date: Calendar.date(2024, 1,10), monthlyPayment: Payment(principal: 100641, interest:  739, balanceAfterThisPayment: 899359)),
            LoanOnePayment(date: Calendar.date(2024, 2,10), monthlyPayment: Payment(principal:  99132, interest: 2248, balanceAfterThisPayment: 800227)),
            LoanOnePayment(date: Calendar.date(2024, 3,10), monthlyPayment: Payment(principal:  99380, interest: 2000, balanceAfterThisPayment: 700847)),
            LoanOnePayment(date: Calendar.date(2024, 4,10), monthlyPayment: Payment(principal:  99628, interest: 1752, balanceAfterThisPayment: 601219)),
            LoanOnePayment(date: Calendar.date(2024, 5,10), monthlyPayment: Payment(principal:  99877, interest: 1503, balanceAfterThisPayment: 501342)),
            LoanOnePayment(date: Calendar.date(2024, 6,10), monthlyPayment: Payment(principal: 100127, interest: 1253, balanceAfterThisPayment: 401215)),
            LoanOnePayment(date: Calendar.date(2024, 7,10), monthlyPayment: Payment(principal: 100377, interest: 1003, balanceAfterThisPayment: 300838)),
            LoanOnePayment(date: Calendar.date(2024, 8,10), monthlyPayment: Payment(principal: 100628, interest:  752, balanceAfterThisPayment: 200210)),
            LoanOnePayment(date: Calendar.date(2024, 9,10), monthlyPayment: Payment(principal: 100880, interest:  500, balanceAfterThisPayment:  99330)),
            LoanOnePayment(date: Calendar.date(2024,10,10), monthlyPayment: Payment(principal:  99330, interest:  248, balanceAfterThisPayment: 0)),
        ])
    }
}
