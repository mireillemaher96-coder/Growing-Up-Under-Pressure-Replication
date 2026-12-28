* Growing Up Under Pressure: Parental Mental Well-being and
* Children's Schooling Progress in Egypt
* Replication code

* Set the working directory to this folder before running.
* Needs: ssc install reghdfe, ftools, estout

version 19
clear all
set more off
capture mkdir output

global controls c_wealth c_hhsize c_dep c_paremp c_wealth_m c_hhsize_m c_dep_m c_paremp_m fth_absent mth_absent

global opts replace booktabs label b(4) se(4) star(* 0.10 ** 0.05 *** 0.01) nonotes nogaps

global stats `"stats(hh child ctrl wgt N num_singletons n_child n_hh N_clust ymean r2, labels("Household FE" "Child FE" "Time-varying controls" "Weights" "Observations" "Singletons dropped" "Children" "Households" "Clusters" "Mean of dep. var." "R2") fmt(0 0 0 0 %9.0fc %9.0fc %9.0fc %9.0fc %9.0fc 3 3))"'

* Adds the bottom rows of the regression tables and stores the estimates
program addinfo
    args hh child ctrl wgt
    egen tagc = tag(childfe) if e(sample)
    count if tagc == 1
    estadd scalar n_child = r(N)
    egen tagh = tag(hhfe) if e(sample)
    count if tagh == 1
    estadd scalar n_hh = r(N)
    sum `e(depvar)' [aw `e(wexp)'] if e(sample)
    estadd scalar ymean = r(mean)
    estadd local hh "`hh'"
    estadd local child "`child'"
    estadd local ctrl "`ctrl'"
    estadd local wgt "`wgt'"
    drop tagc tagh
    eststo
end

do 01_clean_2018.do
do 02_clean_2023.do
do 03_build_panel.do
do 04_attrition_weights.do
do 05_main_tables.do
do 06_appendix_tables.do
do 07_figures.do
