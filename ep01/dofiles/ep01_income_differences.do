*==============================================================================
* Episode 1: Why are some countries rich and others poor?
* Data: Penn World Table 11.0 (Feenstra, Inklaar & Timmer 2015)
*       https://www.rug.nl/ggdc/productivity/pwt/
*==============================================================================

* Run the whole file top to bottom. It prints key facts and saves 5 figures
* to the figures folder.

version 14
clear all
set more off
set scheme s1color

* Set this to your own folder (it must contain data\pwt110.dta)
cd "C:\Users\YourName\Documents\Season1-Economic-Growth\ep01"   // <- change to your ep01 folder
capture mkdir figures

use "data\pwt110.dta", clear

*--- 1. Variables -------------------------------------------------------------
* Build income per person and per worker. Logs compare countries in
* percentage terms, so rich countries do not dominate the picture.
keep countrycode country year rgdpe pop emp
gen y    = rgdpe/pop        // GDP per capita (PPP)
gen yw   = rgdpe/emp        // GDP per worker (PPP)
gen lny  = ln(y)
gen lnyw = ln(yw)

* Venezuela's 2023 value in PWT 11.0 is implausible (about 89 dollars per person)
* Hyperinflation breaks the price data; keeping it would distort the 2023 figures.
drop if countrycode == "VEN" & year == 2023

* Sub-Saharan Africa
* Creates a 0/1 marker (1 = SSA country), used to highlight Africa in Figure 5.
* It does not compute an average. Somalia is plotted separately in Figure 4.
gen ssa = 0
foreach c in AGO BEN BWA BFA BDI CPV CMR CAF TCD COM COG COD CIV DJI GNQ ///
             SWZ ETH GAB GMB GHA GIN GNB KEN LSO LBR MDG MWI MLI MRT MUS ///
             MOZ NAM NER NGA RWA STP SEN SYC SLE ZAF SDN TZA TGO UGA ZMB ZWE {
    replace ssa = 1 if countrycode == "`c'"
}

*--- 2. Key facts, 2023 ------------------------------------------------------
* Expect: the richest country earns many times the poorest. The 90/10 ratio
* summarises the gap without being driven by one extreme country.
summarize y if year == 2023, detail
display "Ratio of 90th to 10th percentile: " %4.1f r(p90)/r(p10)

* Lists the 5 richest and 5 poorest countries (numbers for the hook slide).
preserve
    keep if year == 2023 & !missing(y) & countrycode != "VEN"   // VEN 2023 value is implausible
    gsort -y
    list country y in 1/5, noobs      // richest
    gsort y
    list country y in 1/5, noobs      // poorest
restore

* Median income in Africa (ssa = 1) vs the rest of the world (ssa = 0).
tabstat y if year == 2023, by(ssa) stat(median n)   // Africa vs rest of world

* Spread of log income for the same countries in 1960 and 2023
* Spread = standard deviation of logs, for countries with data in both years.
* Expect: per person 0.94 -> 1.25 (110 countries); per worker 0.96 -> 1.07 (90).
preserve
    keep if inlist(year, 1960, 2023)
    foreach v in lny lnyw {
        bysort countrycode: egen n_`v' = count(`v')
        display _n "`v': standard deviation, same countries in 1960 and 2023"
        tabstat `v' if n_`v' == 2, by(year) stat(sd n) nototal
    }
restore
* Somalia's GDP per person in 2023 (expect about $1,356).
list country y if countrycode == "SOM" & year == 2023, noobs   // Somalia

*--- 3. Figure 1: GDP per capita across countries ----------------------------
* How many countries sit at each income level, in dollars, for three years.
* Expect: the curve stretches to the right, so the dollar gap widens.
twoway (kdensity y if year == 1960) (kdensity y if year == 1990) ///
       (kdensity y if year == 2023), ///
       legend(order(1 "1960" 2 "1990" 3 "2023") rows(1)) ///
       xtitle("GDP per capita (PPP)") ytitle("Density of countries") ///
       xlabel(0(25000)125000, format(%9.0fc)) ylabel(, angle(horizontal)) ///
       title("Income per capita across countries") ///
       note("Source: Penn World Table 11.0. Each year includes all countries with data.")
