import Foundation
import ActuarialCore

// Compares a baseline mortality assumption with a "longer life" assumption
// in which mortality is 20% lower at every age.

func fmt(_ value: Double, _ decimals: Int = 3) -> String {
    return String(format: "%.\(decimals)f", value)
}

let baseline = Valuation(mortality: GompertzMakeham(), interestRate: 0.04)
let longerLife = Valuation(mortality: GompertzMakeham().scaled(by: 0.8), interestRate: 0.04)
let age = 65

print("Actuarial Toolkit demo: age \(age), interest rate 4%")
print(String(repeating: "-", count: 56))
print("Measure                          Baseline   Longer life")
print("Curtate life expectancy          \(fmt(baseline.curtateLifeExpectancy(age: age)))     \(fmt(longerLife.curtateLifeExpectancy(age: age)))")
print("Annuity-immediate (a_x)          \(fmt(baseline.annuityImmediate(age: age)))     \(fmt(longerLife.annuityImmediate(age: age)))")
print("Whole life assurance (A_x)       \(fmt(baseline.wholeLifeAssurance(age: age)))      \(fmt(longerLife.wholeLifeAssurance(age: age)))")

let increase = longerLife.annuityImmediate(age: age) / baseline.annuityImmediate(age: age) - 1.0
print("\nA pension of 10,000 a year costs \(fmt(increase * 100, 1))% more to fund if mortality is 20% lower.")

let pensionValue = 10_000.0
print("Value of that pension today: \(fmt(pensionValue * baseline.annuityImmediate(age: age), 0)) baseline vs \(fmt(pensionValue * longerLife.annuityImmediate(age: age), 0)) longer life")

let premium = baseline.netAnnualPremium(age: 30)
print("Net annual premium per 1,000 of whole life cover at age 30: \(fmt(premium * 1000, 2))")
