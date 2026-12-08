# PRD: The Policy Rules Database

An R package that wraps the Federal Reserve Bank of Atlanta's **Policy Rules Database (PRD)**. It models federal and state public assistance programs, taxes and tax credits for a household you describe.

<sub>Credit: The Policy Rules Database and Benefits Calculator code come from the Federal Reserve Bank of Atlanta's [Advancing Careers for Low-Income Families](https://www.atlantafed.org/what-we-study/workforce-development/advancing-careers-for-low-income-families) program.<br>Disclaimer: This package is an independent wrapper. It is not endorsed by or affiliated with the Atlanta Fed. Results are estimates, not official program determinations. Check any figure against current program rules before publishing or using it for decisions.</sub>

With the package you can:

1. **Build a household** (ages, county, income, assets, and more).
2. **Estimate the minimum household budget**: what the household needs to pay for childcare, healthcare, food, housing, transportation, technology, and other necessities.
3. **Apply benefits and taxes**: SNAP, school meals, Head Start and Pre-K, Medicaid and ACA subsidies, EITC, CTC, and more.
4. **Compare net resources**: income plus benefits, minus taxes and expenses.

The budget methodology largely follows the work of United for ALICE. The benefit rules come from the Atlanta Fed's Policy Rules Database and Benefits Calculator.

## Installation

```r
# install.packages("remotes")
remotes::install_github("EdgarRys/PRD")
library(PRD)
```

## Quick start

```r
library(PRD)

# One household: a single parent (30) with two kids (5 and 3), $45,000 income,
# in Dallas County, TX
df <- create_data_frame(
  ruleYear    = 2024,
  locations   = "Dallas County, TX",
  income_grid = 45000,
  agePerson1  = 30,
  agePerson2  = 5,
  agePerson3  = 3
)

df <- minimum_household_budget(df)     # costs of basic needs
df <- benefits_tax_calculator(df)      # benefits, taxes and credits

prd_view(df)                           # trimmed view of the useful columns
```

`create_data_frame()` accepts several households at once. Pass more than one value in `locations` or `ruleYear` to get one row per combination.

## Example

[`examples/family_analysis.R`](examples/family_analysis.R) compares the same household in Dallas County, TX and Orange County, CA. It shows:

- costs before benefits, per year and per month (annual ÷ 12)
- benefits and taxes, with a choice of which programs to apply
- net resources for each county

Run it from the package folder:

```r
source("examples/family_analysis.R")
```

## Things to know

- **Healthcare before benefits** is the unsubsidized Marketplace cost, not employer coverage. Families at lower incomes are unlikely to have employer insurance.
- **Medicaid and the ACA subsidy can apply to the same family.** Eligibility is set person by person. Children on CHIP count as Medicaid/CHIP in this model, while parents may buy Marketplace coverage with a subsidy.
- **Expense totals are gross.** The ACA subsidy and Medicaid appear as transfers, not as reductions in expenses.
- **Results are estimates** for the rule year you choose. Check any figure you plan to publish against the official program rules.

## Repository layout

- `R/`: package code
- `data/`: rule tables and parameters used by the calculators
- `man/`: help pages
- `examples/`: worked examples
- `vignettes/`: longer write-ups
- `dev/` is not published. It holds the scripts that build the data.

