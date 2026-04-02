//
//  LoanCalc_Tests.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import XCTest
@testable import SDSLoan

final class LoanCalc_payments_Tests: XCTestCase {
    
    func test_payments_oneCondition_monthly() async throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.date(2024, 1, 1)
        var bundle = LoanBundle(ratePerYear: 0.03, startDate: jan1)
        let condition = LoanCondition(type: .monthly, loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
        bundle.addCodition(condition)
        
        let results = sut.payments(bundle: bundle, types: [.monthly])
        XCTAssertEqual(results.payments.count, 24)
        
        XCTAssertEqual(results.payments[ 0].payments[.monthly], Payment(principal: 42653, interest:  328, balanceAfterThisPayment: 957347))
        XCTAssertEqual(results.payments[ 1].payments[.monthly], Payment(principal: 40588, interest: 2393, balanceAfterThisPayment: 916759))
        XCTAssertEqual(results.payments[ 2].payments[.monthly], Payment(principal: 40690, interest: 2291, balanceAfterThisPayment: 876069))
        XCTAssertEqual(results.payments[ 3].payments[.monthly], Payment(principal: 40791, interest: 2190, balanceAfterThisPayment: 835278))
        XCTAssertEqual(results.payments[ 4].payments[.monthly], Payment(principal: 40893, interest: 2088, balanceAfterThisPayment: 794385))
        XCTAssertEqual(results.payments[ 5].payments[.monthly], Payment(principal: 40996, interest: 1985, balanceAfterThisPayment: 753389))
        XCTAssertEqual(results.payments[ 6].payments[.monthly], Payment(principal: 41098, interest: 1883, balanceAfterThisPayment: 712291))
        XCTAssertEqual(results.payments[ 7].payments[.monthly], Payment(principal: 41201, interest: 1780, balanceAfterThisPayment: 671090))
        XCTAssertEqual(results.payments[ 8].payments[.monthly], Payment(principal: 41304, interest: 1677, balanceAfterThisPayment: 629786))
        XCTAssertEqual(results.payments[ 9].payments[.monthly], Payment(principal: 41407, interest: 1574, balanceAfterThisPayment: 588379))
        XCTAssertEqual(results.payments[10].payments[.monthly], Payment(principal: 41511, interest: 1470, balanceAfterThisPayment: 546868))
        XCTAssertEqual(results.payments[11].payments[.monthly], Payment(principal: 41614, interest: 1367, balanceAfterThisPayment: 505254))
        XCTAssertEqual(results.payments[12].payments[.monthly], Payment(principal: 41718, interest: 1263, balanceAfterThisPayment: 463536))
        XCTAssertEqual(results.payments[13].payments[.monthly], Payment(principal: 41823, interest: 1158, balanceAfterThisPayment: 421713))
        XCTAssertEqual(results.payments[14].payments[.monthly], Payment(principal: 41927, interest: 1054, balanceAfterThisPayment: 379786))
        XCTAssertEqual(results.payments[15].payments[.monthly], Payment(principal: 42032, interest:  949, balanceAfterThisPayment: 337754))
        XCTAssertEqual(results.payments[16].payments[.monthly], Payment(principal: 42137, interest:  844, balanceAfterThisPayment: 295617))
        XCTAssertEqual(results.payments[17].payments[.monthly], Payment(principal: 42242, interest:  739, balanceAfterThisPayment: 253375))
        XCTAssertEqual(results.payments[18].payments[.monthly], Payment(principal: 42348, interest:  633, balanceAfterThisPayment: 211027))
        XCTAssertEqual(results.payments[19].payments[.monthly], Payment(principal: 42454, interest:  527, balanceAfterThisPayment: 168573))
        XCTAssertEqual(results.payments[20].payments[.monthly], Payment(principal: 42560, interest:  421, balanceAfterThisPayment: 126013))
        XCTAssertEqual(results.payments[21].payments[.monthly], Payment(principal: 42666, interest:  315, balanceAfterThisPayment:  83347))
        XCTAssertEqual(results.payments[22].payments[.monthly], Payment(principal: 42773, interest:  208, balanceAfterThisPayment:  40574))
        XCTAssertEqual(results.payments[23].payments[.monthly], Payment(principal: 40574, interest:  101, balanceAfterThisPayment:  0))
    }
    
