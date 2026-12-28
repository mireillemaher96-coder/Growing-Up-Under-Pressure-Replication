* Appendix tables (Table A6 is in 04_attrition_weights.do)

use "output/analysis.dta", clear

* Table A1: parents living with the child
gen both_parents = fth_present & mth_present if s_hh
gen father_only  = fth_present & !mth_present if s_hh
gen mother_only  = !fth_present & mth_present if s_hh
gen both_scores  = both_who5 if s_hh
gen father_score = !missing(f_who5) & missing(m_who5) if s_hh
gen mother_score = missing(f_who5) & !missing(m_who5) if s_hh
gen father_miss  = missing(f_who5) if fth_present & in_age & has_y & panelhh
gen mother_miss  = missing(m_who5) if mth_present & in_age & has_y & panelhh
label var both_parents "Both parents"
label var father_only  "Father only"
label var mother_only  "Mother only"
label var both_scores  "Average of both scores"
label var father_score "Father's score only"
label var mother_score "Mother's score only"
label var father_miss  "Father present, score missing"
label var mother_miss  "Mother present, score missing"
tabstat both_parents father_only mother_only both_scores father_score mother_score father_miss mother_miss ///
    [aw=w], by(round) stat(mean) save
matrix A1 = r(Stat1)', r(Stat2)'
matrix colnames A1 = 2018 2023
esttab matrix(A1, fmt(3)) using "output/table_A1.tex", replace booktabs label nomtitles
sum same_par [aw=w] if s_child & round == 2018

* Table A2: month of interview
gen month = visit_m
replace month = 13 if missing(visit_m)
label define month 1 "January" 2 "February" 3 "March" 4 "April" 5 "May" 6 "June" 7 "July" ///
    8 "August" 9 "September" 10 "October" 11 "November" 12 "December" 13 "Missing"
