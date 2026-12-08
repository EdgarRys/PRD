#####################################################################
# This file gathers our Benefits Calculator Functions and
# creates the end-user functions available in the PRD Package
#######################################################################


#' Estimate the costs of household basics necessary to live and work in the modern economy
#'
#' @description
#' Apply the Minimum Household Budget which is comprised of the estimated costs for childcare, housing, food, healthcare, transportation, technology to the data frame. The methodology largely reflects the work of United for ALICE.
#' @param data Data frame that must be prepared before estimating the Minimum Household Budget
#' @return This function applies expenses to the data frame
#' @importFrom tidyr drop_na
#' @export
minimum_household_budget<-function(data){

  # budget.ALICE ("survivalforcliff" for PRD use) is set inside the package in zzz.R

  # apply expenses to households
 data<- BenefitsCalculator.ALICEExpenses(data)

 # useful columns first (see pkgColumns.R)
 return(prd_order_columns(data))

}






#' The Atlanta Fed Policy Rules Database
#'
#' @description
#' Apply the benefits and tax policy rules to the data with a given set of demographic information. Benefits include Cash Payments, Childcare, Healthcare, Food and Housing, Taxes and Tax Credits.
#' @param data Data frame that must have the Minimum Household Budget expenses
#' @param APPLY_TANF TANF switch
#' @param APPLY_SSDI SSDI switch
#' @param APPLY_SSI SSI switch
#' @param APPLY_CHILDCARE If set to 'FALSE' will skip all childcare related benefits
#' @param APPLY_HEADSTART Runs head start and early head start rules
#' @param APPLY_PREK Pre-K switch
#' @param APPLY_CCDF CCDF switch
#' @param contelig.ccdf Set to 'TRUE' for continuous eligibility rules. Set to 'FALSE' for initial eligibility rules
#' @param contelig.headstart Set to 'TRUE' for continuous eligibility rules. Set to 'FALSE' for initial eligibility rules
#' @param contelig.earlyheadstart Set to 'TRUE' for continuous eligibility rules. Set to 'FALSE' for initial eligibility rules
#' @param APPLY_HEALTHCARE If set to 'FALSE' will skip all healthcare related benefits
#' @param APPLY_MEDICAID_ADULT Medicaid for adults switch
#' @param APPLY_MEDICAID_CHILD Medicaid for children switch
#' @param APPLY_ACA ACA subsidies switch
#' @param APPLY_SECTION8 Housing Choice Voucher switch
#' @param APPLY_SNAP SNAP switch
#' @param APPLY_SLP School Lunch Programs include NSLP and SBP
#' @param APPLY_WIC WIC switch
#' @param APPLY_RAP Connecticut specific housing program
#' @param APPLY_FRSP D.C. specific housing program
#' @param APPLY_TAXES If set to 'FALSE' will skip all tax related rules
#' @param APPLY_EITC Applies federal and state policies if available in the PRD
#' @param APPLY_CTC Applies federal and state policies if available in the PRD
#' @param APPLY_CDCTC Applies federal and state policies if available in the PRD
#' @param k_ftorpt Kindergarten full-time (FT) or part-time (PT)
#' @param schoolagesummercare Don't change - Benefits Calculator not yet set up to handle FT - full time
#' @param headstart_ftorpt Will use the same for both Head Start & Early Head Start: PT or FT
#' @param preK_ftorpt Full-time or Part-time Pre-K switch
#' @export
benefits_tax_calculator<-function(data, APPLY_TANF=FALSE, APPLY_SSDI=FALSE, APPLY_SSI=FALSE
                        ,APPLY_CHILDCARE=TRUE, APPLY_HEADSTART=TRUE, APPLY_CCDF=TRUE, APPLY_PREK=TRUE, contelig.ccdf = TRUE, contelig.headstart = TRUE, contelig.earlyheadstart = TRUE
                        ,APPLY_HEALTHCARE=TRUE, APPLY_MEDICAID_ADULT=TRUE, APPLY_MEDICAID_CHILD=TRUE, APPLY_ACA=TRUE
                        ,APPLY_SECTION8=TRUE, APPLY_SNAP=TRUE, APPLY_SLP=TRUE, APPLY_WIC=TRUE, APPLY_RAP=FALSE, APPLY_FRSP=FALSE
                        ,APPLY_TAXES=TRUE, APPLY_EITC=TRUE, APPLY_CTC=TRUE, APPLY_CDCTC=TRUE
                        ,k_ftorpt="FT", schoolagesummercare="PT", headstart_ftorpt="PT", preK_ftorpt="PT"
                        ){

  # Arguments are passed by name so a reordered signature in a new ATL Fed pull
  # can't silently shift switches into the wrong slots.
  data<-BenefitsCalculator.OtherBenefits(data, APPLY_TANF=APPLY_TANF, APPLY_SSDI=APPLY_SSDI, APPLY_SSI=APPLY_SSI)
  data<-BenefitsCalculator.Childcare(data, APPLY_CHILDCARE=APPLY_CHILDCARE, APPLY_HEADSTART=APPLY_HEADSTART, APPLY_PREK=APPLY_PREK, APPLY_CCDF=APPLY_CCDF
                                     , contelig.ccdf=contelig.ccdf, contelig.headstart=contelig.headstart, contelig.earlyheadstart=contelig.earlyheadstart
                                     , k_ftorpt=k_ftorpt, schoolagesummercare=schoolagesummercare, headstart_ftorpt=headstart_ftorpt, preK_ftorpt=preK_ftorpt)
  data<-BenefitsCalculator.Healthcare(data, APPLY_HEALTHCARE=APPLY_HEALTHCARE, APPLY_MEDICAID_ADULT=APPLY_MEDICAID_ADULT, APPLY_MEDICAID_CHILD=APPLY_MEDICAID_CHILD, APPLY_ACA=APPLY_ACA)
  data<-BenefitsCalculator.FoodandHousing(data, APPLY_SECTION8=APPLY_SECTION8, APPLY_SNAP=APPLY_SNAP, APPLY_SLP=APPLY_SLP, APPLY_WIC=APPLY_WIC, APPLY_RAP=APPLY_RAP, APPLY_FRSP=APPLY_FRSP)
  data<-BenefitsCalculator.TaxesandTaxCredits(data, APPLY_EITC=APPLY_EITC, APPLY_CTC=APPLY_CTC, APPLY_CDCTC=APPLY_CDCTC, APPLY_TAXES=APPLY_TAXES)
  data<-function.createVars(data)

  # useful columns first (see pkgColumns.R)
  return(prd_order_columns(data))
}
