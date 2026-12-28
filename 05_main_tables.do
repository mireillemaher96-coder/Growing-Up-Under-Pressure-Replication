* Tables 1 to 10

use "output/analysis.dta", clear

* Table 1: descriptive statistics by round
tabstat spi_raw spi yrschl mh_par f_who5 m_who5 age wealth hhsize dep_ratio ///
    spi_gt1 behind girl rural par_emp fth_present mth_present split_hh ///
    if s_hh [aw=w], by(round) stat(mean sd) save
matrix T1 = r(Stat1)', r(Stat2)'
matrix colnames T1 = "Mean 2018" "SD 2018" "Mean 2023" "SD 2023"
esttab matrix(T1, fmt(3)) using "output/table_1.tex", replace booktabs label nomtitles
tab round if s_hh

* Table 2: sample composition
preserve
keep if s_hh
egen tag_hh    = tag(hh18)
egen tag_child = tag(cid)
egen tag_hhc   = tag(hh18) if s_child
bysort cid: gen n_rounds = _N
bysort hh18 round: gen n_kids = _N
bysort hh18: egen max_kids = max(n_kids)
bysort cid (round): gen mh_changed = mh_par[1] != mh_par[_N]

count if tag_hh
matrix T2 = r(N)
count if tag_hh & max_kids >= 2
matrix T2 = T2 \ r(N)
count
matrix T2 = T2 \ r(N)
count if round == 2018
matrix T2 = T2 \ r(N)
count if round == 2023
matrix T2 = T2 \ r(N)
count if split_hh
matrix T2 = T2 \ r(N)
count if tag_child
matrix T2 = T2 \ r(N)
count if tag_child & n_rounds == 2
matrix T2 = T2 \ r(N)
count if n_rounds == 1 & round == 2018
matrix T2 = T2 \ r(N)
count if n_rounds == 1 & round == 2023
matrix T2 = T2 \ r(N)
count if n_rounds == 2
matrix T2 = T2 \ r(N)
count if n_rounds == 1
matrix T2 = T2 \ r(N)
count if tag_hhc == 1
matrix T2 = T2 \ r(N)
count if tag_child & s_child & mh_changed
matrix T2 = T2 \ r(N)
matrix colnames T2 = Count
matrix rownames T2 = "Households" "With 2+ eligible children" "Child-round observations" "In 2018" "In 2023" ///
    "In split-off households" "Distinct children" "Seen in both rounds" "Seen in 2018 only" "Seen in 2023 only" ///
    "Observations, seen twice" "Observations, seen once" "Households in child panel" "Parental score changed"
esttab matrix(T2, fmt(%9.0fc)) using "output/table_2.tex", replace booktabs nomtitles
restore

* Table 3: attrition, household level
preserve
keep if round == 2018 & elig
gen nkids = 1
collapse (mean) mh_par wealth hhsize dep_ratio rural f_yrschl m_yrschl girl age par_emp expan_hh ///
    (max) hhpanel (sum) nkids, by(hh18)
