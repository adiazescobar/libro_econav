# Leer una regresión {#leer-regresion}

## Objetivos {-}

Al terminar este capítulo usted podrá leer una salida de regresión y decir en palabras qué significa cada coeficiente. Sabrá interpretar una pendiente, un resultado binario en puntos porcentuales, una variable dummy, una variable categórica, un logaritmo y una interacción. También sabrá qué no dice una regresión.

::: {.boxinfo}
**Antes de clase.** Lea el capítulo completo y resuelva los ejercicios del final. La clase empieza con ellos.
:::

## La base del capítulo {-}

Usaremos una sola base durante todo el capítulo. Es ficticia. Tiene 600 personas inscritas en un programa de empleo, con lo que se sabía de ellas al inscribirse y lo que pasó doce meses después.

| Variable | Qué mide |
|---|---|
| `meses` | Meses que llevaba buscando empleo al inscribirse |
| `mujer` | 1 si es mujer, 0 si es hombre |
| `hijos5` | 1 si tiene hijos menores de 5 años |
| `ciudad` | Ciudad A, B o C |
| `empleo` | 1 si tiene empleo a los 12 meses, 0 si no |
| `horas` | Horas trabajadas por semana a los 12 meses (0 si no trabaja) |
| `ingreso` | Ingreso laboral mensual en miles de pesos, solo para quienes trabajan |

La base y el código que produce todas las salidas están en `dofile/F1_leer_regresion/`. Usted no necesita correr nada. Necesita leer.

## La pendiente {-}

Empecemos con la pregunta más simple. ¿Las personas que llevaban más tiempo buscando empleo trabajan menos horas un año después? Las horas se miden para todas las personas inscritas. Quien no trabaja tiene cero horas. Por eso esta regresión mezcla dos cosas, tener o no empleo y cuántas horas trabaja quien tiene empleo.

```
------------------------------------------------------------------------------
       horas | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       meses |  -.4695888   .1224054    -3.84   0.000    -.7099854   -.2291921
       _cons |   21.66516   1.735554    12.48   0.000     18.25664    25.07369
------------------------------------------------------------------------------
Number of obs = 600     R-squared = 0.0240
```

El modelo que estimamos es

\[
\text{horas}_i=\beta_0+\beta_1\,\text{meses}_i+u_i ,
\]

donde \(u_i\) recoge todo lo demás que afecta las horas de la persona \(i\). Si el promedio de \(u\) no depende de los meses, el modelo dice que el promedio de horas cambia en línea recta con los meses,

\[
E[\text{horas}\mid \text{meses}]=\beta_0+\beta_1\,\text{meses}
\qquad\Longrightarrow\qquad
\beta_1=\frac{\Delta E[\text{horas}\mid\text{meses}]}{\Delta\,\text{meses}} .
\]

\(\beta_1\) es cuánto cambia el promedio de \(Y\) cuando \(X\) sube una unidad. Cómo se calculan \(\hat\beta_0\) y \(\hat\beta_1\) a partir de los datos es el tema del capítulo siguiente.

La regresión estimada es

\[
\widehat{\text{horas}} = 21{,}67 - 0{,}47\times\text{meses}.
\]

**El coeficiente de `meses`.** Cada mes adicional de búsqueda se asocia, en promedio, con 0,47 horas semanales menos de trabajo a los 12 meses. La frase tiene cuatro piezas y las cuatro son obligatorias.

1. **Cuánto cambia X.** Un mes.
2. **Cuánto cambia Y.** 0,47 horas, en promedio entre todas las personas inscritas, incluidas las que trabajan cero horas.
3. **En qué unidades.** Horas por semana. El signo dice la dirección.
4. **«Se asocia, en promedio».** Compara personas distintas. No dice qué le pasaría a una persona si buscara un mes más.

Para cambios más grandes se multiplica. Doce meses más de búsqueda se asocian con \(12\times0{,}47\approx5{,}6\) horas semanales menos.

**La constante.** Es la predicción cuando `meses` es cero. Nadie en la base tiene cero meses, porque el mínimo es uno. Por eso la constante aquí no tiene una lectura útil. Solo sirve para ubicar la recta.

