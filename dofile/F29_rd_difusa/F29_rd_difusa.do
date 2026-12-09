* Sesion 29. Regresion discontinua difusa. Beca Talento (ficticia): desde 60 puntos se ofrece la beca,
* pero no todos la toman, y algunos con menos de 60 la consiguen por otra via (una beca departamental).
* Requiere rdrobust (ssc install rdrobust). Exporta F29_rd.csv para R y Python.
version 18
clear all
set seed 20270719
set obs 6000
gen id = _n
gen p0 = max(0, min(100, rnormal(55, 15)))
gen puntaje = round(p0, .1)
gen elegible = puntaje >= 60
* Tres tipos (no observados): 10% la consigue siempre, 25% nunca la toma, 65% la toma solo si se la ofrecen
gen t = runiform()
gen siempre = t < .10
gen nunca = t >= .75
gen beca = siempre | (!nunca & elegible)
* Efecto de la beca: 20 puntos para quienes la toman solo si se la ofrecen (cumplidores)
gen efecto = cond(siempre, .10, cond(nunca, .05, .20))
gen u = runiform()
gen matricula = u < .05 + .004*p0 + .00012*(p0 - 50)^2 + .10*siempre - .12*nunca + efecto*beca
gen x = puntaje - 60

* Bloque 1. La regla ya no se cumple siempre
tabulate elegible beca, row
preserve
gen intervalo = floor(puntaje) + .5
keep if inrange(puntaje, 40, 79.9)
collapse (mean) beca matricula, by(intervalo)
twoway (scatter beca intervalo if intervalo < 60, mcolor(navy)) (scatter beca intervalo if intervalo > 60, mcolor(orange)), ///
	xline(60, lcolor(gs8) lpattern(dash)) ylabel(0(.2)1) xtitle("Puntaje") ytitle("Proporción con beca") ///
	title("Primera etapa", size(medium)) legend(off) graphregion(color(white)) name(g1, replace)
twoway (scatter matricula intervalo if intervalo < 60, mcolor(navy)) (scatter matricula intervalo if intervalo > 60, mcolor(orange)), ///
	xline(60, lcolor(gs8) lpattern(dash)) ylabel(0(.2)1) xtitle("Puntaje") ytitle("Proporción que se matricula") ///
	title("Forma reducida", size(medium)) legend(off) graphregion(color(white)) name(g2, replace)
graph combine g1 g2, rows(1) graphregion(color(white)) xsize(8) ysize(3.5)
graph export F29_rd.png, replace width(1600)
restore

* Bloque 2. Primera etapa: cuanto salta la proporcion con beca en 60
rdrobust beca puntaje, c(60) h(10) kernel(uniform)

* Bloque 3. Forma reducida: cuanto salta la matricula en 60
rdrobust matricula puntaje, c(60) h(10) kernel(uniform)

* Bloque 4. Regresion discontinua difusa: el cociente, con la misma ventana y con la ventana de rdrobust
rdrobust matricula puntaje, c(60) h(10) kernel(uniform) fuzzy(beca)
rdrobust matricula puntaje, c(60) fuzzy(beca)

* Bloque 5. Lo mismo con ivregress, y la comparacion equivocada
* Instrumento: ser elegible; controles: el puntaje con pendiente distinta a cada lado
gen elegible_x = elegible*x
ivregress 2sls matricula x elegible_x (beca = elegible) if abs(x) <= 10, vce(robust)
reg matricula beca x if abs(x) <= 10, vce(robust)

display "Efecto verdadero para los cumplidores = 0,20"
export delimited id puntaje beca matricula using F29_rd.csv, replace