graph export "figures\fig1_density_levels.png", replace width(1800)

*--- 4. Figure 2: log GDP per capita -----------------------------------------
* Same chart in logs, which shows percentage gaps.
* Expect: the gap still widens, but less than in dollars.
twoway (kdensity lny if year == 1960) (kdensity lny if year == 1990) ///
       (kdensity lny if year == 2023), ///
       legend(order(1 "1960" 2 "1990" 3 "2023") rows(1)) ///
       xtitle("log GDP per capita (PPP)") ytitle("Density of countries") ///
       ylabel(, angle(horizontal)) ///
       title("Log income per capita across countries") ///
       note("Source: Penn World Table 11.0. Each year includes all countries with data.")
graph export "figures\fig2_density_logs.png", replace width(1800)

*--- 5. Figure 3: log GDP per worker -----------------------------------------
* Output per worker is closer to productivity, which growth theory explains.
* Expect: the same pattern as Figure 2, but weaker.
twoway (kdensity lnyw if year == 1960) (kdensity lnyw if year == 1990) ///
       (kdensity lnyw if year == 2023), ///
       legend(order(1 "1960" 2 "1990" 3 "2023") rows(1)) ///
       xtitle("log GDP per worker (PPP)") ytitle("Density of countries") ///
       ylabel(, angle(horizontal)) ///
       title("Log output per worker across countries") ///
       note("Source: Penn World Table 11.0. Each year includes all countries with data.")
graph export "figures\fig3_density_perworker.png", replace width(1800)

*--- 6. Figure 4: growth paths -----------------------------------------------
* One line per country. In logs, a steeper line means faster growth.
* Expect: Korea and Botswana rise steeply; Somalia (thick black) stays low.
preserve
    keep if inlist(countrycode, "USA", "KOR", "BWA", "NGA", "ETH", "KEN", "RWA", "GHA", "SOM")
    keep if year >= 1960
    encode country, gen(cid)          // xtline needs a numeric country id
    xtset cid year
    xtline lny, overlay ///
        plot8opts(lwidth(thick) lcolor(black)) ///   // Somalia
        ytitle("log GDP per capita (PPP)") xtitle("") ///
        ylabel(, angle(horizontal)) ///
        title("Different growth paths, 1960-2023") ///
        note("Source: Penn World Table 11.0")
    graph export "figures\fig4_growth_paths.png", replace width(1800)
restore

*--- 7. Figure 5: persistence of prosperity ----------------------------------
* Each country's 2023 position vs 1960, both measured relative to the US.
* Above the dashed line = gained on the US; below = fell behind.
preserve
    keep if inlist(year, 1960, 2023)
    keep countrycode year lnyw ssa
    reshape wide lnyw, i(countrycode ssa) j(year)   // one row per country
    * Distance from the US in logs (0 = US level; -2 = about 1/7 of the US).
    foreach t in 1960 2023 {
        summarize lnyw`t' if countrycode == "USA", meanonly
        gen rel`t' = lnyw`t' - r(mean)
    }
    * Label Africa and a few well-known cases only
    gen lab = countrycode if ssa == 1 | ///
        inlist(countrycode, "CHN", "KOR", "SGP", "IRL", "IND", "USA", "BRA")
    * Expect: points near the line (persistence); CHN, KOR, SGP, BWA above;
    * most African countries below.
    twoway (scatter rel2023 rel1960 if ssa == 0 & rel2023 > -5, ///
                msize(small) mlabel(lab) mlabsize(vsmall)) ///
           (scatter rel2023 rel1960 if ssa == 1 & rel2023 > -5, ///
                msize(small) mlabel(lab) mlabsize(vsmall)) ///
           (function y = x, range(-4 0.5) lpattern(dash)), ///
           legend(order(1 "Rest of world" 2 "Sub-Saharan Africa" 3 "45-degree line") rows(1)) ///
           xtitle("log GDP per worker relative to US, 1960") ///
           ytitle("log GDP per worker relative to US, 2023") ///
           ylabel(, angle(horizontal)) ///
           title("Persistence of prosperity") ///
           note("Source: Penn World Table 11.0. Points above the line gained on the US.")
    graph export "figures\fig5_persistence.png", replace width(1800)
restore
