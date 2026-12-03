* Sesion 7. Que hace la asignacion aleatoria.
* Las mismas 1.000 personas en dos escenarios: (a) cada una elige su material; (b) la app lo asigna aleatoriamente.
* vocab: vocabulario previo (cuantas palabras tecnicas ya conocia), indice con media 0 y desviacion 1. Nadie lo mide.
* y0, y1: aciertos (0 a 6) sin y con la lista. En una simulacion se ven los dos; en la realidad, solo uno.
* Correr desde esta carpeta: exporta F7_azar.csv y tres graficos png.
version 19
clear all
set seed 20270113
set obs 1000
gen id = _n
gen vocab = rnormal()
* Resultados potenciales: el vocabulario previo sube los aciertos con o sin lista
gen p0 = invlogit(-.4 + 1.1*vocab)
gen p1 = invlogit(-.4 + 1.1*vocab + 1.3)
gen y0 = rbinomial(6, p0)
gen y1 = rbinomial(6, p1)
* (a) Autoseleccion: quienes ya conocen mas palabras tienden a escoger la lista
gen d_elige = (vocab + rnormal(0, .7) > 0)
* (b) Asignacion aleatoria Bernoulli(1/2)
gen d_azar = (runiform() < .5)
gen y_elige = d_elige*y1 + (1-d_elige)*y0
gen y_azar = d_azar*y1 + (1-d_azar)*y0

* Parametro: ATE en estas 1.000 personas
gen tau = y1 - y0
quietly summarize tau
scalar ATE = r(mean)
display "ATE = " %5.3f ATE

* Bloque 1. Vocabulario previo por grupo en cada escenario
foreach e in elige azar {
    display _n "== Escenario: `e' =="
    tabstat vocab y0, by(d_`e') statistics(mean n) format(%6.3f)
    quietly reg y_`e' d_`e'
    display "Con-sin = " %5.3f _b[d_`e'] "   ATE = " %5.3f ATE
    quietly summarize y0 if d_`e' == 1
    scalar m1 = r(mean)
    quietly summarize y0 if d_`e' == 0
    display "Sesgo de seleccion E[Y(D=0)|D=1]-E[Y(D=0)|D=0] = " %5.3f m1 - r(mean)
    quietly correlate d_`e' vocab, covariance
    display "Cov(D, vocab) = " %5.3f r(cov_12)
}

export delimited id vocab y0 y1 d_elige d_azar using "F7_azar.csv", replace

* Graficos. Puntos con un poco de ruido vertical para que no se encimen los aciertos enteros.
gen yj_elige = y_elige + runiform(-.25, .25)
gen yj_azar = y_azar + runiform(-.25, .25)
local col0 "navy%45"
local col1 "dkorange%55"
foreach e in elige azar {
    local tit = cond("`e'" == "elige", "Cada persona elige", "Asignación aleatoria")
    twoway (scatter yj_`e' vocab if d_`e' == 0, msize(vsmall) mcolor(`col0')) ///
           (scatter yj_`e' vocab if d_`e' == 1, msize(vsmall) mcolor(`col1')), ///
           title("`tit'") xtitle("Vocabulario previo") ytitle("Aciertos") ///
           legend(order(1 "Texto" 2 "Lista") rows(1) pos(6)) name(s_`e', replace) nodraw
    twoway (kdensity vocab if d_`e' == 0, lcolor(navy) lwidth(medthick)) ///
           (kdensity vocab if d_`e' == 1, lcolor(dkorange) lwidth(medthick)), ///
           title("`tit'") xtitle("Vocabulario previo") ytitle("Densidad") ///
           legend(order(1 "Texto" 2 "Lista") rows(1) pos(6)) name(k_`e', replace) nodraw
    preserve
    contract d_`e' y0, freq(n)
    bysort d_`e': egen tot = total(n)
    gen frac = n/tot
    gen x = y0 + cond(d_`e' == 1, .18, -.18)
    twoway (bar frac x if d_`e' == 0, barwidth(.34) color(navy%75)) ///
           (bar frac x if d_`e' == 1, barwidth(.34) color(dkorange%75)), ///
           title("`tit'") xtitle("Aciertos que tendría sin la lista, Y(D=0)") ytitle("Fracción") ///
           xlabel(0/6) legend(order(1 "Texto" 2 "Lista") rows(1) pos(6)) name(h_`e', replace) nodraw
    restore
}
graph combine s_elige s_azar, rows(1) ycommon xcommon xsize(10) ysize(4.8) graphregion(margin(medium))
graph export "F7_azar_dispersion.png", replace width(1800)
graph combine k_elige k_azar, rows(1) ycommon xcommon xsize(10) ysize(4.8) graphregion(margin(medium))
graph export "F7_azar_densidad.png", replace width(1800)
graph combine h_elige h_azar, rows(1) ycommon xcommon xsize(10) ysize(4.8) graphregion(margin(medium))
graph export "F7_azar_y0.png", replace width(1800)