**El \(R^2\).** Es 0,024. La recta explica el 2,4% de la variación de las horas. El \(R^2\) mide qué tan cerca quedan los puntos de la recta. No dice si el coeficiente es un efecto, ni si está estimado con precisión, ni si es grande o pequeño en términos prácticos. Un \(R^2\) bajo no invalida una regresión y uno alto no la valida.

::: {.boxnote title="Lo que se lee y lo que no"}
Las columnas de error estándar, \(t\), valor \(p\) e intervalo de confianza las estudiaremos en el capítulo de errores estándar. Por ahora lea solo el coeficiente.
:::

## Cuando el resultado es binario {-}

Ahora el resultado es `empleo`, que vale 1 o 0. Una regresión lineal con resultado binario se llama **modelo de probabilidad lineal**.

```
------------------------------------------------------------------------------
      empleo | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       meses |  -.0118296   .0029325    -4.03   0.000    -.0175888   -.0060705
       _cons |   .5377523   .0415787    12.93   0.000     .4560942    .6194104
------------------------------------------------------------------------------
```

El promedio de una variable 0/1 es una proporción. Si \(Y\) solo toma los valores 0 y 1,

\[
E[Y\mid X]=1\times P(Y=1\mid X)+0\times P(Y=0\mid X)=P(Y=1\mid X).
\]

Por eso el modelo lineal con resultado binario es un modelo para la probabilidad,

\[
P(\text{empleo}=1\mid\text{meses})=\beta_0+\beta_1\,\text{meses},
\]

y \(\beta_1\) es el cambio en la probabilidad cuando los meses suben en uno.

**Cómo se lee.** Multiplique por 100. Cada mes adicional de búsqueda se asocia con una probabilidad de empleo 1,18 **puntos porcentuales** menor.

**Puntos porcentuales no son porcentajes.** La tasa de empleo promedio es 39%. Una caída de 1,18 puntos porcentuales la lleva de 39% a 37,8%. En términos relativos es una caída de \(1{,}18/39\approx3\%\). Las dos cifras son correctas y dicen cosas distintas. Un informe que escribe «el empleo cae 1,18%» comete un error.

**Predicciones.** Para alguien con 24 meses de búsqueda la probabilidad predicha es \(0{,}538-0{,}0118\times24\approx0{,}254\), es decir 25,4%. En esta base todas las predicciones están entre 25% y 53%. Con otros datos una recta puede predecir valores menores que cero o mayores que uno, que no son probabilidades. El coeficiente se sigue leyendo como un cambio promedio en la probabilidad, pero conviene mirar dónde aparecen esas predicciones y para quiénes.

**¿Y logit o probit?** Son modelos que obligan a las predicciones a quedarse entre 0 y 1. Sus coeficientes no se leen como cambios de probabilidad. En este curso los usaremos solo para estimar la probabilidad de recibir un programa, en la unidad de emparejamiento. Para medir efectos usaremos el modelo de probabilidad lineal porque se lee directo en puntos porcentuales. Es una decisión del curso y no la única opción razonable.

## Una variable dummy {-}

Una dummy vale 1 o 0. Con una sola dummy como regresor, la regresión compara dos promedios. En el modelo \(Y_i=\beta_0+\beta_1\,\text{mujer}_i+u_i\) hay solo dos casos,

\[
E[Y\mid\text{mujer}=0]=\beta_0,\qquad E[Y\mid\text{mujer}=1]=\beta_0+\beta_1,
\]

así que

\[
\beta_1=E[Y\mid\text{mujer}=1]-E[Y\mid\text{mujer}=0].
\]

```
------------------------------------------------------------------------------
      empleo | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       mujer |   -.048893   .0401829    -1.22   0.224    -.1278096    .0300237
       _cons |   .4176245    .030204    13.83   0.000     .3583056    .4769434
------------------------------------------------------------------------------

   mujer |  Mean of empleo
---------+----------------
       0 |  .4176245
       1 |  .3687316
```

Compare las dos tablas. La constante es el promedio del grupo con `mujer = 0`, los hombres, 41,8%. El coeficiente es la diferencia entre mujeres y hombres, \(36{,}9-41{,}8=-4{,}9\) puntos porcentuales. Una regresión con una dummy es una diferencia de medias escrita de otra forma. Esta idea es la base de todo el curso.

