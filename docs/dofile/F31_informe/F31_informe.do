* Sesion 31. Revisar un informe con las cuatro preguntas. Programa Primer Empleo (ficticio).
* Subsidio a empresas que contratan jovenes de 18 a 25 anos. 80 municipios; 40, escogidos con
* asignacion aleatoria, ofrecen el programa. En esos municipios cada joven decide si participa.
* El "empuje" de cada joven no se observa: cambia quien participa, quien consigue empleo y cuanto gana.
* Participan mas los de menos empuje (les cuesta mas conseguir empleo).
* Participar sube 20 puntos la probabilidad de empleo (hasta el tope de 1); no cambia el salario de nadie.
* Requiere leebounds (ssc install leebounds) solo para la ultima linea. Exporta F31_primer_empleo.csv.
version 18
clear all
set seed 20270644
set obs 80
gen municipio = _n
* Asignacion aleatoria de 40 de los 80 municipios
gen r = runiform()
sort r
gen oferta = _n <= 40
sort municipio
drop r
gen u_m = rnormal(0, .10)
expand 50
gen id = _n
gen educ = 9 + floor(5*runiform())
gen empuje = rnormal()
gen participa = oferta & (runiform() < invlogit(-.2 - 1.2*empuje))
* Empleo con y sin participar (el mismo azar U: participar nunca quita el empleo)
gen p0 = min(.95, max(.02, .40 + .15*empuje + .02*(educ - 11) + u_m))
gen U = runiform()
gen empleo0 = U < p0
gen empleo1 = U < p0 + .20
gen empleo = cond(participa, empleo1, empleo0)
* Salario en miles de pesos mensuales: igual con o sin programa; se ve solo si hay empleo
gen salario = max(400, round(1300 + 300*empuje + 60*(educ - 11) + rnormal(0, 200))) if empleo

* Bloque 1. Lo que dice el informe (afirmacion A): participantes frente a no participantes
reg empleo participa, vce(robust)

* Bloque 2. La comparacion que permite la asignacion aleatoria: municipios con y sin oferta
reg educ oferta, vce(cluster municipio)
reg empleo oferta, vce(robust)
reg empleo oferta, vce(cluster municipio)

* Bloque 3. Participar: ITT dividido por cuanto sube la participacion (afirmacion B)
reg participa oferta, vce(cluster municipio)
ivregress 2sls empleo (participa = oferta), vce(cluster municipio)

* Bloque 4. Salario entre quienes trabajan (afirmacion C)
reg salario oferta, vce(robust)
reg salario oferta, vce(cluster municipio)

* Bloque 5. Cotas de Lee: suponer que la oferta no saca a nadie del empleo
quietly summarize empleo if oferta == 1
scalar q1 = r(mean)
quietly summarize empleo if oferta == 0
scalar q0 = r(mean)
quietly summarize salario if oferta == 0
scalar m0 = r(mean)
scalar p = (q1 - q0)/q1
display "Proporcion a recortar entre los empleados con oferta: " %6.3f p
_pctile salario if oferta == 1, percentiles(`=100*p' `=100*(1-p)')
scalar c_baja = r(r1)
scalar c_alta = r(r2)
quietly summarize salario if oferta == 1 & salario <= c_alta
scalar t_inf = r(mean)
quietly summarize salario if oferta == 1 & salario >= c_baja
scalar t_sup = r(mean)
display "Lee: [" %6.0f t_inf - m0 ", " %6.0f t_sup - m0 "]"

* Bloque 6. Lo que solo se ve en la simulacion
summarize empuje if participa
summarize empuje if oferta & !participa
summarize empleo1 empleo0
summarize empleo0 empleo1 if participa
capture noisily leebounds salario oferta

export delimited id municipio educ oferta participa empleo salario using F31_primer_empleo.csv, replace