label values month month
eststo clear
estpost tabulate month round if s_hh
esttab using "output/table_A2.tex", replace booktabs cells("colpct(fmt(1))") collabels(none) unstack nonumber noobs varlabels(`e(labels)')
gen ramadan = inrange(visit_date, td(16may2018), td(14jun2018)) | inrange(visit_date, td(23mar2023), td(20apr2023))
tab ramadan round if s_hh, col

* Table A3: sample construction
gen step1 = 1
gen step2 = in_age
gen step3 = in_age & has_mh
gen step4 = in_age & has_mh & has_y
gen step5 = elig
gen step6 = s_hh
gen step7 = s_child
label var step1 "Children aged 6--22 living with a parent"
label var step2 "Aged 7--22"
label var step3 "Parental WHO-5 score available"
label var step4 "Years of schooling available"
label var step5 "Household from the 2018 panel"
label var step6 "Household seen in both rounds"
label var step7 "Child seen in both rounds"
tabstat step1-step7, by(round) stat(sum) save
matrix A3 = r(Stat1)', r(Stat2)', r(StatTotal)'
matrix colnames A3 = 2018 2023 Total
esttab matrix(A3, fmt(%9.0fc)) using "output/table_A3.tex", replace booktabs label nomtitles

* Table A4: standardized variables
eststo clear
reghdfe z_spi z_mh age agesq girl if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq if s_hh & girl == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq if s_hh & girl == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq girl if s_hh & rural == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq girl if s_hh & rural == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq girl if s_hh & old == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
reghdfe z_spi z_mh age agesq girl if s_hh & old == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
sum spi [aw=w] if e(sample)
addinfo Yes No No ELMPS
esttab using "output/table_A4.tex", replace booktabs label b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) nonotes nogaps ///
    keep(z_mh) mtitles("Full" "Boys" "Girls" "Rural" "Urban" "7--14" "15--22") ///
    stats(wgt N num_singletons N_full n_child n_hh r2, labels("Weights" "Observations used" "Singletons dropped" ///
    "Observations before dropping" "Children" "Households" "R2") fmt(0 %9.0fc %9.0fc %9.0fc %9.0fc %9.0fc 3))

* Table A5: variation in the parental WHO-5 score, households
preserve
keep if s_hh
collapse (mean) mh_par w, by(hh18 round)
bysort hh18: egen mh_mean = mean(mh_par)
gen mh_within = mh_par - mh_mean
sum mh_par [aw=w]
matrix A = r(sd)
sum mh_mean [aw=w] if round == 2018
matrix A = A \ r(sd)
sum mh_within [aw=w]
matrix A = A \ r(sd)
drop mh_mean mh_within
reshape wide mh_par w, i(hh18) j(round)
gen change     = mh_par2023 - mh_par2018
gen abs_change = abs(change)
gen no_change  = (change == 0)
gen change10   = (abs_change >= 10)
sum change [aw=w2018]
matrix A = A \ r(sd)
sum abs_change [aw=w2018]
matrix A = A \ r(mean)
sum no_change [aw=w2018]
matrix A = A \ r(mean)
sum change10 [aw=w2018]
matrix A = A \ r(mean)
corr mh_par2018 mh_par2023 [aw=w2018]
matrix A = A \ r(rho) \ r(N)
restore

* Table A5: children
preserve
keep if s_child
keep cid round mh_par w
bysort cid: egen mh_mean = mean(mh_par)
gen mh_within = mh_par - mh_mean
sum mh_par [aw=w]
matrix B = r(sd)
sum mh_mean [aw=w] if round == 2018
matrix B = B \ r(sd)
sum mh_within [aw=w]
matrix B = B \ r(sd)
drop mh_mean mh_within
reshape wide mh_par w, i(cid) j(round)
gen change     = mh_par2023 - mh_par2018
gen abs_change = abs(change)
gen no_change  = (change == 0)
gen change10   = (abs_change >= 10)
sum change [aw=w2018]
matrix B = B \ r(sd)
sum abs_change [aw=w2018]
matrix B = B \ r(mean)
sum no_change [aw=w2018]
matrix B = B \ r(mean)
sum change10 [aw=w2018]
matrix B = B \ r(mean)
corr mh_par2018 mh_par2023 [aw=w2018]
matrix B = B \ r(rho) \ r(N)
restore

matrix A5 = A, B
matrix colnames A5 = Households Children
matrix rownames A5 = "SD overall" "SD between" "SD within" "SD of change" "Mean absolute change" ///
    "Share with no change" "Share changing 10+ points" "Correlation 2018-2023" "Units"
esttab matrix(A5, fmt(%9.4g)) using "output/table_A5.tex", replace booktabs nomtitles

* Table A7: other outcomes, child fixed effects
eststo clear
foreach var of varlist spi spi_raw yrschl yrs_z behind {
    reghdfe `var' mh10 age agesq $controls if s_child [pw=w], absorb(childfe round) cluster(hhfe)
    addinfo No Yes Yes ELMPS
}
reghdfe spi mh10 age agesq $controls if s_child & age <= 17 [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes ELMPS
esttab using "output/table_A7.tex", $opts $stats keep(mh10) ///
    mtitles("SPI" "SPI uncapped" "Years" "Years z" "Behind" "SPI, 7--17")

* Tables A8 and A9: all controls, and subgroups
eststo clear
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq $controls if s_child [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes ELMPS
reghdfe spi mh10 age agesq $controls if s_hh & girl == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq $controls if s_hh & girl == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & old == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & old == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & rural == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & rural == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
esttab using "output/table_A8.tex", $opts ///
    keep(mh10 c_wealth c_hhsize c_dep c_paremp fth_absent mth_absent age agesq girl) ///
    order(mh10 c_wealth c_hhsize c_dep c_paremp fth_absent mth_absent age agesq girl) ///
    mtitles("HH FE" "Child FE" "Boys" "Girls" "7--14" "15--22" "Rural" "Urban") ///
    stats(hh child wgt N n_child n_hh r2, labels("Household FE" "Child FE" "Weights" "Observations" "Children" "Households" "R2") ///
    fmt(0 0 0 %9.0fc %9.0fc %9.0fc 3))
esttab est3 est4 est7 est8 est5 est6 using "output/table_A9.tex", $opts $stats keep(mh10) ///
    mtitles("Boys" "Girls" "Rural" "Urban" "7--14" "15--22")

* Table A10: clusters, split-off households and weights
eststo clear
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(psu18)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(childfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & split_hh == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w18], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes "ELMPS 2018"
esttab using "output/table_A10.tex", $opts $stats keep(mh10) ///
    mtitles("Baseline" "PSU cluster" "Child cluster" "No split-offs" "2018 weights")

* Table A12: parents' employment and child work
gen f_emp   = (f_usemp1 == 1)
gen m_emp   = (m_usemp1 == 1)
gen f_emp_m = missing(f_usemp1) & fth_present
gen m_emp_m = missing(m_usemp1) & mth_present
gen work    = (usemp1 == 1)
gen work_m  = missing(usemp1)
label var f_emp    "Father employed"
label var m_emp    "Mother employed"
label var work     "Child works"
global parents f_emp m_emp f_emp_m m_emp_m fth_absent mth_absent
global others  c_wealth c_wealth_m c_hhsize c_hhsize_m c_dep c_dep_m

eststo clear
reghdfe spi mh10 age agesq girl $parents $others if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test f_emp = m_emp
estadd scalar p_equal = r(p)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq $parents $others if s_child [pw=w], absorb(childfe round) cluster(hhfe)
test f_emp = m_emp
estadd scalar p_equal = r(p)
addinfo No Yes Yes ELMPS
reghdfe spi mh10 age agesq girl work work_m $parents $others if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test f_emp = m_emp
estadd scalar p_equal = r(p)
addinfo Yes No Yes ELMPS
reghdfe work mh10 age agesq girl $parents $others if s_hh & work_m == 0 [pw=w], absorb(hhfe round) cluster(hhfe)
test f_emp = m_emp
estadd scalar p_equal = r(p)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $parents $others if s_hh & both_parents == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
test f_emp = m_emp
estadd scalar p_equal = r(p)
addinfo Yes No Yes ELMPS
esttab using "output/table_A12.tex", $opts keep(mh10 m_emp f_emp work) order(mh10 m_emp f_emp work) ///
    mtitles("SPI" "SPI" "SPI" "Child works" "SPI, two parents") ///
    stats(p_equal hh child wgt N n_child n_hh ymean r2, labels("p-value: mother = father" "Household FE" "Child FE" "Weights" ///
    "Observations" "Children" "Households" "Mean of dep. var." "R2") fmt(3 0 0 0 %9.0fc %9.0fc %9.0fc 3 3))

* Table A11: 2018 levels and 2018-2023 changes
keep if s_child
keep cid childfe round hhfe spi mh10 age agesq girl rural w $controls
reshape wide hhfe spi mh10 age agesq girl rural w $controls, i(cid) j(round)
gen d_spi = spi2023 - spi2018
gen d_mh  = mh102023 - mh102018
rename hhfe2018 hhfe
label var mh102018 "Parental WHO-5 score in 2018 (per 10 points)"
label var spi2018  "Schooling progress index in 2018"
global controls2018 age2018 agesq2018 girl2018 rural2018 c_wealth2018 c_hhsize2018 c_dep2018 c_paremp2018 ///
    c_wealth_m2018 c_hhsize_m2018 c_dep_m2018 c_paremp_m2018 fth_absent2018 mth_absent2018

eststo clear
reg d_spi mh102018 $controls2018 [pw=w2018], cluster(hhfe)
addinfo No No Yes ELMPS
reg d_spi mh102018 spi2018 $controls2018 [pw=w2018], cluster(hhfe)
addinfo No No Yes ELMPS
reg d_mh spi2018 $controls2018 [pw=w2018], cluster(hhfe)
addinfo No No Yes ELMPS
reg d_mh spi2018 mh102018 $controls2018 [pw=w2018], cluster(hhfe)
addinfo No No Yes ELMPS
esttab using "output/table_A11.tex", $opts keep(mh102018 spi2018) order(mh102018 spi2018) ///
    mtitles("Change in SPI" "Change in SPI" "Change in WHO-5 score" "Change in WHO-5 score") ///
    stats(ctrl wgt N n_hh r2, labels("2018 controls" "Weights" "Children" "Households" "R2") fmt(0 0 %9.0fc %9.0fc 3))
