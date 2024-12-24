//
//  LoanCondition_Tests.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import XCTest
@testable import SDSLoan

final class LoanConditions_Tests: XCTestCase {

    func test_understanding() async throws {
        let sut = Decimal(string: "0.5")!
        
        XCTAssertEqual(sut.rounding(.up), 1)
        XCTAssertEqual(sut.rounding(.down), 0)
        XCTAssertEqual(sut.rounding(.bankers), 0)
    }
    
    


    
}
