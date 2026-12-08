#####################################################################
# Downloads the Atlanta Fed PRD files listed in dev/UPDATING_FROM_ATLFED.md
# (upstream paths -> this package's paths) and reports whether anything
# changed. Files are copied byte-for-byte; nothing is edited.
#
# Writes changed=true/false to $GITHUB_OUTPUT and the list of changed files
# to changed_files.txt for the pull request body.
#####################################################################

base <- "https://raw.githubusercontent.com/Research-Division/policy-rules-database/main/"

files <- c(
  "functions/BenefitsCalculator_functions.R" = "R/BenefitsCalculator_functions.R",
  "functions/benefits_functions.R"          = "R/benefits_functions.R",
  "functions/expense_functions.R"           = "R/expense_functions.R",
  "functions/CCDF.R"                        = "R/CCDF.R",
  "functions/TANF.R"                        = "R/TANF.R",
  "prd_parameters/benefit.parameters.rdata"  = "data/benefit.parameters.rdata",
  "prd_parameters/expenses.rdata"            = "data/expenses.rdata",
  "prd_parameters/parameters.defaults.rdata" = "data/parameters.defaults.rdata",
  "prd_parameters/tables.rdata"              = "data/tables.rdata"
)

# The Atlanta Fed's R files use Windows line endings (CRLF); this repo stores
# them with Unix line endings (LF). Convert R files to LF before comparing, so
# a line-ending difference is not reported as a change. Binary .rdata files
# are copied as-is.
to_lf <- function(path) {
  lines <- readLines(path, warn = FALSE)
  writeLines(lines, path, sep = "\n", useBytes = TRUE)
}

changed <- character(0)

for (src in names(files)) {
  dest <- files[[src]]
  tmp  <- tempfile()
  download.file(paste0(base, src), tmp, mode = "wb", quiet = TRUE)
  if (grepl("\\.R$", src)) to_lf(tmp)

  old_hash <- if (file.exists(dest)) unname(tools::md5sum(dest)) else NA_character_
  new_hash <- unname(tools::md5sum(tmp))

  if (is.na(old_hash) || old_hash != new_hash) {
    file.copy(tmp, dest, overwrite = TRUE)
    changed <- c(changed, dest)
  }
}

writeLines(changed, "changed_files.txt")
cat("Changed files:", if (length(changed)) paste(changed, collapse = ", ") else "none", "\n")

out <- Sys.getenv("GITHUB_OUTPUT")
if (nzchar(out)) {
  cat(sprintf("changed=%s\n", tolower(length(changed) > 0)), file = out, append = TRUE)
}
