import Foundation

/// Present values and premiums based on a mortality model and a flat interest rate.
/// Everything is calculated on an annual basis, up to a maximum age (default 120).
public struct Valuation {
    public let mortality: GompertzMakeham
    public let interestRate: Double
    public let maxAge: Int

    public init(mortality: GompertzMakeham = GompertzMakeham(),
                interestRate: Double = 0.04,
                maxAge: Int = 120) {
        precondition(interestRate > -1.0, "Interest rate must be above -100%")
        self.mortality = mortality
        self.interestRate = interestRate
        self.maxAge = maxAge
    }

    /// Discount factor v = 1 / (1 + i).
    public var discountFactor: Double { return 1.0 / (1.0 + interestRate) }

    /// Probability of surviving k years from age x.
    private func survival(_ x: Int, _ k: Int) -> Double {
        return mortality.survivalProbability(age: Double(x), years: Double(k))
    }

    /// Curtate life expectancy e_x = sum of k_p_x for k = 1, 2, ...
    public func curtateLifeExpectancy(age x: Int) -> Double {
        guard x < maxAge else { return 0.0 }
        var total = 0.0
        for k in 1...(maxAge - x) {
            total += survival(x, k)
        }
        return total
    }

    /// Whole life annuity-immediate a_x: 1 paid at the END of each year while alive.
    public func annuityImmediate(age x: Int) -> Double {
        guard x < maxAge else { return 0.0 }
        var total = 0.0
        for k in 1...(maxAge - x) {
            total += pow(discountFactor, Double(k)) * survival(x, k)
        }
        return total
    }

    /// Whole life annuity-due: 1 paid at the START of each year while alive.
    /// Equals 1 + annuityImmediate.
    public func annuityDue(age x: Int) -> Double {
        return 1.0 + annuityImmediate(age: x)
    }

    /// Whole life assurance A_x: 1 paid at the end of the year of death.
    public func wholeLifeAssurance(age x: Int) -> Double {
        guard x < maxAge else { return 0.0 }
        var total = 0.0
        for k in 0..<(maxAge - x + 1) {
            let deathInYear = survival(x, k) - survival(x, k + 1)
            total += pow(discountFactor, Double(k + 1)) * deathInYear
        }
        return total
    }

    /// Net annual premium per 1 of cover, paid at the start of each year while alive.
    /// Equivalence principle: premium x annuity-due = whole life assurance.
    public func netAnnualPremium(age x: Int) -> Double {
        return wholeLifeAssurance(age: x) / annuityDue(age: x)
    }

    /// Expected pension payment in each future year for a member aged x,
    /// for a pension of `pension` per year paid in arrears.
    /// Element 0 is the payment at the end of year 1.
    public func expectedPayments(age x: Int, pension: Double = 1.0) -> [Double] {
        guard x < maxAge else { return [] }
        return (1...(maxAge - x)).map { k in pension * survival(x, k) }
    }
}
