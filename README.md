# Actuarial Toolkit (Swift)

A small Swift package for basic life contingencies calculations, built to open and run in Xcode.

It answers a simple question: **how much more does a pension cost if people live longer than expected?**

## What it does
- `GompertzMakeham`: a mortality model, `mu(x) = a + b * c^x`, with a closed-form survival probability.
- `Valuation`: present values at a flat interest rate:
  - curtate life expectancy
  - annuity-immediate and annuity-due
  - whole life assurance
  - net annual premium (equivalence principle)
  - expected pension payments year by year
- `actuarial-demo`: compares a baseline with a "longer life" assumption (mortality 20% lower).
- Unit tests with reference values cross-checked in Python.

The mortality parameters are **illustrative**, not from a published life table.

## Run it
In Xcode: `File > Open...`, choose this folder (or `Package.swift`), select the `actuarial-demo` scheme and press Run. Press Cmd+U to run the tests.

In Terminal (macOS):
```
swift run actuarial-demo
swift test
```

## Maths
- Survival: `t_p_x = exp(-a*t - b*c^x*(c^t - 1)/ln c)`
- Annuity-immediate: `a_x = sum over k >= 1 of v^k * k_p_x`, with `v = 1/(1+i)`
- Whole life assurance: `A_x = sum over k >= 0 of v^(k+1) * k_p_x * q_(x+k)`
- Net premium: `P_x = A_x / annuity-due`
- Check used in the tests: `A_x = 1 - d * annuity-due`, where `d = i/(1+i)`

## Ideas to extend
Add a SwiftUI front end with sliders for age, interest and longevity, or load a real published life table from CSV.
