* Laboratorio 4: la Beca Talento y la universidad cerca (caso ficticio). Variables instrumentales y regresion discontinua.
* Primera hora con la base de ejemplo; en la segunda, cambie "ejemplo" por su version (por ejemplo, v07).
* Requiere rdrobust y rddensity (ssc install rdrobust; ssc install rddensity).
version 18
clear all
import delimited "beca_universidad_ejemplo.csv", clear

* Paso 1. La base y la regla: proporcion con beca bajo y desde 60
count
gen elegible = puntaje >= 60
tabulate elegible beca, row

* Paso 2. Regresion discontinua difusa en 60: primera etapa, forma reducida y efecto
rdrobust beca puntaje, c(60)
rdrobust matricula puntaje, c(60)
rdrobust matricula puntaje, c(60) fuzzy(beca)

* Paso 3. Revisar la regresion discontinua: densidad, una caracteristica previa y un umbral falso
rddensity puntaje, c(60)
rdrobust privado puntaje, c(60)
rdrobust matricula puntaje if puntaje < 60, c(50)

* Paso 4. Variables instrumentales: la universidad cerca como instrumento de la matricula
reg ingreso matricula urbano, vce(robust)
reg matricula cerca urbano, vce(robust)
test cerca
reg ingreso cerca urbano, vce(robust)
ivregress 2sls ingreso urbano (matricula = cerca), vce(robust)

* Paso 5. Sin el control urbano: el instrumento y urbano estan relacionados
reg cerca urbano, vce(robust)
ivregress 2sls ingreso (matricula = cerca), vce(robust)
