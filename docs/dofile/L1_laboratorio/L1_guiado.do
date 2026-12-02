* Laboratorio de fundamentos, primera hora: del CSV al resultado (Stata).
* Datos de ejemplo con la misma estructura que los de la clase.
* Los mismos siete pasos estan en L1_guiado.R y L1_guiado.py.
clear all
set more off

* ---- 1. Abrir el CSV y mirarlo ----
import delimited "palabras_ejemplo.csv", clear encoding(utf8) case(preserve)
describe
list in 1/5
tab D

* ---- 2. Preparar: letras a numeros ----
gen lib = strpos("abcd", libros) - 1
rename economia econ
gen ok_exiguo = r_exiguo == "a"
tab libros lib

* ---- 3. Promedios por grupo y su diferencia ----
tabstat aciertos, by(D) stat(n mean sd)
summarize aciertos if D == 1
scalar m1 = r(mean)
summarize aciertos if D == 0
scalar m0 = r(mean)
display "diferencia lista - texto = " m1 - m0

* ---- 4. La regresion es la diferencia; beta = Cov(D,y)/Var(D) (sesion 1) ----
reg aciertos D
correlate D aciertos, covariance
matrix C = r(C)
display "Cov(D,y)/Var(D) = " C[2,1] / C[1,1]

* ---- 5. Errores estandar: clasico y robusto (sesion 5) ----
reg aciertos D
reg aciertos D, vce(robust)

* ---- 6. Balance: una por una y conjunta (sesion 7) ----
reg lib D, vce(robust)
reg econ D, vce(robust)
reg D lib econ, vce(robust)

* ---- 7. Controles de antes; no controlar por algo que el tratamiento afecta (sesion 3) ----
reg aciertos D lib econ, vce(robust)
reg aciertos D lib econ ok_exiguo, vce(robust)
