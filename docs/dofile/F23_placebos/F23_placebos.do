* Sesion 23. Inferencia en controles sinteticos: placebos. Mismos datos de la sesion 22 (F22_sinteticos.csv).
* Requiere synth (ssc install synth, replace).
version 18
clear all
set more off
import delimited F22_sinteticos.csv, clear
tsset id anio
local pre
forvalues a = 2008/2018 {
    local pre `pre' ocup(`a')
}
local V 1 1 1 1 1 1 1 1 1 1 1

* Bloque 1. Placebos en el espacio: cada departamento hace de tratado; donantes = los otros 19 sin programa
tempfile brechas
forvalues j = 1/21 {
    if `j' == 1 local don "2/21"
    else {
        local don
        forvalues k = 2/21 {
            if `k' != `j' local don `don' `k'
        }
    }
    quietly synth ocup `pre', trunit(`j') trperiod(2019) counit(`don') customV(`V') keep(tmp`j') replace
    preserve
    use tmp`j', clear
    keep _time _Y_treated _Y_synthetic
    drop if missing(_time)
    gen id = `j'
    gen brecha = _Y_treated - _Y_synthetic
    capture append using `brechas'
    save `brechas', replace
    restore
    erase tmp`j'.dta
}
use `brechas', clear
rename _time anio
gen pre = anio <= 2018
gen b2 = brecha^2
collapse (mean) b2 (mean) brecha, by(id pre)
gen rmspe = sqrt(b2)
reshape wide rmspe b2 brecha, i(id) j(pre)
rename (rmspe1 rmspe0 brecha0) (rmspe_pre rmspe_post brecha_post)
gen razon = rmspe_post / rmspe_pre
gsort -razon
gen puesto = _n
format rmspe_pre rmspe_post brecha_post razon %6.2f
list id rmspe_pre rmspe_post brecha_post razon puesto, noobs sep(0)
quietly sum puesto if id == 1
display "Montana queda en el puesto " r(mean) " de 21: valor p = " %5.3f r(mean)/21
quietly sum rmspe_pre if id == 1
quietly count if rmspe_pre > 2*r(mean)
display "placebos con RMSPE previo mayor que el doble del de Montana: " r(N)
export delimited id rmspe_pre rmspe_post brecha_post razon puesto using F23_razones.csv, replace

* Bloque 2. Grafico de brechas: Montana frente a los placebos
use `brechas', clear
rename _time anio
twoway (line brecha anio if id != 1, connect(L) lcolor(gs12) lwidth(thin)) ///
       (line brecha anio if id == 1, lcolor(navy) lwidth(thick)), ///
    xline(2018.5) yline(0) xlabel(2008(2)2024) ytitle("Brecha: real menos sintética (puntos)") xtitle("") ///
    legend(order(2 "Montaña" 1 "Placebos (20 departamentos)") position(6) rows(1))
graph export F23_placebos.png, replace width(1400)

* Bloque 3. Placebo en el tiempo: fingir que el programa empezo en 2014 (solo datos hasta 2018)
import delimited F22_sinteticos.csv, clear
keep if anio <= 2018
tsset id anio
synth ocup ocup(2008) ocup(2009) ocup(2010) ocup(2011) ocup(2012) ocup(2013), trunit(1) trperiod(2014) ///
    customV(1 1 1 1 1 1) keep(tmp_t) replace
matrix list e(W_weights)
use tmp_t, clear
gen brecha = _Y_treated - _Y_synthetic
list _time brecha if !missing(_time), noobs sep(0)
quietly sum brecha if _time >= 2014 & !missing(_time)
display "brecha promedio 2014-2018 con fecha falsa = " %5.2f r(mean)
erase tmp_t.dta

* Bloque 4. Dejar uno fuera: sin el departamento 15 (el de mayor peso)
import delimited F22_sinteticos.csv, clear
tsset id anio
local don
forvalues k = 2/21 {
    if `k' != 15 local don `don' `k'
}
synth ocup `pre', trunit(1) trperiod(2019) counit(`don') customV(`V') keep(tmp_l) replace
matrix list e(W_weights)
use tmp_l, clear
gen brecha = _Y_treated - _Y_synthetic
gen b2 = brecha^2
quietly sum b2 if _time <= 2018
display "sin el 15: RMSPE previo = " %5.3f sqrt(r(mean))
quietly sum brecha if _time >= 2019 & !missing(_time)
display "sin el 15: brecha promedio 2019-2024 = " %5.2f r(mean)
erase tmp_l.dta
