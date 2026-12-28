* Retention models, inverse probability weights and Appendix Table A6

* Child level
use "output/analysis.dta", clear
keep if round == 2018 & elig & (age <= 17 | s_child)
gen spi0 = spi
gen f_yrschl_m = missing(f_yrschl)
gen m_yrschl_m = missing(m_yrschl)
replace f_yrschl = 0 if f_yrschl_m == 1
replace m_yrschl = 0 if m_yrschl_m == 1

eststo clear
eststo: logit s_child girl age agesq spi0 mh10 rural $controls f_yrschl m_yrschl f_yrschl_m m_yrschl_m ///
    [pw=w], vce(cluster hhfe) asis
predict double p, pr
gen double ipw_child = 1/p
keep cid ipw_child
save "output/ipw_child.dta", replace

* Household level
use "output/analysis.dta", clear
keep if round == 2018 & elig
gen nkids = 1
gen f_yrschl_m = missing(f_yrschl)
gen m_yrschl_m = missing(m_yrschl)
collapse (mean) mh10 wealth hhsize dep_ratio rural f_yrschl m_yrschl girl age par_emp expan_hh ///
    (max) hhpanel c_wealth_m c_hhsize_m c_dep_m c_paremp_m f_yrschl_m m_yrschl_m (sum) nkids, by(hh18)
rename (wealth hhsize dep_ratio par_emp) (c_wealth c_hhsize c_dep c_paremp)
replace c_wealth = 0 if missing(c_wealth)
replace c_hhsize = 0 if missing(c_hhsize)
replace c_dep    = 0 if missing(c_dep)
replace c_paremp = 0 if missing(c_paremp)
replace f_yrschl = 0 if missing(f_yrschl)
replace m_yrschl = 0 if missing(m_yrschl)

eststo: logit hhpanel mh10 c_wealth c_hhsize c_dep rural f_yrschl m_yrschl girl age nkids c_paremp ///
    c_wealth_m c_hhsize_m c_dep_m c_paremp_m f_yrschl_m m_yrschl_m [pw=expan_hh], vce(robust) asis
predict double p, pr
gen double ipw_hh = 1/p
keep hh18 ipw_hh
save "output/ipw_hh.dta", replace

use "output/analysis.dta", clear
merge m:1 cid using "output/ipw_child.dta", nogen
merge m:1 hh18 using "output/ipw_hh.dta", nogen
gen double w_ipw_child = w*ipw_child
gen double w_ipw_hh    = w*ipw_hh
save "output/analysis.dta", replace

* Table A6
esttab using "output/table_A6.tex", replace booktabs label b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    nonotes nogaps eqlabels(none) mtitles("Child level" "Household level") ///
    keep(mh10 spi0 girl age agesq rural c_wealth c_hhsize c_dep c_paremp fth_absent mth_absent f_yrschl m_yrschl nkids) ///
    order(mh10 spi0 girl age agesq rural c_wealth c_hhsize c_dep c_paremp fth_absent mth_absent f_yrschl m_yrschl nkids) ///
    coeflabels(spi0 "Schooling progress index" nkids "Number of eligible children" ///
    girl "Girl / share of girls" age "Age / mean age of children") ///
    stats(N r2_p, labels("Observations" "Pseudo R2") fmt(%9.0fc 3))
