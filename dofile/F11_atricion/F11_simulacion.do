* Sesion 11. Atricion: cuando se pierden personas en el seguimiento.
* Simulacion en vivo: la corre la profesora; antes de cada bloque, los estudiantes predicen.
* Oferta z asignada aleatoriamente. Resultado: ingreso mensual (miles de pesos) un anio despues.
* x: variable de linea de base (observada). u: lo que nadie mide (empuje, redes).
* w: visita extra de la encuestadora, asignada aleatoriamente; solo cambia la probabilidad de encontrar a la persona.
* Respuesta: la oferta hace mas facil encontrar a la gente y es mas dificil encontrar a quienes les fue peor (u bajo).
* Correr desde esta carpeta: exporta F11_simulacion.csv.
version 19
clear all
set seed 20270302
set obs 10000
gen id = _n
gen x = rnormal()
gen u = rnormal()
gen z = runiform() < .5
gen w = runiform() < .5
gen y0 = 600 + 80*x + 120*u + 100*rnormal()
gen y1 = y0 + 60
gen y_todos = cond(z, y1, y0)
* Respuesta potencial con y sin oferta, con el mismo error para cada persona
gen er = rnormal()
gen r0 = (1.9 + .15*x + 2.5*u + .6*w + er) > 0
gen r1 = (1.9 + .7 + .15*x + 2.5*u + .6*w + er) > 0
gen r = cond(z, r1, r0)
* Lo que ve el investigador: y solo si se encontro a la persona
gen y = y_todos if r == 1

* ---------------------------------------------------------------
* Bloque 1. Cuantos se encontraron en cada grupo
* ---------------------------------------------------------------
tabstat r, by(z) statistics(mean n) format(%6.3f)
reg r z, vce(robust)

* ---------------------------------------------------------------
* Bloque 2. Balance de la linea de base entre los que se encontraron
* ---------------------------------------------------------------
reg x z if r == 1, vce(robust)

* ---------------------------------------------------------------
* Bloque 3. La comparacion entre los encontrados
* ---------------------------------------------------------------
reg y z, vce(robust)

* ---------------------------------------------------------------
* Bloque 4. La verdad (solo en una simulacion)
* ---------------------------------------------------------------
reg y_todos z, vce(robust)
gen tipo = cond(r0 & r1, "siempre", cond(r1 & !r0, "solo con oferta", cond(!r1 & !r0, "nunca", "solo sin oferta")))
tab tipo
tabstat u, by(tipo) statistics(mean n) format(%6.2f)

* ---------------------------------------------------------------
* Bloque 5. Cotas de Manski: sin supuestos sobre los que faltan; el ingreso entre el minimo y el maximo observados
* ---------------------------------------------------------------
quietly summarize y
scalar ymin = r(min)
scalar ymax = r(max)
foreach g in 0 1 {
    quietly summarize r if z == `g'
    scalar q`g' = r(mean)
    quietly summarize y if z == `g'
    scalar m`g' = r(mean)
}
scalar man_inf = (q1*m1 + (1-q1)*ymin) - (q0*m0 + (1-q0)*ymax)
scalar man_sup = (q1*m1 + (1-q1)*ymax) - (q0*m0 + (1-q0)*ymin)
display "Manski: [" %7.1f man_inf ", " %7.1f man_sup "]   soporte [" %6.0f ymin ", " %6.0f ymax "]"

* ---------------------------------------------------------------
* Bloque 6. Cotas de Lee: suponer que la oferta nunca hace que alguien deje de responder
* ---------------------------------------------------------------
scalar p = (q1 - q0)/q1
display "Proporcion a recortar entre los tratados encontrados: " %6.4f p
quietly summarize y if z == 1, detail
* Recortar la proporcion p de arriba (cota inferior) o de abajo (cota superior)
_pctile y if z == 1, percentiles(`=100*p' `=100*(1-p)')
scalar c_baja = r(r1)
scalar c_alta = r(r2)
quietly summarize y if z == 1 & y <= c_alta
scalar t_inf = r(mean)
quietly summarize y if z == 1 & y >= c_baja
scalar t_sup = r(mean)
display "Lee: [" %6.1f t_inf - m0 ", " %6.1f t_sup - m0 "]"
* Verdad para quienes siempre responden
gen tau = y1 - y0
quietly summarize tau if r0 & r1
display "Efecto en quienes siempre responden: " %6.1f r(mean)
* Lo mismo con el comando del SSC (ssc install leebounds), que agrega errores estandar
capture noisily leebounds y z

* ---------------------------------------------------------------
* Bloque 7. Reponderar: suponer que la atricion depende solo de lo observado (x)
* ---------------------------------------------------------------
logit r i.z##c.x
predict phat, pr
gen ipw = 1/phat if r == 1
reg y z [pw = ipw], vce(robust)

* ---------------------------------------------------------------
* Bloque 8. Heckman: un modelo para la respuesta, con normalidad y una variable excluida (w)
* ---------------------------------------------------------------
gen encontrado = r
heckman y z x, select(encontrado = z x w) twostep
* Sin la variable excluida: identificado solo por la forma funcional
heckman y z x, select(encontrado = z x) twostep

export delimited id x z w r y using "F11_simulacion.csv", replace
