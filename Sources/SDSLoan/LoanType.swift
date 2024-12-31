//
//  LoanType.swift
//  SDSLoan
//
//  Created by Tomoaki Yagishita on 2024/12/31.
//  © 2024  SmallDeskSoftware
//

import Foundation

public enum LoanType: Identifiable, Sendable, Codable, Hashable {
    public var id: Self { self }
    case monthly, bonus
    
    public var key: String {
        switch self {
        case .monthly: return "monthly"
        case .bonus: return "bonus"
        }
    }
    
    public var loanTitle: String {
        switch self {
        case .monthly: return "月払"
        case .bonus: return "ボーナス払"
        }
    }
    
    public var principalTitle: String {
        switch self {
        case .monthly: return "月払元本"
        case .bonus: return "ボーナス払元本"
        }
    }
    
    public var interestTitle: String {
        switch self {
        case .monthly: return "月払利息"
        case .bonus: return "ボーナス払利息"
        }
    }
    
    public var totalAmountTitle: String {
        switch self {
        case .monthly: return "月払総額"
        case .bonus: return "ボーナス払総額"
        }
    }
    
    public var monthlyPaymentTitle: String {
        switch self {
        case .monthly: return "月額"
        case .bonus: return "ボーナス払追加額"
        }
    }
}