    func test_payments_oneCondition_monthlyBonusSameday() async throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.date(2024, 1, 1)
        var bundle = LoanBundle(ratePerYear: 0.03, startDate: jan1)
        let mCondition = LoanCondition(type: .monthly, loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
        let bCondition = LoanCondition(type: .bonus, loanAmount: 1_000_000, numOfPayment: 4, frequency: .twiceAYearAt(month: 1, 5, .noAdjustment))
        bundle.addCodition(mCondition)
        bundle.addCodition(bCondition)
        
        let results = sut.payments(bundle: bundle, types: [.monthly, .bonus])
        XCTAssertEqual(results.payments.count, 24)
        
        XCTAssertEqual(results.payments[ 0].payments[.monthly], Payment(principal: 42653, interest:  328, balanceAfterThisPayment: 957347))
        XCTAssertEqual(results.payments[ 1].payments[.monthly], Payment(principal: 40588, interest: 2393, balanceAfterThisPayment: 916759))
        XCTAssertEqual(results.payments[ 2].payments[.monthly], Payment(principal: 40690, interest: 2291, balanceAfterThisPayment: 876069))
        XCTAssertEqual(results.payments[ 3].payments[.monthly], Payment(principal: 40791, interest: 2190, balanceAfterThisPayment: 835278))
        XCTAssertEqual(results.payments[ 4].payments[.monthly], Payment(principal: 40893, interest: 2088, balanceAfterThisPayment: 794385))
        XCTAssertEqual(results.payments[ 5].payments[.monthly], Payment(principal: 40996, interest: 1985, balanceAfterThisPayment: 753389))
        XCTAssertEqual(results.payments[ 6].payments[.monthly], Payment(principal: 41098, interest: 1883, balanceAfterThisPayment: 712291))
        XCTAssertEqual(results.payments[ 7].payments[.monthly], Payment(principal: 41201, interest: 1780, balanceAfterThisPayment: 671090))
        XCTAssertEqual(results.payments[ 8].payments[.monthly], Payment(principal: 41304, interest: 1677, balanceAfterThisPayment: 629786))
        XCTAssertEqual(results.payments[ 9].payments[.monthly], Payment(principal: 41407, interest: 1574, balanceAfterThisPayment: 588379))
        XCTAssertEqual(results.payments[10].payments[.monthly], Payment(principal: 41511, interest: 1470, balanceAfterThisPayment: 546868))
        XCTAssertEqual(results.payments[11].payments[.monthly], Payment(principal: 41614, interest: 1367, balanceAfterThisPayment: 505254))
        XCTAssertEqual(results.payments[12].payments[.monthly], Payment(principal: 41718, interest: 1263, balanceAfterThisPayment: 463536))
        XCTAssertEqual(results.payments[13].payments[.monthly], Payment(principal: 41823, interest: 1158, balanceAfterThisPayment: 421713))
        XCTAssertEqual(results.payments[14].payments[.monthly], Payment(principal: 41927, interest: 1054, balanceAfterThisPayment: 379786))
        XCTAssertEqual(results.payments[15].payments[.monthly], Payment(principal: 42032, interest:  949, balanceAfterThisPayment: 337754))
        XCTAssertEqual(results.payments[16].payments[.monthly], Payment(principal: 42137, interest:  844, balanceAfterThisPayment: 295617))
        XCTAssertEqual(results.payments[17].payments[.monthly], Payment(principal: 42242, interest:  739, balanceAfterThisPayment: 253375))
        XCTAssertEqual(results.payments[18].payments[.monthly], Payment(principal: 42348, interest:  633, balanceAfterThisPayment: 211027))
        XCTAssertEqual(results.payments[19].payments[.monthly], Payment(principal: 42454, interest:  527, balanceAfterThisPayment: 168573))
        XCTAssertEqual(results.payments[20].payments[.monthly], Payment(principal: 42560, interest:  421, balanceAfterThisPayment: 126013))
        XCTAssertEqual(results.payments[21].payments[.monthly], Payment(principal: 42666, interest:  315, balanceAfterThisPayment:  83347))
        XCTAssertEqual(results.payments[22].payments[.monthly], Payment(principal: 42773, interest:  208, balanceAfterThisPayment:  40574))
        XCTAssertEqual(results.payments[23].payments[.monthly], Payment(principal: 40574, interest:  101, balanceAfterThisPayment:  0))
        
        XCTAssertEqual(results.payments[00].payments[.bonus], Payment(principal: 259116, interest:  328, balanceAfterThisPayment: 740884))
        XCTAssertEqual(results.payments[06].payments[.bonus], Payment(principal: 248331, interest:11113, balanceAfterThisPayment: 492553))
        XCTAssertEqual(results.payments[12].payments[.bonus], Payment(principal: 252056, interest: 7388, balanceAfterThisPayment: 240497))
        XCTAssertEqual(results.payments[18].payments[.bonus], Payment(principal: 240497, interest: 3607, balanceAfterThisPayment:      0))
    }
    
    
    func test_payments_1Year() throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        let condition = LoanCondition(type: .monthly, loanAmount: 1_000_000, numOfPayment: 24, frequency: .monthly(at: 5, .noAdjustment))
        var conditions = LoanBundle(ratePerYear: 0.03, startDate: jan1)
        conditions.addCodition(condition)

