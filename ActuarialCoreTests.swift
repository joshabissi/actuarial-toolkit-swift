import XCTest
@testable import ActuarialCore

// Reference values were cross-checked in Python with the same formulas.
final class ActuarialCoreTests: XCTestCase {
    let baseline = Valuation()

    func testSurvivalProbabilityAtZeroYearsIsOne() {
        XCTAssertEqual(GompertzMakeham().survivalProbability(age: 65, years: 0), 1.0, accuracy: 1e-12)
    }

    func testSurvivalFrom65To85() {
        XCTAssertEqual(GompertzMakeham().survivalProbability(age: 65, years: 20), 0.534819, accuracy: 1e-5)
    }

    func testMortalityIncreasesWithAge() {
        let model = GompertzMakeham()
        XCTAssertLessThan(model.deathProbability(age: 40), model.deathProbability(age: 70))
    }

    func testCurtateLifeExpectancyAt65() {
        XCTAssertEqual(baseline.curtateLifeExpectancy(age: 65), 20.001967, accuracy: 1e-4)
    }

    func testAnnuityImmediateAt65() {
        XCTAssertEqual(baseline.annuityImmediate(age: 65), 12.736354, accuracy: 1e-4)
    }

    func testAnnuityDueIsOnePlusImmediate() {
        XCTAssertEqual(baseline.annuityDue(age: 65), baseline.annuityImmediate(age: 65) + 1.0, accuracy: 1e-12)
    }

    func testWholeLifeAssuranceAt65() {
        XCTAssertEqual(baseline.wholeLifeAssurance(age: 65), 0.471679, accuracy: 1e-4)
    }

    func testNetPremiumAt30() {
        XCTAssertEqual(baseline.netAnnualPremium(age: 30), 0.006928, accuracy: 1e-5)
    }

    func testLongerLifeRaisesAnnuityValue() {
        let longer = Valuation(mortality: GompertzMakeham().scaled(by: 0.8))
        XCTAssertEqual(longer.annuityImmediate(age: 65), 13.550249, accuracy: 1e-4)
        XCTAssertGreaterThan(longer.annuityImmediate(age: 65), baseline.annuityImmediate(age: 65))
    }

    func testHigherInterestLowersAnnuityValue() {
        let higher = Valuation(interestRate: 0.06)
        XCTAssertLessThan(higher.annuityImmediate(age: 65), baseline.annuityImmediate(age: 65))
    }

    func testAnnuityPlusAssuranceIdentity() {
        // A_x = 1 - d * annuity-due, where d = i / (1 + i)
        let d = baseline.interestRate / (1.0 + baseline.interestRate)
        XCTAssertEqual(baseline.wholeLifeAssurance(age: 65), 1.0 - d * baseline.annuityDue(age: 65), accuracy: 1e-8)
    }

    func testExpectedPaymentsDecline() {
        let payments = baseline.expectedPayments(age: 65, pension: 10_000)
        XCTAssertEqual(payments.count, 55)
        XCTAssertGreaterThan(payments[0], payments[20])
    }
}
