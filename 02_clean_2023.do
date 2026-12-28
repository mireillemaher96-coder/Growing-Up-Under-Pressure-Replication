* Clean ELMPS 2023

use hhid indid pn age sex fthcode mthcode marital yrschl q2502_1 q2502_2 q2502_3 q2502_4 q2502_5 ///
    wealth hhsize urban expan_indiv expan_hh psu usemp1 hhtype visit_m visit_date q1008 hhid_18 indid_18 ///
    using "data/elmps 2023 xs v2.0 all.dta", clear

gen round = 2023
gen id18 = indid_18
gen split_hh = (hhtype == 2)

* 2018 household of origin (empty for refresher households)
gen hh18 = hhid_18
bysort hhid (hh18): replace hh18 = hh18[_N]

* WHO-5 score, 0-100
recode q2502_* (1=5) (2=4) (3=3) (4=2) (5=1) (6=0) (else=.)
gen who5 = 4*(q2502_1 + q2502_2 + q2502_3 + q2502_4 + q2502_5)

* Answered the questionnaire in person
gen self = (q1008 == 1) if !missing(q1008)

* Dependency ratio
gen dependent = age < 15 | (age > 64 & age < .)
gen working   = inrange(age, 15, 64)
bysort hhid: egen n_dependent = total(dependent)
bysort hhid: egen n_working   = total(working)
gen dep_ratio = n_dependent/n_working if n_working > 0

* Weight
gen double w = expan_indiv
replace w = expan_hh if missing(w)

save "output/roster_2023.dta", replace

* Fathers
use "output/roster_2023.dta", clear
keep hhid pn id18 who5 usemp1 yrschl self
rename (pn id18 who5 usemp1 yrschl self) (fthcode f_id18 f_who5 f_usemp1 f_yrschl f_self)
save "output/fathers_2023.dta", replace

* Mothers
use "output/roster_2023.dta", clear
keep hhid pn id18 who5 usemp1 yrschl self
rename (pn id18 who5 usemp1 yrschl self) (mthcode m_id18 m_who5 m_usemp1 m_yrschl m_self)
save "output/mothers_2023.dta", replace

* Children aged 6-22 living with at least one parent
use "output/roster_2023.dta", clear
keep if inrange(age, 6, 22)
merge m:1 hhid fthcode using "output/fathers_2023.dta", keep(master match)
gen fth_present = (_merge == 3)
drop _merge
merge m:1 hhid mthcode using "output/mothers_2023.dta", keep(master match)
gen mth_present = (_merge == 3)
drop _merge
keep if fth_present == 1 | mth_present == 1

* Parental score: mean of the parents living with the child
egen mh_par  = rowmean(f_who5 m_who5)
gen  par_emp = max(f_usemp1, m_usemp1)

save "output/children_2023.dta", replace
