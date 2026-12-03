* Laboratorio de la unidad (sesion 14): evaluar Ruta Empleo.
* Caso ficticio. Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
* Necesita: ssc install leebounds
version 19
clear all
local v "ejemplo"

* Paso 1. Abrir las dos bases y pegar el acta a cada joven
import delimited "acta_asignacion_`v'.csv", clear
tempfile acta
save `acta'
import delimited "ruta_empleo_`v'.csv", clear
merge m:1 barrio using `acta', assert(match) nogenerate
describe, short
codebook barrio, compact

* Paso 2. Acta frente a registro: barrio por barrio
preserve
collapse (max) asignado tratamiento, by(barrio)
tab asignado tratamiento
list barrio asignado tratamiento if asignado != tratamiento, noobs
restore

* Paso 3. Balance de la linea de base (errores agrupados por barrio)
foreach x in edad mujer educ empleo_base {
    reg `x' asignado, vce(cluster barrio)
}

* Paso 4. Efecto de la oferta (ITT): asignacion del acta, errores agrupados por barrio
* empleo esta vacio para quienes no respondieron: todo se calcula entre los encontrados
reg empleo asignado, vce(cluster barrio)
* Lo mismo con el registro y con errores robustos sin agrupar: comparar
reg empleo tratamiento, vce(cluster barrio)
reg empleo asignado, vce(robust)

* Paso 5. Primera etapa y LATE, en la misma muestra del ITT (quienes respondieron)
reg participo asignado if respondio == 1, vce(cluster barrio)
* small: misma correccion de muestra finita (CR1, G-1 grados de libertad) que reg
ivregress 2sls empleo (participo = asignado), vce(cluster barrio) small
* Referencia: primera etapa en toda la muestra
reg participo asignado, vce(cluster barrio)

* Paso 6. Atricion: tasas por grupo y cotas de Lee
reg respondio asignado, vce(cluster barrio)
leebounds empleo asignado

* Paso 7. Dos trampas
* (a) comparar por tratamiento recibido
reg empleo participo, vce(cluster barrio)
* (b) controlar por algo que el programa cambia
reg empleo asignado cv_actualizado, vce(cluster barrio)
