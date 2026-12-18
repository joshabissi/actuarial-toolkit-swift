import Foundation

/// Gompertz-Makeham mortality model.
///
/// The force of mortality at age x is  mu(x) = a + b * c^x.
/// - `a` is an age-independent (accident) term,
/// - `b * c^x` makes mortality grow exponentially with age.
///
/// The default parameters are illustrative only. They give a life expectancy of
/// roughly 20 years at age 65. They are NOT taken from a published life table.
public struct GompertzMakeham {
    public let a: Double
    public let b: Double
    public let c: Double

    public init(a: Double = 0.0003, b: Double = 0.00003, c: Double = 1.095) {
        precondition(a >= 0 && b > 0 && c > 1, "Need a >= 0, b > 0 and c > 1")
        self.a = a
        self.b = b
        self.c = c
    }

    /// Force of mortality at (possibly fractional) age x.
    public func forceOfMortality(age x: Double) -> Double {
        return a + b * pow(c, x)
    }

    /// Probability that a life aged x survives t more years: t_p_x.
    /// Closed form of exp(-integral of mu from x to x+t).
    public func survivalProbability(age x: Double, years t: Double) -> Double {
        let exponent = -a * t - b * pow(c, x) * (pow(c, t) - 1.0) / log(c)
        return exp(exponent)
    }

    /// Probability that a life aged x dies within the next year: q_x.
    public func deathProbability(age x: Int) -> Double {
        return 1.0 - survivalProbability(age: Double(x), years: 1.0)
    }

    /// A copy of the model with all mortality scaled by `factor`.
    /// A factor of 0.8 means mortality is 20% lower, i.e. people live longer.
    public func scaled(by factor: Double) -> GompertzMakeham {
        precondition(factor > 0, "Scaling factor must be positive")
        return GompertzMakeham(a: a * factor, b: b * factor, c: c)
    }
}
