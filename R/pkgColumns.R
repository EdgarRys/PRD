#####################################################################
# Column ordering for the data frames returned by the PRD functions.
#
# The ATL Fed code creates a column for every possible person (1-12) and
# every program, so most columns are empty for any given household. These
# helpers put the useful columns first. Columns are only moved, never
# changed, and the ATL Fed code finds columns by name, so the order does
# not affect any results.
#######################################################################


# TRUE for a column that is all NA, all 0 or all "" across every row
prd_is_empty<-function(x){
  if (is.list(x)) return(FALSE)
  x<-x[!is.na(x)]
  if (length(x)==0) return(TRUE)
  if (is.numeric(x) || is.logical(x)) return(all(x==0))
  if (is.character(x) || is.factor(x)) return(all(as.character(x)==""))
  FALSE
}


# Splits the column names into the groups used for ordering
prd_column_groups<-function(data){

  nms<-names(data)
  empty<-vapply(data, prd_is_empty, logical(1))

  keys<-intersect(c("countyortownName", "stateAbbrev", "ruleYear", "income"), nms)

  ages<-grep("^agePerson[0-9]+$", nms, value=TRUE)
  household<-intersect(c("famsize", "numadults", "numkids", "married", "ownorrent", ages[!empty[ages]]), nms)

  bottom<-intersect(c("NetResources", "AfterTaxIncome", "total.transfers", "total.taxes", "total.expenses"), nms)

  pinned<-c(keys, household, bottom)
  rest<-setdiff(nms, pinned)

  # per-person columns: income1, disability3, childcare.exp.person1, value.ssiAdlt1, hadssi2, ...
  is_person<-grepl("(person|Person|Adlt|Child|ssi)[0-9]+$", rest) |
    grepl("^(income|disability|blind|ssdiPIA)[0-9]+$", rest)
  is_stage<-grepl("^(exp|value|netexp|tax)\\.", rest)
  rest_empty<-empty[rest]

  list(pinned=pinned,
       stage=rest[is_stage & !is_person & !rest_empty],
       other=rest[!is_stage & !is_person & !rest_empty],
       person=rest[is_person & !rest_empty],
       empty=rest[rest_empty])
}


# Reorders columns: keys, household, bottom line, household-level costs/benefits/taxes,
# other columns, per-person columns, then empty columns (all NA or 0)
prd_order_columns<-function(data){
  g<-prd_column_groups(data)
  data[unlist(g, use.names=FALSE)]
}


#' View the columns that matter
#'
#' @description
#' Returns a trimmed copy of a PRD data frame for viewing. Columns that are
#' empty for every row (all NA or all 0, such as agePerson4 or value.HeadStart
#' when no one qualifies) are dropped, and so are per-person columns unless
#' \code{person_detail = TRUE}.
#'
#' The data frames returned by \code{create_data_frame()},
#' \code{minimum_household_budget()} and \code{benefits_tax_calculator()} keep
#' every column (the next step needs them) but put the useful ones first.
#' Use \code{prd_view()} only to look at results. Do not pass its output back
#' into the pipeline.
#'
#' Loading PRD with \code{library(PRD)} sets \code{options(scipen = 999)} so
#' dollar amounts print in full instead of in scientific notation. The previous
#' setting is restored when the package is detached.
#'
#' @param data A data frame returned by any of the PRD functions
#' @param person_detail Keep the non-empty per-person columns (e.g. income1, value.ssiAdlt1)?
#' @return A data frame with only the non-empty columns, useful ones first
#'
#' @examples
#' \dontrun{
#' df <- create_data_frame(agePerson1 = 30, agePerson2 = 5)
#' df <- minimum_household_budget(df)
#' df <- benefits_tax_calculator(df)
#' View(prd_view(df))
#' }
#' @export
prd_view<-function(data, person_detail=FALSE){
  g<-prd_column_groups(data)
  keep<-c(g$pinned, g$stage, g$other, if (person_detail) g$person)
  data[keep]
}
