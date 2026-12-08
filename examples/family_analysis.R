#####################################################################
# Worked example: a single parent with two kids in two counties
#
#   1. Build the households
#   2. Costs BEFORE benefits (no program help; healthcare is the
#      unsubsidized Marketplace cost, since employer coverage is unlikely
#      at this income)
#   3. Apply benefits and taxes (SNAP, CTC, EITC, ...)
#   4. Compare net resources
#
# Run from the package folder:  source("examples/family_analysis.R")
#####################################################################

if (file.exists("DESCRIPTION") && requireNamespace("devtools", quietly = TRUE)) {
  devtools::load_all(quiet = TRUE)   # running from the source folder
} else {
  library(PRD)                        # installed package
}


# ---- 1. Households ----------------------------------------------------
# Same family in both counties: one parent (30), two kids (5 and 3),
# household income of $45,000, renting. empl_healthcare defaults to 0
# (no employer coverage), so healthcare runs through the Marketplace.
df <- create_data_frame(
  ruleYear    = 2024,
  locations   = c("Dallas County, TX", "Orange County, CA"),
  income_grid = 45000,
  agePerson1  = 30,
  agePerson2  = 5,
  agePerson3  = 3
)

# Budget step: childcare, food, rent, transportation, misc, utilities, tech
df <- minimum_household_budget(df)


# ---- 2. Costs before benefits -----------------------------------------
# A run with every benefit and tax switched off gives each cost with no
# program help. Healthcare then becomes the gross Marketplace cost
# (exp.healthcare.healthexchange plus out-of-pocket costs), with no ACA
# subsidy and no Medicaid.
before <- benefits_tax_calculator(
  df,
  APPLY_TANF = FALSE, APPLY_SSDI = FALSE, APPLY_SSI = FALSE,
  APPLY_CHILDCARE = FALSE, APPLY_CCDF = FALSE, APPLY_CDCTC = FALSE,
  APPLY_HEALTHCARE = FALSE, APPLY_SECTION8 = FALSE, APPLY_SNAP = FALSE,
  APPLY_SLP = FALSE, APPLY_WIC = FALSE, APPLY_RAP = FALSE, APPLY_FRSP = FALSE,
  APPLY_TAXES = FALSE, APPLY_EITC = FALSE, APPLY_CTC = FALSE
)

expense_cols <- c("exp.childcare", "exp.healthcare", "exp.food", "exp.rent",
                  "exp.transportation", "exp.misc", "exp.utilities", "exp.tech")

before_annual <- cbind(before[, c("countyortownName", "stateAbbrev", expense_cols)],
                       total.before.benefits = before$total.expenses)

# Monthly = annual / 12 (how rent and food are usually thought of)
before_monthly <- before_annual
before_monthly[c(expense_cols, "total.before.benefits")] <-
  round(before_annual[c(expense_cols, "total.before.benefits")] / 12, 2)

cat("\n== Basic-needs costs before benefits (per year) ==\n")
print(before_annual, row.names = FALSE)

cat("\n== Basic-needs costs before benefits (per month = annual / 12) ==\n")
print(before_monthly, row.names = FALSE)


# ---- 3. Apply benefits and taxes ----------------------------------------
# Switched on: SNAP, school meals, Head Start / Pre-K, Medicaid + ACA,
#              federal and state taxes, EITC, CTC.
# Switched off: TANF, CCDF, CDCTC, SSDI, SSI, Section 8, WIC, RAP, FRSP.
# Healthcare after benefits: the ACA subsidy and Medicaid show up as
# transfers (value.aca, value.medicaid), while total.expenses keeps the
# gross healthcare cost.
df <- benefits_tax_calculator(
  df,
  APPLY_TANF = FALSE, APPLY_CCDF = FALSE, APPLY_CDCTC = FALSE,
  APPLY_SSDI = FALSE, APPLY_SSI = FALSE,
  APPLY_SECTION8 = FALSE, APPLY_WIC = FALSE, APPLY_RAP = FALSE, APPLY_FRSP = FALSE,
  APPLY_CHILDCARE = TRUE, APPLY_HEADSTART = TRUE, APPLY_PREK = TRUE,
  APPLY_HEALTHCARE = TRUE, APPLY_MEDICAID_ADULT = TRUE, APPLY_MEDICAID_CHILD = TRUE,
  APPLY_ACA = TRUE,
  APPLY_SNAP = TRUE, APPLY_SLP = TRUE,
  APPLY_TAXES = TRUE, APPLY_EITC = TRUE, APPLY_CTC = TRUE
)

benefit_cols <- c("value.snap", "value.schoolmeals", "value.HeadStart", "value.PreK",
                  "value.medicaid", "value.aca", "value.ctc", "value.eitc")

cat("\n== Benefits and credits received (per year) ==\n")
print(df[, c("countyortownName", "stateAbbrev", benefit_cols)], row.names = FALSE)

tax_cols <- c("tax.income.fed", "tax.income.state", "tax.FICA")

cat("\n== Taxes paid (per year) ==\n")
print(df[, c("countyortownName", "stateAbbrev", tax_cols)], row.names = FALSE)


# ---- 4. Net resources comparison ----------------------------------------
# NetResources is calculated by the package (see function.createVars):
# income + transfers - taxes - expenses.
net <- df[, c("countyortownName", "stateAbbrev",
              "total.expenses", "total.transfers", "total.taxes", "NetResources")]

cat("\n== Net resources comparison (per year) ==\n")
print(net, row.names = FALSE)

# Expenses after benefits, monthly (annual / 12). Healthcare here is the gross
# cost; the ACA subsidy and Medicaid are in the transfers column above.
cat("\n== Total expenses after benefits (per month = annual / 12) ==\n")
print(data.frame(countyortownName = net$countyortownName,
                 stateAbbrev = net$stateAbbrev,
                 total.expenses.annual = net$total.expenses,
                 total.expenses.monthly = round(net$total.expenses / 12, 2)),
      row.names = FALSE)

cat("\nDallas minus Orange net resources: ",
    format(net$NetResources[1] - net$NetResources[2], big.mark = ","), "\n", sep = "")
