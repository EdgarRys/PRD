#####################################################################
# This file creates the function users call to build a data frame
# that is compatible with the PRD.
#
# All household logic (number of adults/kids, income split, county
# merges, filing status, etc.) lives in the Atlanta Fed's
# function.createData() in BenefitsCalculator_functions.R. This wrapper
# only collects the inputs and calls it, so new pulls of the ATL Fed
# code are picked up automatically.
#######################################################################


#' Create a data frame with your own inputs
#'
#' @description
#' Using your own set of household characteristics (ages, incomes, locations, etc.) create a data frame that is compatible with the Atlanta Fed Policy Rules Database
#' @param ruleYear Policy rule year(s). A vector such as \code{c(2022, 2023)} creates rows for each year
#' @param locations County(ies) in the form "County Name, ST". Use "all" for every county in the U.S.
#' @param income_start Household incomes will start with this value
#' @param income_end Household incomes will end with this value
#' @param income_increase_by Increase the household income by this interval
#' @param income_grid Optional vector of household incomes, e.g. \code{c(0, 15000, 42000)}. If supplied, it overrides income_start, income_end and income_increase_by
#' @param agePerson1 Age of the first person, must be 19+
#' @param agePerson2 Age of the second person
#' @param agePerson3 Age of the third person
#' @param agePerson4 Age of the fourth person
#' @param agePerson5 Age of the fifth person
#' @param agePerson6 Age of the sixth person
#' @param agePerson7 Age of the seventh person (children only)
#' @param agePerson8 Age of the eighth person (children only)
#' @param agePerson9 Age of the ninth person (children only)
#' @param agePerson10 Age of the tenth person (children only)
#' @param agePerson11 Age of the eleventh person (children only)
#' @param agePerson12 Age of the twelfth person (children only)
#' @param married Is person1 married? (1-yes/0-no)
#' @param disability1 Does person1 have a disability? (1-yes/0-no)
#' @param disability2 Does person2 have a disability? (1-yes/0-no)
#' @param disability3 Does person3 have a disability? (1-yes/0-no)
#' @param disability4 Does person4 have a disability? (1-yes/0-no)
#' @param disability5 Does person5 have a disability? (1-yes/0-no)
#' @param disability6 Does person6 have a disability? (1-yes/0-no)
#' @param disability7 Does person7 have a disability? (1-yes/0-no)
#' @param disability8 Does person8 have a disability? (1-yes/0-no)
#' @param disability9 Does person9 have a disability? (1-yes/0-no)
#' @param disability10 Does person10 have a disability? (1-yes/0-no)
#' @param disability11 Does person11 have a disability? (1-yes/0-no)
#' @param disability12 Does person12 have a disability? (1-yes/0-no)
#' @param prev_ssi Has a disabled family member ever received the SSI benefit? Does not have to currently receive the benefit (1-yes/0-no)
#' @param ssdiPIA1 SSDI dollar amount received by disabled worker person1
#' @param ssdiPIA2 SSDI dollar amount received by disabled worker person2
#' @param ssdiPIA3 SSDI dollar amount received by disabled worker person3
#' @param ssdiPIA4 SSDI dollar amount received by disabled worker person4
#' @param ssdiPIA5 SSDI dollar amount received by disabled worker person5
#' @param ssdiPIA6 SSDI dollar amount received by disabled worker person6
#' @param blind1 Is person1 blind (1-yes/0-no)
#' @param blind2 Is person2 blind (1-yes/0-no)
#' @param blind3 Is person3 blind (1-yes/0-no)
#' @param blind4 Is person4 blind (1-yes/0-no)
#' @param blind5 Is person5 blind (1-yes/0-no)
#' @param blind6 Is person6 blind (1-yes/0-no)
#' @param income.investment Income from investments, primarily used in asset tests
#' @param income.gift Gift income, primarily used in asset tests
#' @param income.child_support Income from child support
#' @param empl_healthcare Does job provide health insurance? (1-yes/0-no)
#' @param ownorrent "own" or "rent" home
#' @param assets.cash Amount of cash in checking and savings accounts
#' @param assets.car1 Amount that vehicle is worth
#' @param disab.work.exp Amount spent that allows disabled family members to work - includes cost of special equipment
#'
#' @return A data frame with one row per location x rule year x income (x any other input given as a vector)
#'
#' @examples
#' \dontrun{
#' # single parent with a 5-year-old in two Georgia counties
#' df <- create_data_frame(ruleYear = c(2022, 2023),
#'                         locations = c("Fulton County, GA", "DeKalb County, GA"),
#'                         income_grid = c(0, 25000, 50000),
#'                         agePerson1 = 30, agePerson2 = 5)
#' df <- minimum_household_budget(df)
#' df <- benefits_tax_calculator(df)
#' }
#'
#' @import dplyr
#' @importFrom tidyr separate
#' @importFrom matrixStats rowMins rowMaxs
#' @export
create_data_frame<-function(ruleYear=2023
                            , locations="Fulton County, GA"
                            , income_start=0, income_end=100000, income_increase_by=10000
                            , income_grid=NULL
                            , agePerson1=25, agePerson2=NA, agePerson3=NA, agePerson4=NA, agePerson5=NA, agePerson6=NA, agePerson7=NA, agePerson8=NA, agePerson9=NA, agePerson10=NA, agePerson11=NA, agePerson12=NA
                            , married=0
                            , disability1=0, disability2=0, disability3=0, disability4=0, disability5=0, disability6=0, disability7=0, disability8=0, disability9=0, disability10=0, disability11=0, disability12=0
                            , prev_ssi=0, ssdiPIA1=0, ssdiPIA2=0, ssdiPIA3=0, ssdiPIA4=0, ssdiPIA5=0, ssdiPIA6=0
                            , blind1=0, blind2=0, blind3=0, blind4=0, blind5=0, blind6=0
                            , income.investment=0, income.gift=0, income.child_support=0
                            , empl_healthcare=0
                            , ownorrent="rent"
                            , assets.cash=0, assets.car1=0
                            , disab.work.exp=0){

  # "all" counties - same expansion the ATL Fed code uses
  if (length(locations)==1 && locations=="all") {
    locations<-paste(table.countypop$countyortownName, table.countypop$stateAbbrev, sep=", ")
  }

  # With an income grid, build each household at income = 1 and scale up afterwards.
  # All income columns the ATL Fed code creates are proportional to income, so this
  # gives the same result as building each income directly.
  use_grid<-!is.null(income_grid)
  if (use_grid) {
    income_start<-1; income_end<-1; income_increase_by<-1
  }

  # inputs in the list format function.createData() expects
  inputs<-list(ruleYear=ruleYear
               , income_start=income_start, income_end=income_end, income_increase_by=income_increase_by
               , agePerson1=agePerson1, agePerson2=agePerson2, agePerson3=agePerson3, agePerson4=agePerson4, agePerson5=agePerson5, agePerson6=agePerson6
               , agePerson7=agePerson7, agePerson8=agePerson8, agePerson9=agePerson9, agePerson10=agePerson10, agePerson11=agePerson11, agePerson12=agePerson12
               , married=married
               , disability1=disability1, disability2=disability2, disability3=disability3, disability4=disability4, disability5=disability5, disability6=disability6
               , disability7=disability7, disability8=disability8, disability9=disability9, disability10=disability10, disability11=disability11, disability12=disability12
               , ssdiPIA1=ssdiPIA1, ssdiPIA2=ssdiPIA2, ssdiPIA3=ssdiPIA3, ssdiPIA4=ssdiPIA4, ssdiPIA5=ssdiPIA5, ssdiPIA6=ssdiPIA6
               , blind1=blind1, blind2=blind2, blind3=blind3, blind4=blind4, blind5=blind5, blind6=blind6
               , income.investment=income.investment, income.gift=income.gift, income.child_support=income.child_support
               , empl_healthcare=empl_healthcare
               , ownorrent=ownorrent
               , assets.cash=assets.cash, assets.car1=assets.car1
               , disab.work.exp=disab.work.exp)

  # function.createData() checks `locations=="all"` with if(), which only accepts one
  # value, so pass the counties to it one at a time.
  data<-bind_rows(lapply(locations, function(loc){
    inputs$locations<-loc
    function.createData(inputs)
  }))

  if (use_grid) {
    income_cols<-intersect(c("income", "income_tm12", paste0("income", 1:6)), names(data))
    data<-data[rep(seq_len(nrow(data)), each=length(income_grid)), , drop=FALSE]
    scale<-rep(as.numeric(income_grid), length.out=nrow(data))
    data[income_cols]<-data[income_cols]*scale
    rownames(data)<-NULL
  }

  # the ATL Fed code always sets prev_ssi to 0; keep the user's value
  data$prev_ssi<-prev_ssi

  # useful columns first (see pkgColumns.R)
  return(prd_order_columns(data))

}
