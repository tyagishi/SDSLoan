//
//  Range+Extensions.swift
//
//  Created by : Tomoaki Yagishita on 2024/11/07
//  © 2024  SmallDeskSoftware
//

import Foundation

extension Range where Bound == Date {
    public func length(_ method: LoanConditions.CalcMethod,_ calendar: Calendar) -> Int? {
        switch method {
        case .day:
            return calendar.dateComponents([.day], from: self.lowerBound, to: self.upperBound).day
        case .month:
            return calendar.dateComponents([.month], from: self.lowerBound, to: self.upperBound).month
        }
    }
    
    public func days(_ calendar: Calendar) -> Int? {
        calendar.dateComponents([.day], from: self.lowerBound, to: self.upperBound).day
    }
    public func months(_ calendar: Calendar) -> Int? {
        calendar.dateComponents([.month], from: self.lowerBound, to: self.upperBound).month
    }
}
