* Sesion 7. Base de ejemplo del experimento de palabras, con el mismo formato del CSV de la app.
* En clase se reemplaza por el CSV que descarga la profesora (actividad "Sesion 7 · Experimento: palabras").
* Columnas: usuario, nombre, libros (a-d), pregrado en economia (a = si, b = no),
* seis respuestas (a = correcta), D (1 = lista con definiciones, 0 = texto) y aciertos.
version 19
clear all
set seed 20270109
set obs 36
gen usuario = "est" + string(_n, "%02.0f")
gen nombre = "Estudiante " + string(_n)
* Linea de base
gen u = runiform()
gen libros = cond(u < .2, "a", cond(u < .55, "b", cond(u < .85, "c", "d")))
gen econ = cond(runiform() < .4, "a", "b")
* Asignacion aleatoria Bernoulli(1/2)
gen D = runiform() < .5
* Cada pregunta se acierta con probabilidad que sube con D y con los libros leidos
gen nlib = strpos("abcd", libros) - 1
forvalues j = 1/6 {
    gen acierta`j' = runiform() < .45 + .30*D + .05*nlib
    gen p`j' = cond(acierta`j', "a", substr("bcd", ceil(3*runiform()), 1))
}
egen aciertos = rowtotal(acierta*)
keep usuario nombre libros econ p1 p2 p3 p4 p5 p6 D aciertos
order usuario nombre libros econ p1 p2 p3 p4 p5 p6 D aciertos
export delimited using "F7_experimento.csv", replace novarnames
* Encabezado como el de la app
file open f using "F7_encabezado.txt", write replace
file write f "usuario,nombre,Pregunta 1 — s7x-1,Pregunta 2 — s7x-2,Pregunta 3 — s7x-4,Pregunta 4 — s7x-5,Pregunta 5 — s7x-6,Pregunta 6 — s7x-7,Pregunta 7 — s7x-8,Pregunta 8 — s7x-9,D,aciertos" _n
file close f
!cat F7_encabezado.txt F7_experimento.csv > F7_tmp.csv && mv F7_tmp.csv F7_experimento.csv && rm F7_encabezado.txt
