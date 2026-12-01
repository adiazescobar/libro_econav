* Sesion 6. Resultados potenciales: lo que se ve y lo que no se ve.
* Simulacion: 2.000 inscritos en un programa de capacitacion. Ingreso mensual en miles de pesos.
* Solo en una simulacion se conocen los dos resultados de cada persona.
* Exporta F6_inscritos.csv para replicar en R o Python.
version 19
clear all
set seed 20270108
set obs 2000
gen id = _n
gen motivacion = rnormal()
* Ingreso sin el programa y ganancia del programa: los dos suben con la motivacion
gen y0  = round(700 + 120*motivacion + rnormal(0, 150))
gen tau = round(150 + 60*motivacion + rnormal(0, 50))
gen y1  = y0 + tau
* La gente decide si entra: los mas motivados entran mas
gen d = (motivacion + rnormal() > 0)
gen y = cond(d == 1, y1, y0)

* ---- 1. Lo que se ve: diferencia de medias y regresion ----
tabstat y, by(d) statistics(mean n)
reg y d

* ---- 2. Lo que no se ve: los parametros verdaderos ----
quietly sum tau
scalar ate = r(mean)
quietly sum tau if d == 1
scalar att = r(mean)
quietly sum tau if d == 0
scalar atu = r(mean)
quietly sum y0 if d == 1
scalar y0t = r(mean)
quietly sum y0 if d == 0
scalar y0c = r(mean)
quietly sum d
scalar p = r(mean)
display "ATE = " %7.2f ate "   ATT = " %7.2f att "   ATU = " %7.2f atu "   p = " %5.3f p
display "Sesgo de seleccion E[Y0|D=1]-E[Y0|D=0] = " %7.2f y0t - y0c
display "Sesgo por efectos heterogeneos (1-p)(ATT-ATU) = " %7.2f (1 - p)*(att - atu)
display "ATE + seleccion + heterogeneos = " %7.2f ate + (y0t - y0c) + (1 - p)*(att - atu)
display "ATT + seleccion = " %7.2f att + (y0t - y0c)

* ---- 3. La regresion por dentro: u = [Y0 - E(Y0)] + D(tau - ATE) ----
quietly sum y0
gen u = (y0 - r(mean)) + d*(tau - ate)
tabstat u, by(d) statistics(mean)

* ---- 4. Si el programa se hubiera sorteado ----
gen r = runiform()
sort r
gen z = _n <= 1000
sort id
gen y_sorteo = cond(z == 1, y1, y0)
reg y_sorteo z
tabstat y0 tau, by(z) statistics(mean)

keep id motivacion y0 y1 d y z y_sorteo
export delimited using "F6_inscritos.csv", replace
