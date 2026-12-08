###########################
# description: when the package is loaded, the ATL Fed data tables are loaded
#   into the package's own namespace (not the user's workspace). The ATL Fed
#   functions look up tables such as table.countypop by bare name, and they
#   search their own namespace first, so they find them there.
##########################

.onLoad <- function(libname, pkgname){

  ns <- asNamespace(pkgname)

  utils::data(benefit.parameters, expenses, tables, parameters.defaults,
              package = pkgname, envir = ns)

  # The ATL Fed .rdata files also contain leftovers from their R sessions
  # (usernames, internal folder paths, a random seed, etc.). None are used by
  # the code, so drop them. The .rdata files themselves stay exactly as the
  # ATL Fed provides them.
  leftovers <- c(".Random.seed", "user", "username", "prd_directory",
                 "dir.benefitsexpenses", "dir.cliffpicture", "dir.wagegrowth",
                 "dir.website", "yr", "housingYr", "%notin%", "mass_replace_df")
  suppressWarnings(rm(list = leftovers, envir = ns))

  # Expense setting read by the ATL Fed expense functions. "survivalforcliff"
  # is the version used for the PRD.
  assign("budget.ALICE", "survivalforcliff", envir = ns)

}


# Print dollar amounts in full (100000, not 1e+05) while PRD is attached.
# The user's previous setting is saved and put back on detach.
.prd_env <- new.env(parent = emptyenv())

.onAttach <- function(libname, pkgname){
  .prd_env$old_scipen <- getOption("scipen")
  options(scipen = 999)
}

.onDetach <- function(libpath){
  if (!is.null(.prd_env$old_scipen)) options(scipen = .prd_env$old_scipen)
}
