* Sesion 19. La gente decide entrar: emparejamiento exacto. Caso ficticio (Ruta Empleo con inscripcion voluntaria).
* Simula los datos, corre los bloques 1-7 y exporta F19_emparejamiento.csv para R y Python.
version 18
clear all
set seed 20270450
set obs 4000
gen id = _n
* educ: 1 basica, 2 media, 3 superior
gen u = runiform()
gen educ = 1 + (u > .35) + (u > .75)
gen mujer = runiform() < .5
gen edad = 18 + floor(11*runiform())
gen muni = 1 + floor(30*runiform())
gen motivado = runiform() < .5
* Probabilidad de inscribirse: depende de educacion y sexo (escenario A)
gen p = cond(educ==1, cond(mujer, .80, .70), cond(educ==2, cond(mujer, .35, .25), cond(mujer, .10, 0)))
gen d = runiform() < p
* Empleo sin programa y efecto del programa (en puntos, sobre 0/1)
gen p0 = cond(educ==1, .30, cond(educ==2, .45, .65)) - .08*mujer
gen tau = cond(educ==1, .14, cond(educ==2, .06, .02))
gen e = runiform()
gen empleo = e < p0 + tau*d
* Escenario B: los motivados se inscriben mas y consiguen mas empleo con o sin programa
gen pB = min(max(p + .3*motivado - .15, 0), 1) * (p > 0)
gen dB = runiform() < pB
gen empleoB = e < p0 + .16*motivado - .08 + tau*dB
label define ed 1 "basica" 2 "media" 3 "superior"
label values educ ed
egen celda = group(educ mujer), label

* Bloque 1. Quien se inscribe, y la comparacion ingenua
table educ mujer, stat(mean d) nformat(%4.2f)
reg empleo d, vce(robust)

* Bloque 2. Balance: los inscritos son distintos
tab educ d, col nofreq
tab mujer d, col nofreq

* Bloque 3. Comparar dentro de celdas, a mano
preserve
collapse (mean) empleo (count) n=id, by(educ mujer d)
reshape wide empleo n, i(educ mujer) j(d)
gen dif = empleo1 - empleo0
list educ mujer n0 n1 empleo0 empleo1 dif, noobs sep(0)
sum dif [fw=n1]
display "ATT a mano = " %6.4f r(mean)
restore

* Bloque 4. Lo mismo con teffects. Stata se queja: hay personas sin pareja exacta
capture noisily teffects nnmatch (empleo educ mujer) (d), atet ematch(educ mujer) osample(sinpareja)
tab educ mujer if sinpareja
* son los hombres con educacion superior: ninguno se inscribio. Sin ellos:
teffects nnmatch (empleo educ mujer) (d) if !sinpareja, atet ematch(educ mujer)
* el ATE de todos no se puede sin ellos: no hay con quien comparar a los no inscritos de esa celda

* Bloque 5. Regresion con celdas: otro promedio
reg empleo d i.celda, vce(robust)
* pesos de la regresion: n * p(1-p) en cada celda
preserve
collapse (mean) pd=d (count) n=id, by(celda)
gen peso_reg = n*pd*(1-pd)
gen peso_att = n*pd
foreach w in peso_reg peso_att {
    quietly sum `w'
    replace `w' = `w'/r(sum)
}
list celda n pd peso_att peso_reg, noobs sep(0)
restore

* Bloque 6. Mas variables, mas celdas vacias: edad exacta y municipio
egen celda2 = group(educ mujer edad muni)
bysort celda2: egen nt = total(d)
bysort celda2: egen nc = total(1-d)
count if d & nc == 0
display "inscritos sin pareja: " r(N)
quietly levelsof celda2
display "celdas: " r(r)

* Bloque 7. Escenario B: la motivacion no se observa
reg empleoB dB, vce(robust)
teffects nnmatch (empleoB educ mujer) (dB) if !sinpareja, atet ematch(educ mujer)
sum tau if dB
display "ATT verdadero escenario B = " %6.4f r(mean)
sum tau if d
display "ATT verdadero escenario A = " %6.4f r(mean)

keep id educ mujer edad muni d empleo dB empleoB
export delimited F19_emparejamiento.csv, replace