        let onePaymentAmount = conditions.onePaymentAmount(condition)
        XCTAssertEqual(onePaymentAmount, 42981)
        let results = sut.payments(bundle: conditions, condition: condition)
        
        XCTAssertEqual(results.count, 24)
        XCTAssertEqual(results[ 0].payments[.monthly], Payment(principal: 42653, interest:  328, balanceAfterThisPayment: 957347))
        XCTAssertEqual(results[ 1].payments[.monthly], Payment(principal: 40588, interest: 2393, balanceAfterThisPayment: 916759))
        XCTAssertEqual(results[ 2].payments[.monthly], Payment(principal: 40690, interest: 2291, balanceAfterThisPayment: 876069))
        XCTAssertEqual(results[ 3].payments[.monthly], Payment(principal: 40791, interest: 2190, balanceAfterThisPayment: 835278))
        XCTAssertEqual(results[ 4].payments[.monthly], Payment(principal: 40893, interest: 2088, balanceAfterThisPayment: 794385))
        XCTAssertEqual(results[ 5].payments[.monthly], Payment(principal: 40996, interest: 1985, balanceAfterThisPayment: 753389))
        XCTAssertEqual(results[ 6].payments[.monthly], Payment(principal: 41098, interest: 1883, balanceAfterThisPayment: 712291))
        XCTAssertEqual(results[ 7].payments[.monthly], Payment(principal: 41201, interest: 1780, balanceAfterThisPayment: 671090))
        XCTAssertEqual(results[ 8].payments[.monthly], Payment(principal: 41304, interest: 1677, balanceAfterThisPayment: 629786))
        XCTAssertEqual(results[ 9].payments[.monthly], Payment(principal: 41407, interest: 1574, balanceAfterThisPayment: 588379))
        XCTAssertEqual(results[10].payments[.monthly], Payment(principal: 41511, interest: 1470, balanceAfterThisPayment: 546868))
        XCTAssertEqual(results[11].payments[.monthly], Payment(principal: 41614, interest: 1367, balanceAfterThisPayment: 505254))
        XCTAssertEqual(results[12].payments[.monthly], Payment(principal: 41718, interest: 1263, balanceAfterThisPayment: 463536))
        XCTAssertEqual(results[13].payments[.monthly], Payment(principal: 41823, interest: 1158, balanceAfterThisPayment: 421713))
        XCTAssertEqual(results[14].payments[.monthly], Payment(principal: 41927, interest: 1054, balanceAfterThisPayment: 379786))
        XCTAssertEqual(results[15].payments[.monthly], Payment(principal: 42032, interest:  949, balanceAfterThisPayment: 337754))
        XCTAssertEqual(results[16].payments[.monthly], Payment(principal: 42137, interest:  844, balanceAfterThisPayment: 295617))
        XCTAssertEqual(results[17].payments[.monthly], Payment(principal: 42242, interest:  739, balanceAfterThisPayment: 253375))
        XCTAssertEqual(results[18].payments[.monthly], Payment(principal: 42348, interest:  633, balanceAfterThisPayment: 211027))
        XCTAssertEqual(results[19].payments[.monthly], Payment(principal: 42454, interest:  527, balanceAfterThisPayment: 168573))
        XCTAssertEqual(results[20].payments[.monthly], Payment(principal: 42560, interest:  421, balanceAfterThisPayment: 126013))
        XCTAssertEqual(results[21].payments[.monthly], Payment(principal: 42666, interest:  315, balanceAfterThisPayment:  83347))
        XCTAssertEqual(results[22].payments[.monthly], Payment(principal: 42773, interest:  208, balanceAfterThisPayment:  40574))
        XCTAssertEqual(results[23].payments[.monthly], Payment(principal: 40574, interest:  101, balanceAfterThisPayment:  0))
    }
    
    func test_payments_twiceAYear() throws {
        typealias sut = LoanCalc
        let jan1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        let conditions = LoanBundle(ratePerYear: 0.03, startDate: jan1)
        let condition = LoanCondition(type: .bonus, loanAmount: 1_000_000, numOfPayment: 10, frequency: .twiceAYearAt(month: 1, 5, .noAdjustment))

        let onePaymentAmount = conditions.onePaymentAmount(condition)
        XCTAssertEqual(onePaymentAmount, 108434)
        let results = sut.payments(bundle: conditions, condition: condition)

        XCTAssertEqual(results.count, 10)
        
        XCTAssertEqual(results[00].payments[.bonus], Payment(principal: 108106, interest:   328, balanceAfterThisPayment: 891894))
        XCTAssertEqual(results[01].payments[.bonus], Payment(principal:  95056, interest: 13378, balanceAfterThisPayment: 796838))
        XCTAssertEqual(results[02].payments[.bonus], Payment(principal:  96482, interest: 11952, balanceAfterThisPayment: 700356))
        XCTAssertEqual(results[03].payments[.bonus], Payment(principal:  97929, interest: 10505, balanceAfterThisPayment: 602427))
        XCTAssertEqual(results[04].payments[.bonus], Payment(principal:  99398, interest:  9036, balanceAfterThisPayment: 503029))
        XCTAssertEqual(results[05].payments[.bonus], Payment(principal: 100889, interest:  7545, balanceAfterThisPayment: 402140))
        XCTAssertEqual(results[06].payments[.bonus], Payment(principal: 102402, interest:  6032, balanceAfterThisPayment: 299738))
        XCTAssertEqual(results[07].payments[.bonus], Payment(principal: 103938, interest:  4496, balanceAfterThisPayment: 195800))
        XCTAssertEqual(results[08].payments[.bonus], Payment(principal: 105497, interest:  2937, balanceAfterThisPayment:  90303))
        XCTAssertEqual(results[09].payments[.bonus], Payment(principal:  90303, interest:  1354, balanceAfterThisPayment:      0))
    }
}
