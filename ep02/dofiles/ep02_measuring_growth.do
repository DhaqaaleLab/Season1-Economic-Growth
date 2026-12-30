*==============================================================================
* Episode 2: Measuring growth - the power of compounding
* Data: Penn World Table 11.0 (Feenstra, Inklaar & Timmer 2015)
*       World Bank WDI (saved in Episode 1 as wdi_somalia_neighbours.dta)
*==============================================================================

* Run the whole file top to bottom. It prints the key numbers and saves
* 6 figures to the figures folder.

version 14
clear all
set more off
set scheme s1color

* Set this to your own folder (it must contain data\pwt110.dta)
cd "C:\Users\YourName\Documents\Season1-Economic-Growth\ep02"   // <- change to your ep02 folder
capture mkdir figures

*--- 1. Figure 1: the power of compounding (simulation) ----------------------
* Everyone starts with 1,000 dollars per person; only the growth rate differs.
* Expect: after 100 years, 2% gives 7,245 and 5% gives 131,501.
clear
set obs 101
gen t = _n - 1
foreach g in 0 1 2 3 5 {
    gen y`g' = 1000 * (1 + `g'/100)^t
}
list t y1 y2 y3 y5 if inlist(t, 10, 35, 70, 100), noobs
twoway (line y0 t) (line y1 t) (line y2 t) (line y3 t) (line y5 t, lwidth(thick)), ///
       legend(order(1 "0%" 2 "1%" 3 "2%" 4 "3%" 5 "5%") rows(1) ///
              title("Growth per year", size(small))) ///
       ytitle("Income per person (dollars)") xtitle("Years") ///
       ylabel(, angle(horizontal) format(%9.0fc)) ///
       title("Same start, different growth rates") ///
       note("Start: 1,000 dollars. After 100 years: 2% gives 7,245; 5% gives 131,501.")
graph export "figures\fig1_compounding.png", replace width(1800)

* Figure 1b: the same paths on a log scale.
* On a log scale, constant growth is a straight line: a steeper line = faster growth.
twoway (line y0 t) (line y1 t) (line y2 t) (line y3 t) (line y5 t, lwidth(thick)), ///
       yscale(log) ylabel(1000 2000 5000 10000 20000 50000 100000, ///
              angle(horizontal) format(%9.0fc)) ///
       legend(order(1 "0%" 2 "1%" 3 "2%" 4 "3%" 5 "5%") rows(1) ///
              title("Growth per year", size(small))) ///
       ytitle("Income per person (dollars, log scale)") xtitle("Years") ///
       title("The same paths on a log scale") ///
       note("On a log scale, constant growth gives a straight line.")
graph export "figures\fig1b_compounding_log.png", replace width(1800)

*--- 2. Data: real GDP per person over time ---------------------------------
use "data\pwt110.dta", clear
keep countrycode country year rgdpna rgdpe pop
gen y   = rgdpna/pop          // real GDP per person (national accounts, for growth)
gen lny = ln(y)
* Levels across countries use rgdpe; growth over time uses rgdpna (see section 3b).
encode countrycode, gen(cid)
xtset cid year

* Sub-Saharan Africa
gen ssa = 0
foreach c in AGO BEN BWA BFA BDI CPV CMR CAF TCD COM COG COD CIV DJI GNQ ///
             SWZ ETH GAB GMB GHA GIN GNB KEN LSO LBR MDG MWI MLI MRT MUS ///
             MOZ NAM NER NGA RWA STP SEN SYC SLE ZAF SDN TZA TGO UGA ZMB ZWE {
    replace ssa = 1 if countrycode == "`c'"
}

*--- 3. Two ways to measure annual growth ------------------------------------
gen g_exact = 100 * (y - L.y) / L.y      // percentage change
gen g_log   = 100 * (lny - L.lny)        // log difference
* Small rates: almost the same. Large rates: they differ.
* Expect: US 2021 5.83% vs 5.67%; Rwanda 1995 59.8% vs 46.9%.
list country year g_exact g_log ///
    if (countrycode == "USA" & year == 2021) | (countrycode == "RWA" & year == 1995), noobs