label var mh_par    "Parental WHO-5 score (0--100)"
label var wealth    "Household wealth index"
label var hhsize    "Household size"
label var dep_ratio "Dependency ratio"
label var nkids     "Number of eligible children"
label var rural     "Rural (share)"
label var f_yrschl  "Father's years of schooling"
label var m_yrschl  "Mother's years of schooling"
label var girl      "Share of eligible children who are girls"
label var age       "Mean age of eligible children"
label var par_emp   "Parent employed (share)"
foreach var of varlist mh_par wealth hhsize dep_ratio nkids rural f_yrschl m_yrschl girl age par_emp {
    reg `var' hhpanel [pw=expan_hh], robust
    matrix T3 = nullmat(T3) \ (_b[_cons], _b[_cons] + _b[hhpanel], _b[hhpanel], _se[hhpanel], ///
        2*ttail(e(df_r), abs(_b[hhpanel]/_se[hhpanel])), e(N))
}
matrix colnames T3 = Attrited Retained Difference SE p-value N
matrix rownames T3 = mh_par wealth hhsize dep_ratio nkids rural f_yrschl m_yrschl girl age par_emp
esttab matrix(T3, fmt(3 3 3 3 3 %9.0fc)) using "output/table_3.tex", replace booktabs label nomtitles
tab hhpanel
restore

* Table 4: attrition, child level
preserve
keep if round == 2018 & elig & (age <= 17 | s_child)
foreach var of varlist spi yrschl mh_par f_who5 m_who5 age girl rural wealth hhsize dep_ratio f_yrschl m_yrschl par_emp fth_present mth_present {
    reg `var' s_child [pw=w], cluster(hhfe)
    matrix T4 = nullmat(T4) \ (_b[_cons], _b[_cons] + _b[s_child], _b[s_child], _se[s_child], ///
        2*ttail(e(df_r), abs(_b[s_child]/_se[s_child])), e(N))
}
matrix colnames T4 = Attrited Retained Difference SE p-value N
matrix rownames T4 = spi yrschl mh_par f_who5 m_who5 age girl rural wealth hhsize dep_ratio f_yrschl m_yrschl par_emp fth_present mth_present
esttab matrix(T4, fmt(3 3 3 3 3 %9.0fc)) using "output/table_4.tex", replace booktabs label nomtitles
tab s_child
restore

* Table 5: where the 2018 children are in 2023
preserve
use "output/roster_2023.dta", clear
keep if id18 != ""
keep id18 age hhtype marital
rename (age hhtype marital) (age_23 hhtype_23 marital_23)
duplicates drop id18, force
save "output/found_2023.dta", replace

use "output/roster_2023.dta", clear
keep if hh18 != ""
keep hh18
duplicates drop
save "output/households_2023.dta", replace

use "output/analysis.dta", clear
keep if round == 2018 & elig & (age <= 17 | s_child)
merge 1:1 id18 using "output/found_2023.dta", keep(master match)
gen found = (_merge == 3)
drop _merge
merge m:1 hh18 using "output/households_2023.dta", keep(master match)
gen hh_found = (_merge == 3)
drop _merge

gen status = 6
replace status = 5 if age_23 > 22 & age_23 < .
replace status = 4 if hhtype_23 == 2
replace status = 3 if found == 0
replace status = 2 if hh_found == 0
replace status = 1 if s_child == 1
label define status 1 "Retained in child panel" 2 "Household not re-interviewed" ///
    3 "Household re-interviewed, child not listed" 4 "Child moved to a split-off household" ///
    5 "In origin household, older than 22" 6 "In origin household, not eligible"
label values status status
label define girl 0 "Boys" 1 "Girls"
label values girl girl
decode marital_23, gen(marital_text)
gen ever_married = !strpos(lower(marital_text), "never") if !missing(marital_23)

