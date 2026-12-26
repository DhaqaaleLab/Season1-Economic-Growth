*==============================================================================
* Episode 1 (extra): Somalia in the World Bank data
* PWT 11.0 has Somalia's GDP and population only; the WDI adds more
* indicators and data up to 2025.
* Countries: Somalia, Kenya, Ethiopia, Djibouti, Uganda, Tanzania + SSA average
* Needs an internet connection
*==============================================================================

* Run the whole file top to bottom. It saves the merged data and Figure 6.

version 14
clear all
set more off
set scheme s1color

* Set this to your own folder
cd "C:\Users\YourName\Documents\Season1-Economic-Growth\ep01"   // <- change to your ep01 folder
capture mkdir data
capture mkdir figures

* Installs the World Bank download command the first time only.
capture which wbopendata
if _rc ssc install wbopendata

*--- 1. Download four indicators and merge ------------------------------------
* Downloads one indicator at a time and merges them into one file.
* SSF = the World Bank's Sub-Saharan Africa aggregate.
tempfile wdi
local first = 1
foreach ind in NY.GDP.PCAP.PP.KD NY.GDP.PCAP.KD NY.GDP.MKTP.KD.ZG SP.POP.TOTL {
    wbopendata, country(SOM;KEN;ETH;DJI;UGA;TZA;SSF) indicator(`ind') clear long
    local v = lower(subinstr("`ind'", ".", "_", .))
    keep countrycode countryname year `v'
    if !`first' merge 1:1 countrycode year using `wdi', nogenerate
    save `wdi', replace
    local first = 0
}
use `wdi', clear

* Give the variables short, readable names and tidy number formats.
rename ny_gdp_pcap_pp_kd  gdppc_ppp    // GDP per capita, PPP (constant intl $)
rename ny_gdp_pcap_kd     gdppc_usd    // GDP per capita (constant US$)
rename ny_gdp_mktp_kd_zg  gdp_growth   // real GDP growth (%)
rename sp_pop_totl        pop          // population
format gdppc_ppp gdppc_usd %9.0fc
format gdp_growth %5.1f
format pop %14.0fc
sort countrycode year
* Saved so you can reuse the data without downloading again.
save "data\wdi_somalia_neighbours.dta", replace

*--- 2. Data coverage: first year, last year, number of years -----------------
* Shows which years each country has data for. Always check this first.
foreach v in gdppc_ppp gdppc_usd gdp_growth pop {
    display _n "Coverage: `v'"
    tabstat year if !missing(`v'), by(countrycode) stat(min max n) nototal
}

*--- 3. Somalia since 2010 -----------------------------------------------------
* Somalia's numbers year by year. Expect GDP per person of about $1,400 (PPP).
list year gdppc_ppp gdppc_usd gdp_growth pop ///
    if countrycode == "SOM" & year >= 2010, noobs sep(0) abbreviate(12)

*--- 4. Latest year: Somalia vs neighbours -------------------------------------
* Finds Somalia's latest year, then ranks all countries in that year.
quietly summarize year if countrycode == "SOM" & !missing(gdppc_ppp)
local ly = r(max)
display _n "GDP per capita in `ly'"
gsort -gdppc_ppp
list countryname gdppc_ppp gdppc_usd if year == `ly', noobs abbreviate(12)
sort countrycode year

*--- 5. Somalia as % of the Sub-Saharan Africa average -------------------------
* Copies the SSA value to every row of the same year, then divides.
egen ssa_ref = max(cond(countrycode == "SSF", gdppc_ppp, .)), by(year)
gen rel_ssa = 100 * gdppc_ppp / ssa_ref
format rel_ssa %5.1f
list year rel_ssa if countrycode == "SOM" & !missing(rel_ssa), noobs sep(0)

*--- 6. Real GDP growth since 2014 ---------------------------------------------
* Average, lowest and highest growth rate per country since 2014.

tabstat gdp_growth if year >= 2014, by(countrycode) stat(mean min max n) nototal

*--- 7. Figure: Somalia vs neighbours ------------------------------------------
* Income per person over time; Somalia in a thick line, SSA average dashed.

twoway (line gdppc_ppp year if countrycode == "SOM" & year >= 1990, lwidth(thick)) ///
       (line gdppc_ppp year if countrycode == "KEN" & year >= 1990) ///
       (line gdppc_ppp year if countrycode == "ETH" & year >= 1990) ///
       (line gdppc_ppp year if countrycode == "DJI" & year >= 1990) ///
       (line gdppc_ppp year if countrycode == "SSF" & year >= 1990, lpattern(dash)), ///
       ytitle("GDP per capita, PPP (constant intl $)", size(small) margin(r=2)) ///
       ylabel(0(2000)8000, angle(horizontal) format(%9.0fc) labsize(small)) ///
       xtitle("") xlabel(1990(5)2025, labsize(small)) xscale(range(1990 2025)) ///
       legend(order(1 "Somalia" 2 "Kenya" 3 "Ethiopia" 4 "Djibouti" 5 "SSA average") ///
              cols(3) size(small) region(lstyle(none))) ///
       title("Somalia and its neighbours", size(medium)) ///
       note("Source: World Bank WDI. Djibouti's PPP series starts in 2013.", size(vsmall)) ///
       graphregion(color(white)) plotregion(color(white))
graph export "figures\fig6_somalia_wdi.png", replace width(1800)
