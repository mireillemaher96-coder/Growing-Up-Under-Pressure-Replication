* Figures 1 and 2

set scheme s1mono

* Figure 1: schooling progress index by age
use "output/analysis.dta", clear
keep if s_hh
collapse (mean) spi [aw=w], by(age round)
twoway (connected spi age if round == 2018, msymbol(O) lpattern(solid)) ///
    (connected spi age if round == 2023, msymbol(Th) lpattern(dash)), ///
    xtitle("Age (years)") ytitle("Mean schooling progress index (0-1)") ///
    xlabel(7(1)22) ylabel(0.6(0.1)1, angle(0) format(%3.1f)) ///
    legend(order(1 "2018" 2 "2023") rows(1) position(6)) graphregion(color(white))
graph export "output/figure_1.pdf", replace

* Figure 2: change in the parental WHO-5 score
use "output/analysis.dta", clear
keep if s_hh
collapse (mean) mh_par w, by(hh18 round)
reshape wide mh_par w, i(hh18) j(round)
gen change = mh_par2023 - mh_par2018
gen weight = round(w2018)
histogram change [fw=weight], width(4) start(-102) percent ///
    xtitle("Change in parental WHO-5 score, 2018 to 2023 (points, 0-100 scale)") ///
    ytitle("Percent of households (weighted)") ///
    xlabel(-100(20)100) ylabel(, angle(0) format(%3.0f)) graphregion(color(white))
graph export "output/figure_2.pdf", replace
