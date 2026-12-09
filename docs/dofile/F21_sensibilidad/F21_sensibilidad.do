* Sesion 21. Diagnostico y sensibilidad del propensity score. Caso ficticio (Ruta Empleo con inscripcion voluntaria).
* Simula los datos, corre los bloques 1-6 y exporta F21_sensibilidad.csv para R y Python.
version 18
clear all
set seed 20270454
set obs 6000
gen id = _n
gen educ = 6 + floor(11*runiform())
gen edad = 18 + floor(11*runiform())
gen meses = floor(25*runiform())
gen mujer = runiform() < .5
gen motivado = runiform() < .5
gen xb = .3 - .45*(educ-11) + .08*(meses-12) - .08*(edad-23) + .2*mujer
gen p0 = .32 + .04*(educ-6) - .006*meses - .06*mujer + .20*(motivado - .5)
gen tau = .18 - .012*(educ-6)
assert inrange(p0, 0, 1) & inrange(p0 + tau, 0, 1)
* Empleo el anio anterior al programa: mismas causas, nadie tenia el programa
gen previo = runiform() < p0
* Escenario A: la motivacion sube el empleo pero no cambia quien se inscribe
gen dA = runiform() < invlogit(xb)
gen empleoA = runiform() < p0 + tau*dA
* Escenario B: los motivados ademas se inscriben mas
gen dB = runiform() < invlogit(xb + 1.6*(motivado - .5))
gen empleoB = runiform() < p0 + tau*dB
foreach e in A B {
    quietly sum tau if d`e'
    scalar att`e' = r(mean)
    display "ATT verdadero `e' = " %6.4f att`e'
}

* Bloque 1. IPW en los dos escenarios
teffects ipw (empleoA) (dA educ edad meses mujer, logit), atet
teffects ipw (empleoB) (dB educ edad meses mujer, logit), atet

* Bloque 2. Placebo: el "efecto" sobre el empleo del anio anterior
teffects ipw (previo) (dA educ edad meses mujer, logit), atet
teffects ipw (previo) (dB educ edad meses mujer, logit), atet

* Bloque 3. Agregar el empleo previo al score
teffects ipw (empleoB) (dB educ edad meses mujer previo, logit), atet

* Bloque 4. Doble robustez: score y modelo del resultado
teffects ipwra (empleoB educ edad meses mujer) (dB educ edad meses mujer, logit), atet

* Bloque 5. De donde sale el sesgo en B (solo se puede porque simulamos la motivacion)
logit dB educ edad meses mujer
predict ps, pr
gen w = cond(dB, 1, ps/(1-ps))
quietly sum motivado if dB
scalar m1 = r(mean)
quietly sum motivado [aw=w] if !dB
scalar m0 = r(mean)
display "motivados: inscritos " %5.3f m1 "  no inscritos ponderados " %5.3f m0 "  brecha " %5.3f m1-m0
display "sesgo aproximado = 0,20 x brecha = " %6.4f .20*(m1-m0)
quietly teffects ipw (empleoB) (dB educ edad meses mujer, logit), atet
display "IPW - verdadero = " %6.4f _b[ATET:r1vs0.dB] - attB

* Bloque 6. Sensibilidad: que combinacion borraria el efecto estimado en A
quietly teffects ipw (empleoA) (dA educ edad meses mujer, logit), atet
scalar ipwA = _b[ATET:r1vs0.dA]
foreach brecha in .1 .2 .3 .5 {
    display "brecha " %3.1f `brecha' ": la variable tendria que subir el empleo " %5.1f 100*ipwA/`brecha' " puntos"
}
* Referencia: cuanto sube el empleo un anio mas de educacion, y cuanto difieren en educacion
reg empleoA educ edad meses mujer if !dA
logit dA educ edad meses mujer
predict psA, pr
gen wA = cond(dA, 1, psA/(1-psA))
tabstat educ meses if dA, stat(mean)
tabstat educ meses if !dA, stat(mean)
display "ATT verdadero A = " %6.4f attA "   B = " %6.4f attB

keep id educ edad meses mujer motivado previo dA empleoA dB empleoB
export delimited F21_sensibilidad.csv, replace
