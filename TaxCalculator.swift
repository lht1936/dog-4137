import Foundation

struct TaxInput {
    var salary: Double = 0.0
    var socialSecurity: Double = 0.0
    var housingFund: Double = 0.0
    var specialDeductions: SpecialDeductions = SpecialDeductions()
}

struct SpecialDeductions {
    var childrenEducation: Double = 0.0
    var continuingEducation: Double = 0.0
    var seriousMedical: Double = 0.0
    var housingLoanInterest: Double = 0.0
    var housingRent: Double = 0.0
    var supportingElderly: Double = 0.0
    
    var total: Double {
        return childrenEducation + continuingEducation + seriousMedical + housingLoanInterest + housingRent + supportingElderly
    }
}

struct TaxResult {
    var taxableIncome: Double
    var taxAmount: Double
    var afterTaxIncome: Double
    var taxRate: Double
    var quickDeduction: Double
}

class TaxCalculator: ObservableObject {
    @Published var input = TaxInput()
    @Published var result: TaxResult?
    
    private let basicDeduction: Double = 5000.0
    
    private let taxBrackets: [(from: Double, to: Double, rate: Double, quickDeduction: Double)] = [
        (0, 3000, 0.03, 0),
        (3000, 12000, 0.10, 210),
        (12000, 25000, 0.20, 1410),
        (25000, 35000, 0.25, 2660),
        (35000, 55000, 0.30, 4410),
        (55000, 80000, 0.35, 7160),
        (80000, Double.greatestFiniteMagnitude, 0.45, 15160)
    ]
    
    func calculate() {
        let totalDeductions = basicDeduction + input.socialSecurity + input.housingFund + input.specialDeductions.total
        let taxableIncome = max(0, input.salary - totalDeductions)
        
        let (taxAmount, taxRate, quickDeduction) = calculateTax(taxableIncome: taxableIncome)
        let afterTaxIncome = input.salary - input.socialSecurity - input.housingFund - taxAmount
        
        result = TaxResult(
            taxableIncome: taxableIncome,
            taxAmount: taxAmount,
            afterTaxIncome: afterTaxIncome,
            taxRate: taxRate,
            quickDeduction: quickDeduction
        )
    }
    
    private func calculateTax(taxableIncome: Double) -> (tax: Double, rate: Double, quickDeduction: Double) {
        if taxableIncome <= 0 {
            return (0, 0, 0)
        }
        
        for bracket in taxBrackets {
            if taxableIncome > bracket.from && taxableIncome <= bracket.to {
                let tax = taxableIncome * bracket.rate - bracket.quickDeduction
                return (max(0, tax), bracket.rate, bracket.quickDeduction)
            }
        }
        
        return (0, 0, 0)
    }
}