## Una variable con varias categorías {-}

`ciudad` tiene tres categorías. No se puede meter como un número, porque «B» no es el doble de «A». Se crean dummies para cada categoría y se deja una por fuera. La que queda por fuera es la **categoría base**. Con A como base,

\[
Y_i=\beta_0+\beta_B\,B_i+\beta_C\,C_i+u_i,
\qquad
\beta_0=E[Y\mid A],\quad \beta_B=E[Y\mid B]-E[Y\mid A],\quad \beta_C=E[Y\mid C]-E[Y\mid A].
\]

```
------------------------------------------------------------------------------
      empleo | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
      ciudad |
          B  |  -.0047583   .0456771    -0.10   0.917    -.0944656     .084949
          C  |  -.0560808    .060237    -0.93   0.352     -.174383    .0622214
             |
       _cons |   .4022346   .0365163    11.02   0.000     .3305186    .4739507
------------------------------------------------------------------------------

ciudad |  Mean of empleo
-------+----------------
     A |  .4022346
     B |  .3974763
     C |  .3461538
```

La constante es el promedio de la ciudad A, 40,2%. Cada coeficiente es la diferencia **frente a la ciudad A**. La ciudad C tiene 5,6 puntos porcentuales menos de empleo que la A.

¿Y la diferencia entre C y B? No aparece en la salida. Se calcula restando, \(-5{,}61-(-0{,}48)=-5{,}13\) puntos. La ciudad C tiene 5,13 puntos menos de empleo que la B. Cambiar la categoría base cambia los coeficientes, pero no las predicciones de ningún grupo.

Si se incluyen las tres dummies más la constante, la regresión no se puede estimar, porque las tres dummies suman siempre uno y repiten la información de la constante. Stata elimina una automáticamente. Revise siempre cuál eliminó.

## Varios regresores a la vez {-}

Las evaluaciones casi nunca muestran regresiones con un solo regresor. Esta incluye meses, sexo y ciudad,

\[
E[\text{empleo}\mid\text{meses},\text{mujer},\text{ciudad}]=\beta_0+\beta_1\,\text{meses}+\beta_2\,\text{mujer}+\beta_B\,B+\beta_C\,C .
\]

Si se sube \(\text{meses}\) en uno y se dejan fijos sexo y ciudad, la predicción cambia exactamente en \(\beta_1\). Eso es lo que significa «manteniendo lo demás constante».

```
------------------------------------------------------------------------------
      empleo | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       meses |  -.0117939   .0029367    -4.02   0.000    -.0175614   -.0060263
       mujer |  -.0463028   .0397804    -1.16   0.245    -.1244298    .0318242
             |
      ciudad |
          B  |   .0005738    .045104     0.01   0.990    -.0880086    .0891563
          C  |  -.0600222   .0595141    -1.01   0.314    -.1769055     .056861
             |
       _cons |   .5735671   .0554223    10.35   0.000     .4647201    .6824142
------------------------------------------------------------------------------
```

**Cómo se lee.** Comparando personas del mismo sexo y de la misma ciudad, cada mes adicional de búsqueda se asocia con 1,18 puntos porcentuales menos de probabilidad de empleo. La frase nueva es «comparando personas con los mismos valores de los demás regresores». Cada coeficiente se lee así. El de `mujer` compara mujeres y hombres de la misma ciudad y con los mismos meses de búsqueda.

Aquí el coeficiente de `meses` casi no cambió frente a la regresión sin controles (−1,183 contra −1,179 puntos). Eso pasa cuando los meses de búsqueda no están relacionados con el sexo ni con la ciudad. Cuándo y por qué un coeficiente cambia al agregar controles es el tema del capítulo siguiente.

Agregar controles no convierte una asociación en un efecto. Solo cambia con quién se compara.

## Logaritmos {-}

El ingreso laboral varía mucho entre personas. Es común usar su logaritmo. La regresión siguiente usa solo a las 234 personas que trabajan.

```
------------------------------------------------------------------------------
    lingreso | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       meses |  -.0111506   .0027991    -3.98   0.000    -.0166655   -.0056357
       _cons |   6.950212   .0366234   189.78   0.000     6.878055    7.022369
------------------------------------------------------------------------------
```

