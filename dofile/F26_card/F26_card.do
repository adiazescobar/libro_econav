* Sesion 26. Variables instrumentales con datos reales: crecer cerca de una universidad (Card, 1995).
* Datos: card.dta, la base que acompana el libro de Wooldridge (NLS Young Men). Se lee directamente de su fuente; no se redistribuye.
version 18
use "http://fmwww.bc.edu/ec-p/data/wooldridge/card.dta", clear
* Controles de Card: experiencia y su cuadrado, raza, region y ciudad en 1976, region y ciudad en 1966
global X exper expersq black south smsa reg661-reg668 smsa66
label var nearc4 "Crecio cerca de una universidad de 4 anios"

* Bloque 1. Datos y MCO
summarize lwage educ nearc4
reg lwage educ, robust
reg lwage educ $X, robust

* Bloque 2. Primera etapa: crecer cerca y anios de educacion
reg educ nearc4 $X, robust
test nearc4

* Bloque 3. Forma reducida: crecer cerca y salario
reg lwage nearc4 $X, robust

* Bloque 4. VI
quietly reg lwage nearc4 $X
scalar fr = _b[nearc4]
quietly reg educ nearc4 $X
scalar pe = _b[nearc4]
display "forma reducida / primera etapa = " %6.4f fr/pe
ivregress 2sls lwage $X (educ = nearc4), robust
estat firststage

* Bloque 5. Sin controles
ivregress 2sls lwage (educ = nearc4), robust

* Bloque 6. Esta balanceado el instrumento? Variables medidas antes o que no deberia mover la cercanía
foreach v in IQ KWW fatheduc motheduc {
	display _n "----- `v' -----"
	reg `v' nearc4, robust
	reg `v' nearc4 $X, robust
}

