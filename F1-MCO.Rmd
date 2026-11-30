# La regresión simple y cómo se encuentra MCO {#mco-simple}

*Fundamentos · Sesión 1*

## Objetivos y lecturas {-}

Al terminar esta clase usted sabe de dónde sale

\[
\hat\beta_1=\frac{\sum_{i=1}^{n}(x_i-\bar x)(y_i-\bar y)}{\sum_{i=1}^{n}(x_i-\bar x)^2},
\]

la calcula a mano con cinco datos y lee una pendiente con sus cuatro piezas. Todo se hace con sumatorias. Las matrices llegan en la sesión 3.

::: {.boxinfo}
**Lecturas**

- Wooldridge, *Introducción a la econometría*, capítulo 2 (secciones 2.1 a 2.3).
- [Cunningham — capítulo 2: Probability and Regression Review](https://mixtape.scunning.com/02-probability_and_regression)
:::

::: {.boxnote}
**Antes de la primera clase.** Resuelva la [prueba de entrada](prueba-de-entrada.html) el día anterior. No tiene nota.

**Cómo es esta sesión.** Presentación del curso (10 min) y este capítulo en clase. Usted no necesita leer antes. El capítulo queda para repasar después.
:::

## La pregunta y el modelo {-}

Tenemos personas inscritas en un programa de empleo. \(x_i\) son los meses que la persona \(i\) llevaba buscando trabajo y \(y_i\) sus horas trabajadas por semana un año después. Queremos saber cómo cambian, en promedio, las horas cuando los meses son mayores. Es decir, queremos \(E[y\mid x]\).

Proponemos una recta con un error.

\[
y_i=\beta_0+\beta_1x_i+u_i
\]

\(u_i\) es todo lo demás que afecta las horas de la persona \(i\) y que no está en \(x\). Lo que no se ve está ahí.

::: {.boxkey}
**El supuesto que hace útil el modelo**

\[
E[u\mid x]=0
\]

En palabras, el promedio de «todo lo demás» es el mismo para cualquier valor de \(x\). Si se cumple, tomando valor esperado condicional a ambos lados,

\[
E[y\mid x]=\beta_0+\beta_1x+\underbrace{E[u\mid x]}_{=0}=\beta_0+\beta_1x
\]

y la recta es el promedio condicional. Este supuesto es el más importante del curso. Todo lo que viene después, del sorteo a la regresión discontinua, es una manera de hacerlo creíble. Los demás supuestos, y qué pasa cuando fallan, se ven en la sesión 4.
:::

## Cómo se encuentra la recta. Mínimos cuadrados {-}

Para cualquier recta candidata \(b_0+b_1x\), el residuo de la persona \(i\) es \(y_i-b_0-b_1x_i\). Mínimos cuadrados ordinarios (MCO) escoge la recta que hace más pequeña la suma de los residuos al cuadrado.

\[
\min_{b_0,\,b_1}\ \sum_{i=1}^{n}\left(y_i-b_0-b_1x_i\right)^2
\]

### Condiciones de primer orden {-}

Derivamos respecto a cada parámetro e igualamos a cero.

\[
\frac{\partial}{\partial b_0}:\quad -2\sum_{i=1}^{n}\left(y_i-\hat\beta_0-\hat\beta_1x_i\right)=0 \qquad (1)
\]

\[
\frac{\partial}{\partial b_1}:\quad -2\sum_{i=1}^{n}x_i\left(y_i-\hat\beta_0-\hat\beta_1x_i\right)=0 \qquad (2)
\]

### La constante {-}

Divida (1) entre \(-2n\).

\[
\bar y-\hat\beta_0-\hat\beta_1\bar x=0
\quad\Longrightarrow\quad
\hat\beta_0=\bar y-\hat\beta_1\bar x
\]

La recta de MCO pasa siempre por el punto de promedios \((\bar x,\bar y)\).

### La pendiente {-}

Reemplace \(\hat\beta_0\) en (2).

\[
\sum_{i=1}^{n}x_i\left[(y_i-\bar y)-\hat\beta_1(x_i-\bar x)\right]=0
\]

Como \(\sum(y_i-\bar y)=0\) y \(\sum(x_i-\bar x)=0\), se puede cambiar \(x_i\) por \((x_i-\bar x)\) delante del corchete sin alterar la suma.

\[
\sum_{i=1}^{n}(x_i-\bar x)(y_i-\bar y)=\hat\beta_1\sum_{i=1}^{n}(x_i-\bar x)^2
\quad\Longrightarrow\quad
\hat\beta_1=\frac{\sum(x_i-\bar x)(y_i-\bar y)}{\sum(x_i-\bar x)^2}
\]

::: {.boxwarning}
**Qué dice la fórmula.** El signo de \(\hat\beta_1\) es el de la covarianza. Si quienes tienen más meses que el promedio suelen tener menos horas que el promedio, la pendiente es negativa. El denominador exige que \(x\) varíe. Si todos tuvieran los mismos meses, \(\sum(x_i-\bar x)^2=0\) y no hay pendiente que estimar.
:::

## A mano con cinco personas {-}

| \(i\) | \(x_i\) | \(y_i\) | \(x_i-\bar x\) | \(y_i-\bar y\) | \((x_i-\bar x)(y_i-\bar y)\) | \((x_i-\bar x)^2\) | \(\hat u_i\) |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 2 | 30 | −4 | 8 | −32 | 16 | −1,2 |
| 2 | 4 | 28 | −2 | 6 | −12 | 4 | 1,4 |
| 3 | 6 | 20 | 0 | −2 | 0 | 0 | −2,0 |
| 4 | 8 | 22 | 2 | 0 | 0 | 4 | 4,6 |
| 5 | 10 | 10 | 4 | −12 | −48 | 16 | −2,8 |
| **Suma** | **30** | **110** | **0** | **0** | **−92** | **40** | **0** |

\(\bar x=6\) y \(\bar y=22\). Entonces \(\hat\beta_1=-92/40=-2{,}3\) y \(\hat\beta_0=22-(-2{,}3)(6)=35{,}8\).

\[
\hat y_i=35{,}8-2{,}3\,x_i
\]

Cada mes adicional de búsqueda se asocia, en promedio, con 2,3 horas semanales menos.

::: {.boxvideo}
**Pruébelo usted.** Arrastre los cinco puntos y mire cómo cambian la tabla y la recta. Después mueva su propia recta (la punteada) e intente que la suma de residuos al cuadrado sea menor que la de MCO.
:::

```{=html}
<iframe class="artefacto" src="artefactos/s1-mco.html" title="MCO a mano" loading="lazy" style="width:100%;height:760px;border:0"></iframe>
<p style="font-size:.85em;margin-top:4px"><a href="artefactos/s1-mco.html" target="_blank">Abrir el artefacto en pantalla completa</a></p>
<script>
addEventListener("message", e => {
  if (!e.data || !e.data.alto) return;
  document.querySelectorAll("iframe.artefacto").forEach(f => {
    if (f.contentWindow === e.source) f.style.height = (e.data.alto + 4) + "px";
  });
});
</script>
```

### Dos propiedades que salen solas de las condiciones de primer orden {-}

- La ecuación (1) dice que \(\sum\hat u_i=0\). Los residuos suman cero (última columna de la tabla).
- La ecuación (2) dice que \(\sum x_i\hat u_i=0\). Los residuos no están correlacionados con \(x\) *por construcción*. Compruébelo: \(2(-1{,}2)+4(1{,}4)+6(-2)+8(4{,}6)+10(-2{,}8)=0\).

::: {.boxwarning}
**Ojo con esto, que vuelve todo el semestre.** Que los *residuos* \(\hat u\) no estén correlacionados con \(x\) es una propiedad algebraica de MCO. Se cumple siempre. Que los *errores* \(u\) no estén relacionados con \(x\) es el supuesto \(E[u\mid x]=0\). Puede fallar, y los datos no lo pueden comprobar. Un consultor que «verifica» la exogeneidad mirando los residuos está mirando algo que MCO fabricó.
:::

## Cuánto explica la recta. El \(R^2\) {-}

La variación total de \(y\) se parte en lo que explica la recta y lo que queda en los residuos.

\[
\underbrace{\sum_{i=1}^{n}(y_i-\bar y)^2}_{SCT}=\underbrace{\sum_{i=1}^{n}(\hat y_i-\bar y)^2}_{SCE}+\underbrace{\sum_{i=1}^{n}\hat u_i^2}_{SCR}
\qquad
R^2=\frac{SCE}{SCT}=1-\frac{SCR}{SCT}
\]

En el ejemplo, \(SCT=248\), \(SCR=36{,}4\) y \(SCE=\hat\beta_1^2\sum(x_i-\bar x)^2=5{,}29\times40=211{,}6\). Entonces \(R^2=211{,}6/248\approx0{,}85\).

El \(R^2\) mide qué tan cerca quedan los puntos de la recta. No dice si \(\hat\beta_1\) es un efecto, ni si está estimado con precisión, ni si es grande en la práctica. Con datos de personas suele ser bajo, y eso no invalida nada.

## Leer la salida de Stata {-}

Ahora con las 600 personas inscritas de la base del curso (`dofile/F1_leer_regresion/`).

```
. reg horas meses

------------------------------------------------------------------------------
       horas | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
       meses |  -.4695888   .1224054    -3.84   0.000    -.7099854   -.2291921
       _cons |   21.66516   1.735554    12.48   0.000     18.25664    25.07369
------------------------------------------------------------------------------
Number of obs = 600     R-squared = 0.0240
```

Antes de leer la explicación, escriba la frase de la pendiente con sus cuatro piezas.

1. **Cuánto cambia \(x\).** Un mes.
2. **Cuánto cambia \(y\).** 0,47 horas menos.
3. **En qué unidades.** Horas por semana, en promedio entre todos los inscritos, incluidos los que trabajan cero horas.
4. **«Se asocia, en promedio».** No «causa».

La constante es la predicción con cero meses. Nadie tiene cero meses en la base, así que aquí no tiene lectura útil.

El `R-squared` es el \(R^2\) de la sección anterior. Aquí es 0,024. Los meses explican muy poco de la variación en horas, y eso no hace que la pendiente sea incorrecta.

Las columnas `Std. err.`, `t`, `P>|t|` y el intervalo de confianza se estudian en la sesión 5, la de errores estándar.

## Ejercicio en clase {-}

::: {.boxejercicio}
**En parejas, 10 minutos.** Con los datos \(x=(1,3,5)\) y \(y=(10,6,8)\):

1. Calcule \(\hat\beta_1\) y \(\hat\beta_0\).
2. Calcule los residuos y compruebe que suman cero y que \(\sum x_i\hat u_i=0\).
3. Escriba la frase de la pendiente con sus cuatro piezas, suponiendo que \(x\) son meses y \(y\) horas.

Las respuestas numéricas se ingresan en la app de clase.
:::

## Lo esencial {-}

::: {.boxsuccess}
- MCO escoge la recta que minimiza la suma de residuos al cuadrado. De ahí salen \(\hat\beta_1=\sum(x_i-\bar x)(y_i-\bar y)/\sum(x_i-\bar x)^2\) y \(\hat\beta_0=\bar y-\hat\beta_1\bar x\).
- La recta pasa por \((\bar x,\bar y)\). Los residuos suman cero y no están correlacionados con \(x\), siempre, por construcción.
- \(E[u\mid x]=0\) es un supuesto sobre los errores, no sobre los residuos. Los datos no lo pueden comprobar. Todo el curso trata de cómo hacerlo creíble.
- Una pendiente se lee con cuatro piezas: cuánto cambia \(x\), cuánto cambia \(y\), en qué unidades y «se asocia, en promedio».
- El \(R^2\) mide ajuste, no causalidad ni precisión.
:::

::: {.boxnote}
**Para la sesión 2.** Si \(x\) es una dummy (vale 0 o 1), la misma fórmula de \(\hat\beta_1\) da exactamente la diferencia de promedios entre los dos grupos. Lo demostramos al empezar la próxima clase. Es la razón por la que una regresión contra una dummy de tratamiento es una comparación de grupos.
:::