**Qué es un logaritmo.** El logaritmo natural, \(\ln\), solo existe para números positivos. Su propiedad útil es que una diferencia de logaritmos es casi un cambio porcentual. Si una persona gana 1.000 y otra 1.100, la segunda gana 10% más. La diferencia de sus logaritmos es \(\ln 1.100-\ln 1.000=0{,}095\), cerca de 0,10. Para cambios pequeños, «diferencia de logaritmos por 100» y «cambio porcentual» son casi lo mismo. Para volver del logaritmo al número original se usa la exponencial, \(e^{x}\).

En fórmula, para cambios pequeños,

\[
\Delta\ln Y=\ln Y_1-\ln Y_0=\ln\frac{Y_1}{Y_0}\approx\frac{Y_1-Y_0}{Y_0}.
\]

Por eso, cuando el resultado está en logaritmo, el coeficiente multiplicado por 100 es aproximadamente un cambio **porcentual**. En el modelo \(\ln Y=\beta_0+\beta_1X+u\),

\[
\%\Delta Y\approx100\,\beta_1\,\Delta X,
\qquad
\%\Delta Y\ \text{exacto}=100\left(e^{\beta_1\Delta X}-1\right).
\] Cada mes adicional de búsqueda se asocia con un ingreso cerca de 1,1% menor.

La aproximación funciona bien cuando el coeficiente es pequeño. El cambio exacto es \(e^{\beta}-1\). Para un mes, \(e^{-0{,}0112}-1=-1{,}11\%\), casi igual. Para doce meses, la aproximación da \(-13{,}4\%\) y el valor exacto \(e^{-0{,}134}-1=-12{,}5\%\). Ya se nota la diferencia. Una precisión más. Estos porcentajes describen el ingreso típico de cada grupo (lo que en estadística se llama media geométrica), no exactamente el promedio de pesos. Para cambios pequeños la diferencia rara vez importa.

| Resultado | Regresor | Cómo se lee \(\beta\) |
|---|---|---|
| \(Y\) | \(X\) | X sube 1 unidad, Y cambia \(\beta\) unidades |
| \(\ln Y\) | \(X\) | X sube 1 unidad, Y cambia cerca de \(100\beta\)% |
| \(Y\) | \(\ln X\) | X sube 1%, Y cambia cerca de \(\beta/100\) unidades |
| \(\ln Y\) | \(\ln X\) | X sube 1%, Y cambia cerca de \(\beta\)% (elasticidad) |

Ojo con la muestra. Esta regresión solo incluye a quienes trabajan, porque el ingreso laboral solo existe para ellos. Si llevar más meses buscando cambia quién consigue trabajo, los ocupados con muchos meses y los ocupados con pocos meses no son grupos comparables. Esto se llama **selección de la muestra**. Es distinto de perder personas en la encuesta (atrición) y de controlar por una variable que el programa cambió (malos controles), aunque los tres aparecerán juntos en la unidad del sorteo.

## Interacciones {-}

¿La diferencia de empleo entre mujeres y hombres es la misma con y sin hijos pequeños? Para responder se agrega una interacción, el producto de las dos dummies.

```
------------------------------------------------------------------------------
      empleo | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
     1.mujer |  -.0000489   .0484855    -0.00   0.999     -.095272    .0951743
    1.hijos5 |  -.0199242   .0632606    -0.31   0.753     -.144165    .1043166
             |
mujer#hijos5 |
        1 1  |  -.1668218   .0855105    -1.95   0.052    -.3347602    .0011167
             |
       _cons |   .4244186   .0369409    11.49   0.000     .3518683    .4969689
------------------------------------------------------------------------------

Promedio de empleo
        |    hijos5
mujer   |      0       1
--------+---------------
  0     |  0.424   0.404
  1     |  0.424   0.238
```

El modelo es

\[
Y_i=\beta_0+\beta_1\,\text{mujer}_i+\beta_2\,\text{hijos5}_i+\beta_3\,(\text{mujer}_i\times\text{hijos5}_i)+u_i .
\]

Con dos dummies y su interacción hay cuatro grupos y cuatro coeficientes. Cada coeficiente sale de la tabla de promedios.

