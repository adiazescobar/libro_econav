* F10_simulacion.do
* Econometria Avanzada, sesion 10: incumplimiento. Simulacion en vivo.
* Correr bloque por bloque. Antes de cada bloque, pedir la prediccion al salon.
* Caso ficticio: se asigna aleatoriamente la oferta de un programa de empleo.
* Exporta F10_simulacion.csv (z, d, y) para R y Python.

clear all
set seed 20261123
set obs 10000

* Tres tipos de personas, que nadie observa en los datos reales
gen u = runiform()
gen tipo = cond(u < .08, 1, cond(u < .44, 2, 3))
label define tipo 1 "Siempre participa" 2 "Nunca participa" 3 "Cumplidor"
label values tipo tipo

* Empleo sin programa, distinto por tipo
gen p0 = cond(tipo==1, .45, cond(tipo==2, .20, .35))
* Efecto del programa: 9 puntos para cumplidores, 12 para quienes siempre participan
gen efecto = cond(tipo==1, .12, cond(tipo==3, .09, 0))

* La asignacion aleatoria de la oferta
gen z = runiform() < .5
* Quien participa
gen d = (tipo==1) | (tipo==3 & z==1)
* Resultado observado (empleo, 0 o 100)
gen y = 100*(runiform() < p0 + d*efecto)

* BLOQUE 1. PREDIGA: participantes contra no participantes (as-treated), mayor o menor que 9?
reg y d, robust

* BLOQUE 2. PREDIGA: los que cumplieron lo asignado (per-protocol): asignados que participaron contra asignados al control que no participaron
reg y z if (z==1 & d==1) | (z==0 & d==0), robust

* BLOQUE 3. El ITT. PREDIGA: mayor o menor que 9?
reg y z, robust

* BLOQUE 4. La primera etapa y el cociente de Wald
reg d z, robust
display "Primera etapa = " _b[z]
quietly reg y z
local itt = _b[z]
quietly reg d z
display "ITT / primera etapa = " `itt'/_b[z]

* BLOQUE 5. Lo mismo con variables instrumentales (se ve en la unidad de VI)
ivregress 2sls y (d = z), robust

* BLOQUE 6. Lo que solo la simulacion deja ver: los tipos y el efecto verdadero de cada uno
tab tipo z, col nofreq
gen efecto_pp = 100*efecto
table tipo, statistic(mean efecto_pp)
summarize efecto_pp
display "ATE verdadero = " r(mean)

* BLOQUE 7. Lo que los datos SI dicen de cada tipo, sin saber quien es quien
* Proporciones: siempre = P(D=1 | Z=0); nunca = P(D=0 | Z=1); cumplidores = el resto
quietly summarize d if z==0
local pi_s = r(mean)
quietly summarize d if z==1
local pi_n = 1 - r(mean)
local pi_c = 1 - `pi_s' - `pi_n'
display "Siempre: " %5.3f `pi_s' "   Nunca: " %5.3f `pi_n' "   Cumplidores: " %5.3f `pi_c'
* Empleo de quienes siempre participan (con programa) y de quienes nunca participan (sin programa)
quietly summarize y if z==0 & d==1
display "Empleo de quienes siempre participan, con programa: " %5.1f r(mean)
quietly summarize y if z==1 & d==0
display "Empleo de quienes nunca participan, sin programa: " %5.1f r(mean)
* Cumplidores: E[Y(1)|c] y E[Y(0)|c] con promedios de Y*D y de Y*(1-D)
gen yd = y*d
gen yn = y*(1-d)
quietly summarize yd if z==1
local a = r(mean)
quietly summarize yd if z==0
local y1c = (`a' - r(mean))/`pi_c'
quietly summarize yn if z==0
local b = r(mean)
quietly summarize yn if z==1
local y0c = (`b' - r(mean))/`pi_c'
display "Cumplidores: empleo con programa " %5.1f `y1c' ", sin programa " %5.1f `y0c' ", diferencia " %5.2f `y1c'-`y0c'
* Valores verdaderos, para comparar
gen y0_pp = 100*p0
gen y1_pp = 100*(p0+efecto)
table tipo, statistic(mean y0_pp y1_pp)

export delimited z d y using "F10_simulacion.csv", replace
