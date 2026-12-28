* Append the two rounds and create the analysis variables

use "output/children_2018.dta", clear
append using "output/children_2023.dta"

gen cid = id18
replace cid = indid if cid == ""
isid cid round

* Samples
gen in_age  = inrange(age, 7, 22)
gen has_mh  = !missing(mh_par)
gen has_y   = !missing(yrschl)
gen panelhh = (hh18 != "")
gen elig    = in_age & has_mh & has_y & panelhh
gen elig6   = has_mh & has_y & panelhh

bysort hh18: egen hh_2018 = max(elig & round == 2018)
bysort hh18: egen hh_2023 = max(elig & round == 2023)
gen hhpanel = hh_2018 & hh_2023 & panelhh
gen s_hh    = elig & hhpanel
gen s_hh6   = elig6 & hhpanel

bysort cid: egen c_2018 = max(elig & round == 2018)
bysort cid: egen c_2023 = max(elig & round == 2023)
gen s_child = elig & c_2018 & c_2023

* Schooling outcomes
gen spi_raw = yrschl/(age - 6) if age >= 7
gen spi_gt1 = (spi_raw > 1) if !missing(spi_raw)
gen spi     = min(spi_raw, 1) if !missing(spi_raw)
gen behind  = (age - 6 - yrschl >= 2) if age >= 7 & !missing(yrschl)

* Years of schooling standardized by age and round
preserve
keep if elig6
collapse (mean) yrs_mean = yrschl (sd) yrs_sd = yrschl [aw=w], by(age round)
save "output/years_by_age.dta", replace
restore
merge m:1 age round using "output/years_by_age.dta", nogen
gen yrs_z = (yrschl - yrs_mean)/yrs_sd if elig6

* Parental well-being
gen mh10 = mh_par/10
gen f10  = f_who5/10
gen m10  = m_who5/10
gen both_who5 = !missing(f_who5) & !missing(m_who5)
gen self_par  = (missing(f_who5) | f_self == 1) & (missing(m_who5) | m_self == 1) if has_mh

sum spi [aw=w] if s_hh
gen z_spi = (spi - r(mean))/r(sd)
sum mh_par [aw=w] if s_hh
gen z_mh = (mh_par - r(mean))/r(sd)

* Same parents in both rounds
bysort cid (round): gen same_f = fth_present[1] == fth_present[_N] & f_id18[1] == f_id18[_N] & (f_id18[1] != "" | fth_present[1] == 0)
bysort cid (round): gen same_m = mth_present[1] == mth_present[_N] & m_id18[1] == m_id18[_N] & (m_id18[1] != "" | mth_present[1] == 0)
gen same_par = same_f & same_m if s_child

* Child characteristics
gen girl  = (sex == 2)
gen rural = (urban == 2)
gen old   = (age >= 15)
gen agesq = age^2

* Controls: missing values set to zero, with a missing dummy
gen c_wealth = wealth
gen c_hhsize = hhsize
gen c_dep    = dep_ratio
gen c_paremp = par_emp
gen c_wealth_m = missing(c_wealth)
gen c_hhsize_m = missing(c_hhsize)
gen c_dep_m    = missing(c_dep)
gen c_paremp_m = missing(c_paremp)
replace c_wealth = 0 if c_wealth_m == 1
replace c_hhsize = 0 if c_hhsize_m == 1
replace c_dep    = 0 if c_dep_m == 1
replace c_paremp = 0 if c_paremp_m == 1
gen fth_absent = 1 - fth_present
gen mth_absent = 1 - mth_present

* Fixed effects, PSU and weight in 2018
egen hhfe    = group(hh18)
egen childfe = group(cid)
gen psu_2018 = psu if round == 2018
bysort hh18: egen psu18 = max(psu_2018)
replace psu18 = psu if missing(psu18)
gen double w_2018 = w if round == 2018
bysort cid: egen double w18 = max(w_2018)
replace w18 = w if missing(w18)

label var spi         "Schooling progress index (capped at 1)"
label var spi_raw     "Schooling progress index (uncapped)"
label var spi_gt1     "SPI above 1 before capping"
label var yrschl      "Years of schooling"
label var behind      "Two or more years behind grade for age"
label var mh_par      "Parental WHO-5 score (0--100)"
label var f_who5      "Father's WHO-5 score (0--100)"
label var m_who5      "Mother's WHO-5 score (0--100)"
label var mh10        "Parental WHO-5 score (per 10 points)"
label var f10         "Father's WHO-5 score (per 10 points)"
label var m10         "Mother's WHO-5 score (per 10 points)"
label var z_mh        "Parental WHO-5 score (standardized)"
label var girl        "Girl"
label var rural       "Rural"
label var age         "Age"
label var agesq       "Age squared"
label var wealth      "Household wealth index"
label var hhsize      "Household size"
label var dep_ratio   "Dependency ratio"
label var par_emp     "At least one coresident parent employed"
label var c_wealth    "Household wealth index"
label var c_hhsize    "Household size"
label var c_dep       "Dependency ratio"
label var c_paremp    "At least one coresident parent employed"
label var fth_present "Father in household"
label var mth_present "Mother in household"
label var fth_absent  "Father not in household"
label var mth_absent  "Mother not in household"
label var f_yrschl    "Father's years of schooling"
label var m_yrschl    "Mother's years of schooling"
label var split_hh    "Lives in a split-off household"

save "output/analysis.dta", replace
