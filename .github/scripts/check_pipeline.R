#####################################################################
# Pipeline check run on each update before a pull request is opened.
# Same steps as dev/UPDATING_FROM_ATLFED.md, plus the worked example.
# Stops with an error if anything fails.
#####################################################################

library(PRD)

# income_grid pins one income; the default income range gives 11 rows
d <- create_data_frame(agePerson1 = 30, agePerson2 = 5, income_grid = 45000)
d <- minimum_household_budget(d)
d <- benefits_tax_calculator(d)

stopifnot(nrow(d) == 1, "NetResources" %in% names(d), "value.snap" %in% names(d))
cat("Pipeline check passed: one row with NetResources and value.snap\n")

# Worked example (runs the full two-county comparison)
source("examples/family_analysis.R", echo = FALSE)
cat("Worked example ran without error\n")
