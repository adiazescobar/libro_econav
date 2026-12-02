* Sesion 7. Analisis del experimento de palabras.
* Lee el CSV de la actividad "Sesion 7 · Experimento: palabras" (o la base de ejemplo F7_experimento.csv).
* D = 1: lista de palabras con su definicion. D = 0: texto que usa las palabras. Resultado: aciertos (0 a 6).
version 19
clear all
import delimited using "F7_experimento.csv", varnames(nonames) rowrange(2) stringcols(_all) clear
rename (v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 v11 v12) (usuario nombre libros_r econ_r p1 p2 p3 p4 p5 p6 D aciertos)
destring D aciertos, replace
* Linea de base: libros leidos (0 = ninguno, 1 = 1-2, 2 = 3-5, 3 = 6 o mas) y pregrado en economia
gen libros = strpos("abcd", libros_r) - 1
gen econ = (econ_r == "a")
label define D 0 "Texto" 1 "Lista"
label values D D
tab D

* ---- 1. Balance: variables de antes de la asignacion aleatoria ----
ttest libros, by(D)
ttest econ, by(D)
* Prueba conjunta: si la asignacion aleatoria funciono, la linea de base no predice D
reg D libros econ, vce(robust)
test libros econ

* ---- 2. El efecto ----
tabstat aciertos, by(D) statistics(mean sd n)
reg aciertos D, vce(robust)
* Con controles de antes de la asignacion aleatoria: mismo estimando, mas precision si predicen el resultado
reg aciertos D libros econ, vce(robust)