| Grupo | Predicción | Promedio |
|---|---|---|
| Hombre sin hijos pequeños | \(\beta_0=0{,}424\) | 0,424 |
| Mujer sin hijos pequeños | \(\beta_0+\beta_{\text{mujer}}=0{,}424-0{,}000\) | 0,424 |
| Hombre con hijos pequeños | \(\beta_0+\beta_{\text{hijos5}}=0{,}424-0{,}020\) | 0,404 |
| Mujer con hijos pequeños | \(\beta_0+\beta_{\text{mujer}}+\beta_{\text{hijos5}}+\beta_{\text{int}}\) | 0,238 |

**Cómo se lee cada coeficiente.**

- `mujer` es la diferencia entre mujeres y hombres **sin** hijos pequeños. Es prácticamente cero.
- `hijos5` es la diferencia entre hombres con y sin hijos pequeños, 2 puntos menos.
- La interacción es cuánto **más grande** es la diferencia entre mujeres y hombres cuando hay hijos pequeños. Entre quienes tienen hijos pequeños, las mujeres tienen \(23{,}8-40{,}4=-16{,}7\) puntos menos de empleo. Entre quienes no tienen, la diferencia es cero. La interacción es la resta de esas dos diferencias, \(-16{,}7\) puntos.

En fórmula, la interacción es una diferencia de diferencias,

\[
\beta_3=\big(E[Y\mid 1,1]-E[Y\mid 0,1]\big)-\big(E[Y\mid 1,0]-E[Y\mid 0,0]\big),
\]

donde el primer número es `mujer` y el segundo `hijos5`. Esta misma resta reaparecerá en la unidad de diferencias en diferencias.

Un error común es leer el coeficiente de `mujer` como «la diferencia entre mujeres y hombres». Con una interacción en el modelo, ese coeficiente es la diferencia solo para el grupo base de la otra variable.

## Lo que una regresión no dice {-}

Todas las frases de este capítulo dicen «se asocia». Ninguna dice «causa» ni «efecto». La regresión de empleo contra `mujer` y `hijos5` no dice qué le pasaría al empleo de una mujer si tuviera o no tuviera un hijo. Compara mujeres que tienen hijos pequeños con mujeres que no, y esos grupos pueden diferir en muchas otras cosas.

Cuándo un coeficiente se puede leer como efecto es la pregunta del resto del curso. El capítulo de supuestos dice qué tiene que cumplirse. El capítulo de resultados potenciales dice qué efecto, y para quién.

## Ejercicios {-}

Use solo las salidas de este capítulo. Cada numeral pide una cosa.

1. ¿Con cuántas horas semanales menos se asocian 6 meses adicionales de búsqueda?
2. ¿Cuál es la probabilidad de empleo predicha para alguien con 12 meses de búsqueda?
3. El coeficiente de `meses` en la regresión de empleo, expresado en puntos porcentuales, ¿cuánto es como cambio porcentual frente a la tasa promedio de 39%?
4. Un informe dice «las mujeres tienen 4,9% menos empleo que los hombres». Corrija la frase.
5. ¿Cuántos puntos porcentuales de empleo tiene la ciudad B por encima de la ciudad C?
6. Si la base fuera la ciudad C, ¿cuánto sería la constante?
7. Con la regresión del logaritmo del ingreso, ¿qué cambio porcentual aproximado se asocia a 10 meses más de búsqueda? ¿Cuál es el cambio exacto?
8. Con los coeficientes de la regresión con interacción, calcule la diferencia de empleo entre mujeres con hijos pequeños y mujeres sin hijos pequeños. Ese número no aparece como un coeficiente.
9. Un informe dice «cada mes de búsqueda reduce la jornada de quienes trabajan en 0,47 horas». Diga qué está mal en la frase, usando la definición de `horas`.
10. En la regresión con varios regresores, ¿cuánto es la probabilidad de empleo predicha para una mujer de la ciudad C con 10 meses de búsqueda?
11. Suponga que el programa de empleo se hubiera asignado por sorteo entre los inscritos y que la regresión de `empleo` contra una dummy de haber ganado el sorteo diera 0,05. ¿Por qué ese coeficiente sí se puede leer como el efecto de ganar el sorteo y el de la interacción no se puede leer como el efecto de tener hijos? Dos líneas.