eststo clear
estpost tabulate status girl
esttab using "output/table_5a.tex", replace booktabs cells("b(fmt(%9.0fc)) colpct(fmt(1))") collabels("N" "\%") unstack nonumber noobs varlabels(`e(labels)')
eststo clear
estpost tabulate status girl if age >= 13 & age <= 17
esttab using "output/table_5b.tex", replace booktabs cells("b(fmt(%9.0fc)) colpct(fmt(1))") collabels("N" "\%") unstack nonumber noobs varlabels(`e(labels)')

* Ever married in 2023, found but not retained
tabstat ever_married if found & status >= 3, by(girl)
tabstat ever_married if found & status >= 3 & age >= 13 & age <= 17, by(girl)
restore

* Table 6: main results
eststo clear
reghdfe spi mh10 age agesq girl if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No No ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
sum age [aw=w] if e(sample)
display "Months of schooling for 10 points: " 12*_b[mh10]*(r(mean) - 6)
reghdfe spi mh10 age agesq girl $controls if s_child [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq $controls if s_child [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes ELMPS
reghdfe spi mh10 age agesq if s_child [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes No ELMPS
esttab using "output/table_6.tex", $opts $stats keep(mh10) ///
    mtitles("Household panel" "Household panel" "Child panel" "Child panel" "Child panel")

* Table 7: inverse probability weights
eststo clear
reghdfe spi mh10 age agesq girl $controls if s_child [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_child [pw=w_ipw_child], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes "ELMPS x IPW"
reghdfe spi mh10 age agesq $controls if s_child [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes ELMPS
reghdfe spi mh10 age agesq $controls if s_child [pw=w_ipw_child], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes "ELMPS x IPW"
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh [pw=w_ipw_hh], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes "ELMPS x IPW"
esttab using "output/table_7.tex", $opts $stats keep(mh10) ///
    mtitles("Child panel" "Child panel" "Child panel" "Child panel" "Household panel" "Household panel")

* Table 8: other outcomes, household fixed effects
eststo clear
foreach var of varlist spi spi_raw yrschl yrs_z behind {
    reghdfe `var' mh10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
    addinfo Yes No Yes ELMPS
}
reghdfe yrschl mh10 age agesq girl $controls if s_hh6 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & age <= 17 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
esttab est1 est2 est3 est6 est4 est5 est7 using "output/table_8.tex", $opts $stats keep(mh10) ///
    mtitles("SPI" "SPI uncapped" "Years" "Years, 6--22" "Years z" "Behind" "SPI, 7--17")

* Table 9: interactions
gen mh10_girl  = mh10*girl
gen mh10_rural = mh10*rural
gen mh10_old   = mh10*old
label var mh10_girl  "Parental WHO-5 score x girl"
label var mh10_rural "Parental WHO-5 score x rural"
label var mh10_old   "Parental WHO-5 score x aged 15--22"

eststo clear
reghdfe spi mh10 mh10_girl age agesq girl rural old $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test mh10_girl
scalar p_girl = r(p)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 mh10_rural age agesq girl rural old $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test mh10_rural
scalar p_rural = r(p)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 mh10_old age agesq girl rural old $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test mh10_old
scalar p_old = r(p)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 mh10_girl mh10_rural mh10_old age agesq girl rural old $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test mh10_girl mh10_rural mh10_old
estadd scalar p_joint = r(p)
addinfo Yes No Yes ELMPS

* Holm adjustment, from the smallest p-value (rural) to the largest (age)
scalar holm_rural = min(1, 3*p_rural)
scalar holm_girl  = min(1, max(holm_rural, 2*p_girl))
scalar holm_old   = min(1, max(holm_girl, p_old))
estadd scalar p_int  = p_girl     : est1
estadd scalar p_holm = holm_girl  : est1
estadd scalar p_int  = p_rural    : est2
estadd scalar p_holm = holm_rural : est2
estadd scalar p_int  = p_old      : est3
estadd scalar p_holm = holm_old   : est3
esttab using "output/table_9.tex", $opts keep(mh10 mh10_girl mh10_rural mh10_old) ///
    order(mh10 mh10_girl mh10_rural mh10_old) nomtitles ///
    stats(ctrl wgt p_int p_holm p_joint N n_child n_hh r2, labels("Time-varying controls" "Weights" ///
    "p-value, interaction" "Holm-adjusted p-value" "p-value, joint test" "Observations" "Children" "Households" "R2") ///
    fmt(0 0 3 3 3 %9.0fc %9.0fc %9.0fc 3))

* Table 10: parental composition
eststo clear
reghdfe spi mh10 age agesq $controls if s_child & same_par == 1 [pw=w], absorb(childfe round) cluster(hhfe)
addinfo No Yes Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_child & same_par == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi f10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi m10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi f10 m10 age agesq girl $controls if s_hh [pw=w], absorb(hhfe round) cluster(hhfe)
test f10 = m10
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & both_who5 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
reghdfe spi mh10 age agesq girl $controls if s_hh & self_par == 1 [pw=w], absorb(hhfe round) cluster(hhfe)
addinfo Yes No Yes ELMPS
esttab using "output/table_10.tex", $opts $stats keep(mh10 f10 m10) order(mh10 f10 m10) ///
    mtitles("Same parents" "Same parents" "Father" "Mother" "Both" "Both, average" "Self-reported")

* Shares quoted in the text
sum spi_gt1 [aw=w] if s_hh
sum self_par if s_hh
