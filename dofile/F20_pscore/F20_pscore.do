* Sesion 20. Propensity score: emparejar y ponderar. Caso ficticio (Ruta Empleo con inscripcion voluntaria).
* Simula los datos, corre los bloques 1-7 y exporta F20_pscore.csv para R y Python.
version 18
clear all
set seed 20270408
set obs 4000
gen id = _n
gen educ = 6 + floor(11*runiform())
gen edad = 18 + floor(11*runiform())
gen meses = floor(25*runiform())
gen mujer = runiform() < .5
* Quien se inscribe: menos educacion, mas meses sin empleo, mas joven
gen xb = .3 - .45*(educ-11) + .08*(meses-12) - .08*(edad-23) + .2*mujer
gen p = invlogit(xb)
gen d = runiform() < p
* Empleo sin programa y efecto (sobre 0/1); el efecto baja con la educacion
gen p0 = .20 + .04*(educ-6) - .006*meses - .06*mujer
gen tau = .18 - .012*(educ-6)
gen empleo = runiform() < p0 + tau*d
sum tau if d
scalar att_v = r(mean)
display "ATT verdadero = " %6.4f att_v

* Bloque 1. Comparacion ingenua y balance
reg empleo d, vce(robust)
tabstat educ edad meses mujer, by(d) stat(mean) nototal format(%6.2f)
* celdas exactas con las cuatro variables
egen celda = group(educ edad meses mujer)
bysort celda: egen nc = total(1-d)
count if d & nc == 0
local sin = r(N)
count if d
display "inscritos sin pareja exacta: `sin' de " r(N)

* Bloque 2. El propensity score y el soporte comun
logit d educ edad meses mujer
predict ps, pr
sum ps if d
sum ps if !d
twoway (histogram ps if d, width(.05) start(0) color(navy%60)) ///
       (histogram ps if !d, width(.05) start(0) color(cranberry%45)), ///
       legend(order(1 "Inscritos" 2 "No inscritos") position(6) rows(1)) ///
       xtitle("Propensity score") ytitle("Densidad") scheme(s1color)
graph export F20_soporte.png, replace width(1400)

* Bloque 3. Comparar dentro de quintiles del propensity score
xtile q = ps, nq(5)
preserve
collapse (mean) empleo educ (count) n=id, by(q d)
reshape wide empleo educ n, i(q) j(d)
gen dif = empleo1 - empleo0
list q n0 n1 educ0 educ1 empleo0 empleo1 dif, noobs sep(0)
sum dif [fw=n1]
display "ATT por quintiles = " %6.4f r(mean)
restore

* Bloque 4. Emparejar por el propensity score (vecino mas cercano)
teffects psmatch (empleo) (d educ edad meses mujer, logit), atet

* Bloque 5. Ponderar: IPW a mano y con teffects
gen w = cond(d, 1, ps/(1-ps))
reg empleo d [pw=w]
teffects ipw (empleo) (d educ edad meses mujer, logit), atet

* Bloque 6. Balance antes y despues de ponderar
tebalance summarize

* Bloque 7. Pesos extremos
sum w if !d, detail
gsort -w
list id educ meses ps w in 1/5 if !d, noobs
quietly sum w if !d
scalar suma = r(sum)
quietly sum w if !d
gen w2 = w^2
quietly sum w2 if !d
display "tamano efectivo de los controles = " %6.1f (suma^2)/r(sum) " de " r(N)
display "ATT verdadero = " %6.4f att_v

keep id educ edad meses mujer d empleo
export delimited F20_pscore.csv, replace
