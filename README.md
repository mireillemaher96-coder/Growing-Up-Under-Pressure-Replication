# Replication code

Code for "Growing Up Under Pressure: Parental Mental Well-being and Children's Schooling Progress in Egypt".

## Data

The paper uses the Egypt Labor Market Panel Survey (ELMPS), rounds 2018 and 2023. The data are not included here. They are available from the Economic Research Forum after registration: https://www.erfdataportal.com

Create a folder called `data` here and put these two files in it:

- `elmps 2018 xs v2.0 all.dta`
- `elmps 2023 xs v2.0 all.dta`

## How to run

1. Use Stata 19 and install the packages: `ssc install reghdfe`, `ssc install ftools`, `ssc install estout`
2. Set the working directory to this folder
3. Run `00_master.do` (about one minute)

Tables and figures are saved in a new folder, `output`.

## Files

| File | What it does |
|---|---|
| `01_clean_2018.do` | cleans the 2018 round |
| `02_clean_2023.do` | cleans the 2023 round |
| `03_build_panel.do` | appends the rounds and creates the variables |
| `04_attrition_weights.do` | retention models and weights, Table A6 |
| `05_main_tables.do` | Tables 1 to 10 |
| `06_appendix_tables.do` | Tables A1 to A5 and A7 to A12 |
| `07_figures.do` | Figures 1 and 2 |

Tables are numbered as in the paper. Table 5 is saved in two files, one for each panel. A few numbers are shown in the Stata results window instead of the table files: the share ever married (Table 5), the test of equal coefficients (Table 10), the share with the same parents (Table A1), interviews during Ramadan (Table A2) and the mean of the index (Table A4).