*--- 3b. Which PWT variable for growth? rgdpna versus rgdpe ----------------
* rgdpe is built to compare levels across countries; rgdpna is built to
* measure growth over time. For Somalia they give different growth rates.
* Expect: about 1.1% a year with rgdpna and 1.4% with rgdpe (1970-2023).
gen lny_e = ln(rgdpe/pop)
preserve
    keep if countrycode == "SOM" & inlist(year, 1970, 2023)
    keep year lny lny_e
    gen k = 1
    reshape wide lny lny_e, i(k) j(year)
    display "Somalia 1970-2023, growth with rgdpna: " %4.2f 100*(lny2023 - lny1970)/53 "% a year"
    display "Somalia 1970-2023, growth with rgdpe:  " %4.2f 100*(lny_e2023 - lny_e1970)/53 "% a year"
restore

*--- 4. Average growth 1960-2023 and doubling time ---------------------------
* Expect: average 1.9% a year across 111 countries; 6 countries are poorer
* than in 1960. Rule of 70: years to double = 70 / growth rate.
preserve
    keep if inlist(year, 1960, 2023)
    keep countrycode country ssa year lny
    reshape wide lny, i(countrycode country ssa) j(year)
    gen g = 100 * (lny2023 - lny1960) / 63     // average annual growth (%)
    drop if missing(g)
    gen double_years = 70 / g if g > 0         // rule of 70
    format g %5.2f
    format double_years %5.0f

    summarize g, detail
    count if g < 0                              // countries poorer than in 1960
    gsort -g
    list country g double_years in 1/5, noobs   // fastest
    gsort g
    list country g double_years in 1/5, noobs   // slowest
    list country g double_years ///
        if inlist(countrycode, "KOR", "BWA", "USA", "ETH", "KEN", "NGA", "GHA"), noobs

    * Figure 2: distribution of average growth rates
    summarize g, meanonly
    local m = r(mean)
    twoway (histogram g, width(0.5) start(-2) frequency fcolor(eltblue) lcolor(white)) ///
           (histogram g if ssa == 1, width(0.5) start(-2) frequency ///
                fcolor(none) lcolor(orange) lwidth(medthick)) ///
           (scatteri 0 `m' 21 `m', recast(line) lpattern(dash) lcolor(black)), ///
           xlabel(-2(1)7, format(%3.0f)) ///
           legend(order(1 "All countries" 2 "Sub-Saharan Africa" 3 "Average") rows(1)) ///
           xtitle("Average growth of GDP per person, 1960-2023 (% a year)") ///
           ytitle("Number of countries") ylabel(, angle(horizontal)) ///
           title("Growth rates differ widely across countries") ///
           note("Source: Penn World Table 11.0. 111 countries with data since 1960. Dashed line: average (1.9%).")
    graph export "figures\fig2_growth_distribution.png", replace width(1800)
restore

*--- 5. Figure 3: is fast growth persistent? ---------------------------------
* Each dot is a country. If fast growth lasted, the dots would rise to the right.
* Expect: correlation close to zero (about -0.06).
preserve
    keep if inlist(year, 1960, 1980, 2000, 2023)
    keep countrycode year lny ssa
    reshape wide lny, i(countrycode ssa) j(year)
    gen g6080 = 100 * (lny1980 - lny1960) / 20
    gen g0023 = 100 * (lny2023 - lny2000) / 23
    correlate g6080 g0023
    local r = string(r(rho), "%4.2f")
    gen lab = countrycode if inlist(countrycode, "KOR", "BWA", "CHN", "ETH", "GHA", "NGA", "RWA", "COD", "SGP")
    twoway (scatter g0023 g6080 if ssa == 0, msize(small) mlabel(lab) mlabsize(vsmall)) ///
           (scatter g0023 g6080 if ssa == 1, msize(small) mlabel(lab) mlabsize(vsmall)) ///
           (lfit g0023 g6080, lpattern(dash)), ///
           legend(order(1 "Rest of world" 2 "Sub-Saharan Africa" 3 "Fitted line") rows(1)) ///
           xtitle("Growth of GDP per person, 1960-1980 (% a year)") ///
           ytitle("Growth, 2000-2023 (% a year)") ylabel(, angle(horizontal)) ///
           title("Past growth says little about future growth") ///
           note("Correlation = `r'. Source: Penn World Table 11.0.")
    graph export "figures\fig3_growth_persistence.png", replace width(1800)
restore

*--- 6. Somalia: GDP growth versus population growth (World Bank WDI) --------
* GDP per person growth is roughly GDP growth minus population growth.
* Expect (2014-2025): GDP 5.1%, population 3.5%, GDP per person about 1.5%.
* Note: Somalia's WDI numbers are estimates and have been revised over time.
use "data\wdi_somalia_neighbours.dta", clear
encode countrycode, gen(cid)
xtset cid year
gen pop_growth   = 100 * (ln(pop) - ln(L.pop))
gen gdppc_growth = gdp_growth - pop_growth     // growth of GDP per person (approx.)
format pop_growth gdppc_growth %5.1f

list year gdp_growth pop_growth gdppc_growth if countrycode == "SOM" & year >= 2014, noobs sep(0)
tabstat gdp_growth pop_growth gdppc_growth if year >= 2014, ///
    by(countrycode) stat(mean) nototal format(%5.1f)

* Figure 4: Somalia growth decomposition
gen yr_a = year - 0.2
gen yr_b = year + 0.2
twoway (bar gdp_growth yr_a if countrycode == "SOM" & year >= 2014, barwidth(0.4) color(navy)) ///
       (bar pop_growth yr_b if countrycode == "SOM" & year >= 2014, barwidth(0.4) color(orange)) ///
       (connected gdppc_growth year if countrycode == "SOM" & year >= 2014, ///
            lcolor(black) mcolor(black) lwidth(medthick)), ///
       yline(0, lcolor(gs8)) xlabel(2014(1)2025, labsize(small)) ylabel(, angle(horizontal)) ///
       legend(order(1 "Real GDP growth" 2 "Population growth" 3 "GDP per person growth") ///
              cols(3) size(vsmall) region(lstyle(none))) ///
       ytitle("Percent") xtitle("") ///
       title("Somalia: the economy grows, but so does the population") ///
       note("Source: World Bank WDI. GDP per person growth = GDP growth minus population growth.")
graph export "figures\fig4_somalia_growth.png", replace width(1800)

*--- 7. Figure 5: how long would Somalia take to catch up? -------------------
* Expect: 63 years at 2% a year, 32 years at 4%, 21 years at 6%.
summarize gdppc_ppp if countrycode == "SOM" & year == 2025, meanonly
local y0 = r(mean)
summarize gdppc_ppp if countrycode == "SSF" & year == 2025, meanonly
local yssa = r(mean)
foreach g in 2 4 6 {
    display "At `g'% a year, years to reach today's SSA average: " %3.0f ln(`yssa'/`y0') / (`g'/100)
}

clear
set obs 46
gen t = 2024 + _n
foreach g in 2 4 6 {
    gen p`g' = `y0' * exp(`g'/100 * (t - 2025))
}
twoway (line p2 t) (line p4 t) (line p6 t, lwidth(thick)), ///
       yline(`yssa', lpattern(dash) lcolor(gs6)) ///
       text(`yssa' 2030 "SSA average today", placement(n) size(small)) ///
       legend(order(1 "2% a year" 2 "4% a year" 3 "6% a year") rows(1)) ///
       ytitle("GDP per person, PPP (constant intl $)") xtitle("") ///
       ylabel(, angle(horizontal) format(%9.0fc)) ///
       title("How long would Somalia take to catch up?") ///
       note("Start: Somalia in 2025 (World Bank WDI). Dashed line: Sub-Saharan Africa average in 2025." ///
            "Years to reach it: 21 at 6%, 32 at 4%, 63 at 2% (beyond this chart).")
graph export "figures\fig5_somalia_catchup.png", replace width(1800)
