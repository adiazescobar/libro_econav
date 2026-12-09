* Sesion 22. Controles sinteticos. Caso ficticio: en 2019 el departamento Montana lanza un subsidio al primer empleo juvenil.
* Simula los datos, corre los bloques 1-5 y exporta F22_sinteticos.csv para R y Python.
* Requiere synth (ssc install synth, replace).
version 18
clear all
set seed 20270418
* 20 departamentos donantes
set obs 20
gen id = _n + 1
gen alfa = 30 + 20*runiform()
gen mu = -1 + 2*runiform()
gen kappa = runiform()
* Montana (id 1) es una mezcla de los tres donantes con mayor mu: 0,5, 0,3 y 0,2
gsort -mu
gen wv = cond(_n==1, .5, cond(_n==2, .3, cond(_n==3, .2, 0)))
gen wverdadero = wv
foreach v in alfa mu kappa {
    quietly sum `v' [aw=wv]
    local t_`v' = r(mean)
}
set obs 21
replace id = 1 in 21
replace alfa = `t_alfa' in 21
replace mu = `t_mu' in 21
replace kappa = `t_kappa' in 21
drop wv
replace wverdadero = . in 21
* Anios 2008-2024
expand 17
bysort id: gen anio = 2007 + _n
gen t = anio - 2008
gen choque = -6*kappa*(anio==2020) - 3*kappa*(anio==2021)
gen y0 = alfa + .3*t + .6*mu*t + choque + rnormal(0, .5)
gen efecto = (id==1)*(anio>=2019)*min(anio-2018, 4)
gen ocup = y0 + efecto
gen montana = id==1
gen post = anio>=2019
label var ocup "Tasa de ocupacion juvenil (%)"
sort id anio
tsset id anio

* Bloque 1. Antes y despues en Montana
quietly sum ocup if montana & !post
scalar antes = r(mean)
quietly sum ocup if montana & post
display "Montana: antes " %5.2f antes "  despues " %5.2f r(mean) "  diferencia " %5.2f r(mean)-antes
display "efecto verdadero promedio 2019-2024 = " %5.2f (1+2+3+4+4+4)/6

* Bloque 2. Diferencias en diferencias contra el promedio de los 20
reg ocup i.montana##i.post, vce(cluster id)
preserve
collapse (mean) ocup, by(montana anio)
reshape wide ocup, i(anio) j(montana)
gen brecha = ocup1 - ocup0
list anio ocup1 ocup0 brecha, noobs sep(0)
twoway (line ocup1 anio, lwidth(thick)) (line ocup0 anio, lpattern(dash) lwidth(medthick)), ///
    xline(2018.5) xlabel(2008(2)2024) legend(order(1 "Montaña" 2 "Promedio de los 20 departamentos") position(6) rows(1)) ///
    ytitle("Ocupación juvenil (%)") xtitle("")
graph export F22_promedio.png, replace width(1400)
restore

* Bloque 3. Control sintetico: pesos no negativos que suman 1 y reproducen 2008-2018
local pre
forvalues a = 2008/2018 {
    local pre `pre' ocup(`a')
}
synth ocup `pre', trunit(1) trperiod(2019) customV(1 1 1 1 1 1 1 1 1 1 1) keep(F22_synth) replace
matrix W = e(W_weights)
matrix list W

* Bloque 4. Brecha antes y despues
preserve
use F22_synth, clear
rename _time anio
gen brecha = _Y_treated - _Y_synthetic
list anio _Y_treated _Y_synthetic brecha if !missing(anio), noobs sep(0)
gen pre = anio <= 2018
quietly sum brecha if pre
display "RMSPE antes = " %5.3f sqrt(r(mean)^2 + r(Var)*(r(N)-1)/r(N))
quietly sum brecha if !pre
display "brecha promedio 2019-2024 = " %5.2f r(mean)
twoway (line _Y_treated anio, lwidth(thick)) (line _Y_synthetic anio, lpattern(dash) lwidth(medthick)), ///
    xline(2018.5) xlabel(2008(2)2024) legend(order(1 "Montaña" 2 "Montaña sintética") position(6) rows(1)) ///
    ytitle("Ocupación juvenil (%)") xtitle("")
graph export F22_sintetico.png, replace width(1400)
restore

* Bloque 5. Pesos con que se construyo Montana (solo se conocen porque simulamos)
preserve
bysort id: keep if _n == 1
list id wverdadero alfa mu kappa if wverdadero > 0 | id == 1, noobs
restore
keep id anio ocup montana post efecto
export delimited F22_sinteticos.csv, replace
