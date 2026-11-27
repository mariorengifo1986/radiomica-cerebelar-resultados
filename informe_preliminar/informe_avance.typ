// Informe de avance. Compilar desde esta carpeta:
//   typst compile --root .. informe_avance.typ informe_avance.pdf
// Las tablas se leen de resultados/*.csv; al regenerarlas con 11_preliminar.py se actualizan solas.

#import "caracteristicas.typ": carac
#let res = "resultados/"
#let figs = "figuras/"
#let dec(s) = s.replace(".", ",")
#let nb(x) = dec(x).replace(" ", "\u{a0}").replace("–", "\u{2060}–\u{2060}").replace("\u{202f}", "\u{2060}\u{202f}\u{2060}")
#let fu(x) = if x == "adni" { [ADNI] } else if x == "nacc" { [NACC] } else { [BrainLAT] }
#let titulo = "Agrupamiento no supervisado de demencias mediante características radiómicas y redes de similitud cerebelares"

#set document(title: "Informe de avance. " + titulo, author: "Mario Miguel Barbosa Rengifo")
#set page(paper: "a4", margin: 2cm, numbering: "1", header: context {
  if counter(page).get().first() > 1 {
    set text(size: 8pt, style: "italic")
    [Informe de avance — radiómica cerebelosa]
    line(length: 100%, stroke: 0.4pt)
  }
})
#set text(font: "New Computer Modern", size: 11pt, lang: "es")
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show link: set text(fill: rgb("#123a8c"))
#show ref: set text(fill: rgb("#123a8c"))
#show figure.where(kind: table): set block(breakable: false)
#show figure.where(kind: table): set text(size: 9pt)
#show figure.where(kind: table): set figure(supplement: [Cuadro])
#show figure.where(kind: table): set figure.caption(position: top)
#set table(inset: (x: 5pt, y: 4pt), stroke: (x, y) => if y == 0 { (bottom: 0.6pt) } else { none }, fill: (x, y) => if y == 0 { luma(240) } else { none })
#show table: set par(justify: false)
#show table: it => block(width: 100%, stroke: (top: 0.9pt, bottom: 0.9pt), it)
#show figure.caption: set text(size: 9pt)
#show figure.caption: set align(left)
#show figure.caption: set par(justify: true)
#show heading.where(level: 1): it => { v(0.8em); it; v(0.3em) }

// ---------------- Portada ----------------
#set page(numbering: none)
#[
#set par(justify: false)
#set text(hyphenate: false)
#align(center)[
  #image("/protocolo_publico/logo-univalle.pdf", width: 4.5cm)
  #v(1em)
  #text(size: 12pt)[
    UNIVERSIDAD DEL VALLE \
    FACULTAD DE INGENIERÍA \
    ESCUELA DE INGENIERÍA DE SISTEMAS Y COMPUTACIÓN \
    MAESTRÍA EN INGENIERÍA CON ÉNFASIS EN SISTEMAS Y COMPUTACIÓN
  ]
  #v(2.5em)
  #text(size: 17pt, weight: "bold")[
    AGRUPAMIENTO NO SUPERVISADO DE DEMENCIAS \
    MEDIANTE CARACTERÍSTICAS RADIÓMICAS \
    Y REDES DE SIMILITUD CEREBELARES
  ]
  #v(0.6em)
  #text(size: 13pt, weight: "bold")[INFORME DE AVANCE]
  #v(2.5em)
  #text(size: 12pt)[MARIO MIGUEL BARBOSA RENGIFO]
  #v(2em)
  Trabajo de Grado para Maestría en Ingeniería \
  con Énfasis en Sistemas y Computación \
  #strong[Modalidad Investigativa]
  #v(2em)
  Cali, 26 de noviembre de 2026
]
]
#pagebreak()
#set page(numbering: "1")
#counter(page).update(1)

// ---------------- Resumen ----------------
#heading(numbering: none)[Resumen]

Este informe presenta el avance del protocolo con cohortes públicas de neuroimagen (NACC, BrainLAT y ADNI). El objetivo general es evaluar si las alteraciones cerebelosas en la resonancia magnética cerebral permiten distinguir entre tipos de demencia, mediante la concordancia entre el diagnóstico clínico y los grupos de pacientes formados con características radiómicas del cerebelo.

Se segmentó el cerebelo en 1.687 de las 1.702 imágenes T1 (NACC 761, BrainLAT 525, ADNI 416) y se extrajeron 107 características radiómicas con PyRadiomics. El análisis incluye 1.650 pacientes con diagnóstico y edad. Las características permiten reconocer la fuente de la imagen (AUC macro, área bajo la curva promedio: 0,848) y, dentro de NACC, el centro (0,940), por lo que las comparaciones se ajustaron por centro. Con ese ajuste, las siete características de entropía son menores en los pacientes de casi todos los grupos.

El agrupamiento de 844 pacientes con demencia casi no coincide con el diagnóstico (índice de Rand ajustado 0,001 con k = 2; kappa 0,075 con k = 5). Con estos datos no hay evidencia de una concordancia superior al azar. El resultado es preliminar: la selección de características por estabilidad entre segmentadores y las redes de similitud todavía no se aplicaron.

// ---------------- 1 ----------------
= Objetivos

*Objetivo general.* Evaluar si las características radiómicas del cerebelo, extraídas de la resonancia magnética cerebral, permiten distinguir entre tipos de demencia, mediante la concordancia entre el diagnóstico clínico y los grupos de pacientes formados con esas características.

*Objetivos específicos.*
+ Describir a los pacientes en sus características sociodemográficas, clínicas, cognitivas, de severidad e imagenológicas.
+ Extraer las características radiómicas cerebelares de la resonancia magnética y seleccionar las que representan cambios estructurales estables, es decir, las que coinciden entre dos segmentadores automáticos.
+ Agrupar a los pacientes con esas características, sin usar el diagnóstico.
+ Estimar la concordancia entre los grupos obtenidos y los diagnósticos clínicos establecidos.

*Pregunta de investigación.* ¿Permiten las alteraciones cerebelosas en la resonancia magnética hacer diagnóstico diferencial entre tipos de demencia? En términos operativos: en participantes de cohortes públicas con enfermedad de Alzheimer, demencia vascular, demencia con cuerpos de Lewy, demencia frontotemporal o parálisis supranuclear progresiva, ¿los grupos que se forman con características radiómicas cerebelares, sin usar el diagnóstico, concuerdan con el diagnóstico clínico? La hipótesis nula es que los grupos (G) y el diagnóstico (D) son independientes ($kappa = 0$); la alterna, que concuerdan más de lo esperado por azar ($kappa > 0$, prueba unilateral, $alpha = 0,05$), con relevancia clínica si $kappa gt.eq 0,60$.

El análisis usa datos de acceso público o con acuerdo de uso (NACC, BrainLAT y ADNI). Los datos por paciente no se incluyen, solo tablas agregadas y figuras.


// ---------------- 2 ----------------
= Métodos

La muestra tiene 1.702 imágenes T1, una por paciente: 761 de NACC, 525 de BrainLAT y 416 de ADNI. Los diagnósticos se armonizaron a siete etiquetas: cognición normal (NC), deterioro cognitivo leve (MCI), enfermedad de Alzheimer (AD), demencia frontotemporal (FTD), demencia con cuerpos de Lewy (LBD), demencia vascular (VaD) y parálisis supranuclear progresiva (PSP).

Cada imagen se corrigió con N4, se extrajo el cerebro con HD-BET, se remuestreó a 1 mm y se segmentó el cerebelo con CerebNet @faber2022cerebnet. De la máscara se extrajeron 107 características de forma, primer orden y textura con PyRadiomics @vanGriethuysen2017pyradiomics. El cálculo con MIRP @zwanenburg2020ibsi solo se obtuvo para 64 pacientes, así que todos los resultados provienen de PyRadiomics.

Como control de calidad se usó el volumen del cerebelo (`MeshVolume`). Se excluyó toda imagen con menos de 50 mL, porque un cerebelo adulto mide entre 100 y 150 mL. Se marcaron como atípicos los volúmenes a más de cuatro desviaciones absolutas medianas de la mediana de su fuente. La diferencia de volumen de cada grupo frente a los controles se estimó con una regresión lineal con edad y sexo.

Las características se transformaron con Yeo-Johnson. El análisis es exploratorio y tiene cuatro partes:

- *Efecto de la fuente.* Una regresión logística regularizada ($C = 0,05$), con validación cruzada de cinco pliegues, reconoce la fuente de cada imagen a partir de las características. Se reporta el área bajo la curva (AUC) macro, y dentro de NACC la del centro (centros con al menos 10 controles).
- *Diferencias frente a controles.* Dentro de cada fuente, para cada grupo con al menos ocho pacientes, se regresaron edad y sexo y se compararon los residuos con la prueba t de Welch. Se informan las características con p < 0,05, con FDR < 0,05 (Benjamini-Hochberg) y con Bonferroni, y el mayor d de Cohen. Se repitió con el centro como covariable. Entran 106 de las 107 características.
- *Modelo normativo.* En cada fuente con al menos 30 controles (NACC 381, BrainLAT 147, ADNI 139) se ajustó cada característica con edad, edad al cuadrado y sexo, y se calculó la desviación z de cada paciente.
- *Agrupamiento.* Con las desviaciones z de los pacientes con demencia se aplicó análisis de componentes principales (95 % de la varianza), estadístico de Hopkins, k-medias y Ward con k de 2 a 6. La concordancia con el diagnóstico se midió con el índice de Rand ajustado (ARI), la información mutua normalizada (NMI) y el kappa de Cohen, y la significancia del ARI con 300 permutaciones.

Diferencias con el protocolo: un solo segmentador (CerebNet), sin ACAPULCO ni selección por CCI $gt.eq$ 0,75, por lo que el objetivo específico 2 está incompleto; modelo normativo lineal en lugar de GAMLSS; agrupamiento sobre las desviaciones normativas, sin redes de similitud; y ADNI entre las fuentes.


// ---------------- 3 ----------------
= Resultados

== Objetivo específico 1. Descripción de los pacientes

El cerebelo se segmentó en 1.687 de las 1.702 imágenes; 1.673 tienen sus 107 características radiómicas en las tablas.

=== Estado del procesamiento

De las 1.702 imágenes, 1.687 se procesaron con éxito y 15 no (@estado).

#figure(
  table(
    columns: (1.4fr, 1fr, 1fr, 1fr),
    align: (left,) + (right,) * 3,
    table.header([*Fuente*], [*Imágenes*], [*Procesadas*], [*Con fallo*]),
    [NACC], [761], [756], [5],
    [BrainLAT], [525], [515], [10],
    [ADNI], [416], [416], [0],
    [*Total*], [*1.702*], [*1.687*], [*15*],
  ),
  caption: [Estado del procesamiento por fuente al 26 de noviembre. Con fallo: imágenes sin ninguna segmentación exitosa.],
) <estado>

Las 15 imágenes con fallo son 10 de BrainLAT y 5 de NACC.

=== Control de calidad de la segmentación

Como no hay segmentaciones manuales de referencia, la calidad se evaluó con el volumen del cerebelo, que se calculó con la malla de la máscara de CerebNet. Un cerebelo adulto mide cerca de 100 a 150 mL. Tres imágenes de NACC quedaron por debajo de 50 mL: dos de 0,1 y 0,2 mL (ambas de pacientes con Alzheimer) y una de 39,5 mL (demencia con cuerpos de Lewy). El proceso las había marcado como correctas. Se excluyeron del análisis y se cuentan como fallos de segmentación, lo que sube a 18 los fallos del procesamiento. Con ese criterio se descartaron 3 de 756 imágenes de NACC (0,4 %) y ninguna de BrainLAT ni de ADNI.

La @fig_seg muestra, como ejemplo, la máscara de CerebNet sobre una T1 del conjunto abierto IXI. La imagen no pertenece a la muestra del estudio; ilustra la región (el cerebelo completo) a la que corresponden el volumen y las características radiómicas.

#figure(
  image(figs + "fig_segmentacion.png", width: 100%),
  caption: [Ejemplo de segmentación del cerebelo: cortes axial, coronal y sagital de una T1 del conjunto IXI (IXI041-Guys-0706, #link("https://brain-development.org/ixi-dataset/")[brain-development.org/ixi-dataset], licencia CC BY-SA 3.0) con la máscara de CerebNet en rojo. La imagen se remuestreó al espacio de la máscara. El volumen del cerebelo segmentado es 136,0 mL.],
) <fig_seg>

En las 1.650 imágenes analizadas, el volumen mínimo fue 55,5 mL en NACC, 60,5 mL en BrainLAT y 57,2 mL en ADNI, y el máximo 163,5, 167,1 y 150,7 mL (@t8). Dos imágenes de NACC, dos de BrainLAT y una de ADNI se desvían más de cuatro desviaciones absolutas medianas de la mediana de su fuente. En los controles, el volumen disminuye con la edad (correlación de Spearman −0,27 en NACC, −0,16 en BrainLAT y −0,31 en ADNI), en la dirección esperada.

#let t8 = csv(res + "t8_control_calidad.csv").slice(1)
#figure(
  table(
    columns: (1.3fr, 0.7fr, 1.2fr, 1fr, 1fr, 1fr, 1.1fr),
    align: (left,) + (right,) * 6,
    table.header([*Fuente*], [*n*], [*Excluidas, < 50 mL*], [*Mínimo (mL)*], [*Máximo (mL)*], [*Atípicos*], [*ρ con la edad (NC)*]),
    ..t8.map(r => (
      fu(r.at(0)),
      r.at(1), r.at(2), dec(r.at(3)), dec(r.at(4)), r.at(5), if r.at(6) == "" { [—] } else { dec(r.at(6)) },
    )).flatten(),
  ),
  caption: [Control de calidad del volumen del cerebelo. n: imágenes analizadas tras la exclusión. Atípicos: volumen a más de 4 desviaciones absolutas medianas (escaladas) de la mediana de su fuente. ρ: correlación de Spearman entre edad y volumen en los controles.],
) <t8>

=== Volumen del cerebelo por diagnóstico

El volumen mediano en los controles es 115,4 mL en NACC, 113,8 mL en BrainLAT y 113,2 mL en ADNI (@t6). Las medianas de los grupos con demencia son parecidas a las de los controles, salvo en el Alzheimer de BrainLAT (109,5 mL) y en PSP, que tiene la menor (98,7 mL, n = 8).

#let t6 = csv(res + "t6_volumen_cerebelo.csv").slice(1)
#figure(
  table(
    columns: (1.3fr, 1fr, 0.7fr, 2fr),
    align: (left, left, right, right),
    table.header([*Fuente*], [*Diagnóstico*], [*n*], [*Mediana (Q1 a Q3), mL*]),
    ..t6.map(r => (
      fu(r.at(0)),
      r.at(1), r.at(2), [#dec(r.at(3)) (#dec(r.at(4)) a #dec(r.at(5)))],
    )).flatten(),
  ),
  caption: [Volumen del cerebelo por fuente y diagnóstico, tras excluir las segmentaciones fallidas.],
) <t6>

El volumen del cerebelo disminuye con la edad en los controles (@fig_vol_edad). Al comparar cada grupo con los controles de su fuente, con edad y sexo en el modelo (@t7, @fig_vol y @fig_vol_aj), la demencia con cuerpos de Lewy en NACC tiene −3,5 mL (IC95 % −6,0 a −0,9; p = 0,008) y el Alzheimer en BrainLAT −3,2 mL (−5,7 a −0,7; p = 0,013). El Alzheimer de ADNI (−2,7 mL, p = 0,054), la demencia frontotemporal de BrainLAT (−3,0 mL, p = 0,065) y el Alzheimer de NACC (−2,0 mL, p = 0,116) tienen diferencias en la misma dirección con p ≥ 0,05. La demencia frontotemporal (−1,3 mL, p = 0,420) y la vascular (+1,1 mL, p = 0,550) de NACC y el deterioro cognitivo leve de ADNI (+0,9 mL, p = 0,534) tienen p ≥ 0,05. Los ocho pacientes con PSP tienen 15,8 mL menos (−24,1 a −7,6; p < 0,001). No se corrigió por comparaciones múltiples ni por centro en este análisis.

#let t7 = csv(res + "t7_volumen_vs_nc.csv").slice(1)
#let pf(x) = { let v = float(x); if v < 0.001 { [< 0,001] } else { [#dec(str(calc.round(v, digits: 3)))] } }
#figure(
  table(
    columns: (1.2fr, 0.9fr, 0.7fr, 0.9fr, 1.1fr, 2fr, 0.8fr),
    align: (left, left) + (right,) * 5,
    table.header([*Fuente*], [*Grupo*], [*n NC*], [*n grupo*], [*Diferencia (mL)*], [*IC95 %*], [*p*]),
    ..t7.map(r => (
      fu(r.at(0)),
      r.at(1), r.at(2), r.at(3), dec(r.at(4)), [#dec(r.at(5)) a #dec(r.at(6))], pf(r.at(7)),
    )).flatten(),
  ),
  caption: [Diferencia de volumen del cerebelo de cada grupo frente a los controles de su fuente (regresión lineal con edad y sexo).],
) <t7>

#figure(
  image(figs + "fig_volumen_diagnostico.png", width: 100%),
  caption: [Volumen del cerebelo por diagnóstico en cada fuente. Cada punto es un paciente; la caja muestra la mediana y el rango intercuartílico, y la forma externa la distribución. El subtítulo de cada panel presenta la prueba F de Welch entre diagnósticos, el tamaño del efecto (ω² parcial) con su intervalo de confianza del 95 % y el número de pacientes.],
) <fig_vol>

#figure(
  image(figs + "fig_volumen_ajustado.png", width: 100%),
  caption: [Diferencia de volumen del cerebelo de cada diagnóstico frente a los controles de su fuente, ajustada por edad y sexo (regresión lineal). El punto es la estimación, la barra su intervalo de confianza del 95 % y la línea punteada marca la ausencia de diferencia. Cada recuadro presenta el coeficiente, el estadístico t con sus grados de libertad y el valor de p.],
) <fig_vol_aj>

#figure(
  image(figs + "fig_volumen_edad_controles.png", width: 100%),
  caption: [Volumen del cerebelo según la edad en los controles de cada fuente. La línea es el ajuste lineal; el subtítulo presenta la correlación de Spearman con su intervalo de confianza del 95 %.],
) <fig_vol_edad>

=== Muestra analizada de las características

El análisis de las características usa las tablas de PyRadiomics de las imágenes procesadas. Hay 1.673 pacientes con características radiómicas; los 69 pacientes repetidos se eliminaron por identificador, y se excluyeron las tres segmentaciones fallidas y 20 pacientes de BrainLAT sin edad registrada. Quedan 1.650 pacientes con diagnóstico y edad (@t1 y @fig1): 753 de NACC, 481 de BrainLAT y 416 de ADNI (138 con Alzheimer, 139 con deterioro cognitivo leve y 139 controles).

#let t1 = csv(res + "t1b_descripcion_completa.csv").slice(1)
#figure(
  table(
    columns: (1.1fr, 0.8fr, 0.6fr, 1.2fr, 1.5fr, 2.4fr, 0.9fr),
    align: (left, left, right, right, right, right, right),
    table.header([*Fuente*], [*Dx*], [*n*], [*Edad, años*], [*Mujeres, n (%)*], [*Volumen, mL*], [*Centros*]),
    ..t1.map(r => (
      if r.at(1) == "Total" { strong(fu(r.at(0))) } else { [] },
      if r.at(1) == "Total" { strong[Total] } else { r.at(1) },
      r.at(2), nb(r.at(3)), nb(r.at(4)), nb(r.at(5)), r.at(6),
    )).flatten(),
  ),
  caption: [Características de los 1.650 pacientes analizados, por fuente y diagnóstico. Edad: media (desviación estándar); volumen del cerebelo en mL: mediana (rango intercuartílico). NC: cognición normal; MCI: deterioro cognitivo leve; AD: Alzheimer; FTD: demencia frontotemporal; LBD: cuerpos de Lewy; VaD: vascular; PSP: parálisis supranuclear progresiva. El sexo de BrainLAT no se presenta porque su codificación no está documentada en los archivos.],
) <t1>

Las medias de edad difieren entre grupos: los pacientes con demencia vascular de NACC son los de mayor edad (84,6 años) y los de demencia frontotemporal los de menor (68,9 años en NACC, 64,8 en BrainLAT). La edad se regresa en todas las comparaciones.

#let t17 = csv(res + "t17_poblacion_etiologia.csv").slice(1)
#[
#show figure.where(kind: table): set text(size: 7.5pt, hyphenate: false)
#figure(
  table(
    columns: (2.4fr, 2.3fr, 2.3fr, 2.3fr, 2.3fr, 2.3fr),
    align: (left,) + (right,) * 5,
    table.header([*Variable*], [*AD*], [*VaD*], [*LBD*], [*FTD*], [*PSP*]),
    ..t17.map(r => (r.at(0), ..r.slice(1).map(nb))).flatten(),
  ),
  caption: [Características de los pacientes con demencia por etiología (objetivo específico 1). RIC: rango intercuartílico. \* Sin BrainLAT, cuya codificación del sexo no está documentada.],
) <t17>
]

#figure(
  image(figs + "fig_muestra.png", width: 100%),
  caption: [Pacientes por fuente y diagnóstico en el análisis de las características. Entre paréntesis, media ± desviación estándar de la edad.],
) <fig1>

== Objetivo específico 2. Definición de las características

La selección por estabilidad entre segmentadores no se aplicó todavía. Esta sección describe cómo varían las características con la fuente, el centro y el diagnóstico, que es la base para escoger cuáles conservar.

#let t18 = csv(res + "t18_familias.csv").slice(1)
#figure(
  table(
    columns: (1.6fr, 1fr, 1.4fr, 1.2fr),
    align: (left,) + (right,) * 3,
    table.header([*Familia*], [*Extraídas*], [*Tras estabilidad (CCI $gt.eq$ 0,75)*], [*Definidas*]),
    ..t18.map(r => (if r.at(0) == "Total" { strong[Total] } else { r.at(0) }, r.at(1), [—], [—])).flatten(),
  ),
  caption: [Características radiómicas por familia en cada paso de la evaluación (objetivo específico 2). Región: cerebelo completo. La estabilidad entre CerebNet y ACAPULCO todavía no se evalúa.],
) <t18>

=== Descripción de las características

Se describen las 107 características de PyRadiomics de los 1.650 pacientes y se comparan según la intensidad del campo magnético (1,5 T y 3 T). El campo se tomó del nombre del equipo en ADNI y del código `MRIFIELD` en NACC (1 y 2); BrainLAT no lo registra y 52 pacientes de NACC tienen otro código, por lo que no entran en la comparación. Quedan 505 pacientes con 1,5 T y 612 con 3 T (@t_campo). El @t_total describe cada característica en toda la muestra, el @t_etiologia la describe en cada etiología y el @t_estrato la describe en cada estrato de campo; la comparación usa la prueba U de Mann-Whitney con corrección de Benjamini-Hochberg y la d de Cohen.

#let tcf = csv(res + "t_campo_fuente.csv").slice(1)
#figure(
  table(
    columns: (1.6fr, 1fr, 1fr, 1fr),
    align: (left,) + (right,) * 3,
    table.header([*Fuente*], [*1,5 T*], [*3 T*], [*Sin dato*]),
    ..tcf.map(r => (fu(r.at(0)), r.at(1), r.at(2), r.at(3))).flatten(),
  ),
  caption: [Pacientes analizados según la intensidad del campo magnético y la fuente.],
) <t_campo>

Por etiología (@t_etiologia), 106 de las 107 características difieren entre las cinco etiologías tras la corrección por FDR. Esta comparación mezcla fuentes y equipos, por lo que no se interpreta como efecto del diagnóstico; en la sección siguiente se ajusta por centro. En cuanto al campo magnético, 102 de las 107 características difieren entre 1,5 T y 3 T (@t_fam). El efecto es mayor en las texturas (d máxima 1,49) y en el primer orden (1,19) que en la forma (0,37). La característica con mayor efecto es la probabilidad máxima de la matriz de coocurrencia (GLCM): mediana 0,083 en 1,5 T y 0,058 en 3 T. Este efecto se suma al de la fuente y el centro de la sección siguiente.

#let tfm = csv(res + "t_radiomica_familia_campo.csv").slice(1)
#figure(
  table(
    columns: (1.6fr, 1fr, 1.2fr, 1.5fr, 1.2fr),
    align: (left,) + (right,) * 4,
    table.header([*Familia*], [*n*], [*p < 0,05*], [*FDR < 0,05*], [*d máxima*]),
    ..tfm.map(r => (if r.at(0) == "Total" { strong[Total] } else { r.at(0) }, r.at(1).split(".").at(0), r.at(2).split(".").at(0), r.at(3).split(".").at(0), dec(str(calc.round(float(r.at(4)), digits: 2))))).flatten(),
  ),
  caption: [Características que difieren entre 1,5 T y 3 T, por familia (Mann-Whitney). n: número de características; d máxima: mayor valor absoluto de la d de Cohen.],
) <t_fam>


#let fam(n) = if n.starts-with("shape") { "Forma" } else if n.starts-with("firstorder") { "Primer orden" } else if n.starts-with("glcm") { "Textura: matriz de coocurrencia (GLCM)" } else if n.starts-with("glrlm") { "Textura: matriz de corridas (GLRLM)" } else if n.starts-with("glszm") { "Textura: matriz de zonas (GLSZM)" } else if n.starts-with("gldm") { "Textura: matriz de dependencia (GLDM)" } else { "Textura: diferencia de tonos de gris vecinos (NGTDM)" }
#let nom(k) = carac.at(k).at(0)
#let grupos(filas, ncol) = {
  let out = ()
  let actual = ""
  for r in filas {
    let f = fam(r.at(0))
    if f != actual {
      out.push(table.cell(colspan: ncol, fill: luma(235))[*#f*])
      actual = f
    }
    out.push(r)
  }
  out
}

#let tt = csv(res + "t_radiomica_total.csv").slice(1)
#page(flipped: true)[
#show figure: set block(breakable: true)
#show figure.where(kind: table): set text(size: 8pt, hyphenate: false)
#figure(
  table(
    columns: (3.4fr, 0.6fr, 1.1fr, 1fr, 1.1fr, 1.1fr, 1.1fr, 1.1fr, 1.2fr),
    align: (left,) + (right,) * 8,
    table.header([*Característica*], [*n*], [*Media*], [*DE*], [*Mediana*], [*P25*], [*P75*], [*Mín.*], [*Máx.*]),
    ..grupos(tt, 9).map(r => if type(r) == array { (nom(r.at(0)), r.at(1), ..r.slice(2).map(nb)) } else { (r,) }).flatten(),
  ),
  caption: [Descripción de las 107 características radiómicas del cerebelo en los 1.650 pacientes. Se calcularon con PyRadiomics sobre la imagen T1 normalizada (puntaje z dentro del cerebro) y discretizada con un ancho de intervalo de 0,25. Forma: tamaño y geometría de la ROI (mm, mm² o mm³). Primer orden: distribución de las intensidades, sin considerar su posición. Textura: relación espacial entre vóxeles, a partir de cinco matrices (GLCM, GLRLM, GLSZM, GLDM y NGTDM); sus valores no tienen unidad. DE: desviación estándar; P25 y P75: percentiles 25 y 75. La descripción y la fórmula de cada característica están en el anexo.],
) <t_total>
]

#let tq = csv(res + "t_radiomica_etiologia.csv").slice(1)
#page(flipped: true)[
#show figure: set block(breakable: true)
#show figure.where(kind: table): set text(size: 6.5pt, hyphenate: false)
#figure(
  table(
    columns: (2.4fr, 2.6fr, 2.6fr, 2.6fr, 2.6fr, 2.6fr, 1.2fr, 1.2fr, 0.8fr),
    align: (left,) + (right,) * 8,
    table.header([*Característica*], [*AD* \ (n = 468)], [*VaD* \ (n = 52)], [*LBD* \ (n = 127)], [*FTD* \ (n = 189)], [*PSP* \ (n = 8)], [*p*], [*FDR*], [*ε²*]),
    ..grupos(tq.map(r => (r.at(0), ..r)), 9).map(r => if type(r) == array {
      let v = r.slice(1)
      (nom(r.at(0)),
       ..range(5).map(i => [#nb(v.at(3 + 2 * i)) \ #nb(v.at(4 + 2 * i))]),
       pf(v.at(1)), pf(v.at(13)), dec(str(calc.round(float(v.at(2)), digits: 3))))
    } else { (r,) }).flatten(),
  ),
  caption: [Características radiómicas por etiología (objetivo específico 1). Cada celda tiene la media (DE) y debajo la mediana (RIC); las características y sus unidades son las del @t_total. AD: enfermedad de Alzheimer; VaD: demencia vascular; LBD: demencia con cuerpos de Lewy; FTD: demencia frontotemporal; PSP: parálisis supranuclear progresiva. p: prueba de Kruskal-Wallis entre las cinco etiologías; FDR: p corregido por Benjamini-Hochberg en las 107 características; ε²: tamaño del efecto (H / (n − 1)). Los grupos mezclan fuentes y equipos: VaD, LBD y PSP son solo de NACC, y AD y FTD vienen de varias fuentes, de modo que parte de la diferencia puede deberse a la fuente y al campo magnético.],
) <t_etiologia>
]

#let te = csv(res + "t_radiomica_descriptivo.csv").slice(1)
#let pf(x) = if x == "" { [—] } else { let v = float(x); if v < 0.001 { [<\u{a0}0,001] } else { [#dec(str(calc.round(v, digits: 3)))] } }
#page(flipped: true)[
#show figure: set block(breakable: true)
#show figure.where(kind: table): set text(size: 8pt, hyphenate: false)
#figure(
  table(
    columns: (2.7fr, 2fr, 3fr, 2fr, 3fr, 1fr, 1fr, 0.7fr),
    align: (left,) + (right,) * 7,
    table.header([*Característica*], [*1,5 T, media (DE)*], [*1,5 T, mediana (RIC)*], [*3 T, media (DE)*], [*3 T, mediana (RIC)*], [*p*], [*FDR*], [*d*]),
    ..grupos(te, 8).map(r => if type(r) == array { (nom(r.at(0)), nb(r.at(1)), nb(r.at(2)), nb(r.at(3)), nb(r.at(4)), pf(r.at(5)), pf(r.at(7)), dec(str(calc.round(float(r.at(6)), digits: 2)))) } else { (r,) }).flatten(),
  ),
  caption: [Características radiómicas según la intensidad del campo magnético: 1,5 T (n = 505) y 3 T (n = 612). Las características y sus unidades son las del @t_total. RIC: rango intercuartílico. Se comparan los pacientes de 3 T con los de 1,5 T, característica por característica, y se juntan ADNI y NACC (BrainLAT no registra el campo). p: U de Mann-Whitney entre los dos grupos; FDR: p corregido por Benjamini-Hochberg en las 107 comparaciones; d: d de Cohen, positiva si el valor es mayor en 3 T.],
) <t_estrato>
]

=== Efecto de la fuente y del centro

Las características permiten reconocer la fuente de la imagen (@t2). Con todos los pacientes, el AUC macro es 0,848: 0,886 para BrainLAT, 0,787 para NACC y 0,871 para ADNI. Con solo controles el AUC macro es 0,845; ADNI, BrainLAT y NACC tienen 0,841, 0,912 y 0,782. Dentro de NACC, el centro se reconoce con un AUC macro de 0,940 entre los controles de 11 centros (n = 344).

#let t2 = csv(res + "t2_auc_fuente.csv").slice(1)
#figure(
  table(
    columns: (1.6fr, 0.7fr, 1fr, 1fr, 1fr, 1fr),
    align: (left,) + (right,) * 5,
    table.header([*Subconjunto*], [*n*], [*AUC ADNI*], [*AUC BrainLAT*], [*AUC NACC*], [*AUC macro*]),
    ..t2.map(r => (r.at(0), r.at(1), dec(r.at(2)), dec(r.at(3)), dec(r.at(4)), dec(r.at(5)))).flatten(),
  ),
  caption: [Reconocimiento de la fuente a partir de las características radiómicas (AUC de cada fuente frente al resto, validación cruzada de cinco pliegues).],
) <t2>

En la proyección de componentes principales (@fig4) las fuentes se superponen en parte, y la separación aparece en los clasificadores. En NACC el diagnóstico se distribuye de forma desigual entre centros (chi cuadrado, p = 9,9 × 10#super[−30]), de modo que el efecto del diagnóstico y el del centro no se separan por completo.

#figure(
  image(figs + "fig_fuente.png", width: 100%),
  caption: [Efecto de la fuente. A: área bajo la curva (AUC) para reconocer la fuente de la imagen con todos los pacientes y solo con controles; la línea punteada es el azar (0.5). B y C: primeros dos componentes principales de las características radiómicas sin corregir y de las desviaciones respecto del modelo normativo; cada punto es un paciente y las elipses encierran alrededor de 68 % de cada fuente.],
) <fig4>

=== Diferencias de características frente a los controles

Todos los grupos tienen más características con p < 0,05 que las 5,3 esperadas por azar (@t3 y @fig_dif). El ajuste por centro reduce el número de características con FDR < 0,05 (tasa de falso descubrimiento de Benjamini-Hochberg) en NACC, en la demencia con cuerpos de Lewy (de 81 a 28), la demencia frontotemporal (de 58 a 24), la vascular (de 60 a 0) y PSP (de 23 a 0), y en BrainLAT, en el Alzheimer (de 90 a 72) y la demencia frontotemporal (de 76 a 53).

En cambio, lo aumenta en el Alzheimer de NACC (de 30 a 49) y de ADNI (de 47 a 73) y en el deterioro cognitivo leve de ADNI (de 10 a 19). Los tamaños de efecto máximos (d de Cohen, sin ajustar) van de 0,51 a 1,17, salvo en PSP (1,74, con ocho pacientes).

#figure(
  image(figs + "fig_diferencias.png", width: 100%),
  caption: [Número de características (de 106) con FDR < 0.05 frente a los controles de cada fuente, sin ajustar (naranja) y ajustado por centro (azul grisáceo). La flecha va de la comparación sin ajustar a la ajustada.],
) <fig_dif>

#let t3 = csv(res + "t3_diferencias_por_grupo.csv").slice(1)
#figure(
  table(
    columns: (1.1fr, 0.7fr, 0.7fr, 1.1fr, 1fr, 0.6fr, 0.8fr, 1fr, 0.6fr, 0.8fr, 0.8fr, 0.9fr),
    align: (left, left) + (right,) * 10,
    table.header(
      table.cell(rowspan: 2)[*Fuente*], table.cell(rowspan: 2)[*Grupo*],
      table.cell(rowspan: 2)[*n~NC*], table.cell(rowspan: 2)[*n~grupo*],
      table.cell(colspan: 3)[*Sin ajustar*], table.cell(colspan: 3)[*Ajustado por centro*],
      table.cell(rowspan: 2)[*d máx.*], table.cell(rowspan: 2)[*Centros*],
      [*p < 0,05*], [*FDR*], [*Bonf.*], [*p < 0,05*], [*FDR*], [*Bonf.*],
    ),
    ..t3.map(r => (
      fu(r.at(0)),
      r.at(1), r.at(2), r.at(3), r.at(5), r.at(7), r.at(8), r.at(11), r.at(12), r.at(13), dec(r.at(9)), r.at(10),
    )).flatten(),
  ),
  caption: [Características (de 107) que difieren entre cada grupo y los controles de su fuente, con edad y sexo regresados. FDR: Benjamini-Hochberg < 0,05; Bonf.: Bonferroni < 0,05; d máx.: mayor valor absoluto de d de Cohen. Se esperan 5,3 características con p < 0,05 por azar.],
) <t3>

=== Características de entropía

La entropía mide la irregularidad de la distribución de intensidades dentro del cerebelo. Entre las 107 características hay siete de entropía: la de primer orden y las de las matrices de coocurrencia (GLCM: conjunta, de la diferencia y de la suma), de dependencia (GLDM), de longitud de corrida (GLRLM) y de zonas (GLSZM). Casi todas son menores en los pacientes que en los controles de su fuente, con edad y sexo regresados, y la comparación se hizo sin ajustar y ajustando por centro (@t9 y @fig_ent_dx).

Las siete entropías son menores en los pacientes en casi todos los grupos (@t9). El ajuste por centro cambia el efecto según la fuente. En BrainLAT lo reduce: en el Alzheimer, la entropía conjunta pasa de d = −1,10 a −0,48, y en la demencia frontotemporal la de primer orden pasa de −0,47 a −0,19. En ADNI lo aumenta: en el Alzheimer, la entropía conjunta pasa de −0,37 a −0,58 y la de primer orden de −0,60 a −0,75. En NACC se mantiene en el Alzheimer (primer orden −0,35 y −0,40) y en la demencia frontotemporal (−0,37 y −0,41), y se reduce en la demencia con cuerpos de Lewy (conjunta, de −0,56 a −0,29).

Tras el ajuste por centro, superan FDR < 0,05 seis de las siete entropías en el Alzheimer de ADNI y de BrainLAT y cuatro en el de NACC, y ninguna en la demencia vascular ni en PSP.

#figure(
  image(figs + "fig_entropia.png", width: 100%),
  caption: [Tamaño del efecto (d de Cohen) de las siete características de entropía entre cada diagnóstico y los controles de su fuente, con edad y sexo regresados, sin ajustar por centro (izquierda) y ajustado por centro (derecha). Los tonos oscuros (púrpura) indican menor entropía en el grupo y los claros (amarillo), mayor. \*: FDR < 0,05 entre las 106 características analizadas.],
) <t9>

#figure(
  image(figs + "fig_entropia_diagnostico.png", width: 100%),
  caption: [Entropía conjunta (matriz de coocurrencia) por diagnóstico en cada fuente. Cada punto es un paciente; el subtítulo de cada panel presenta la prueba F de Welch, el tamaño del efecto (ω² parcial) y el número de pacientes.],
) <fig_ent_dx>

La entropía depende de la discretización de los niveles de gris y del ruido de la imagen, que cambian con el equipo, y la distribución de los diagnósticos entre centros no es homogénea. Por eso se interpretan las diferencias ajustadas por centro. En BrainLAT, la reducción del efecto con el ajuste indica que parte de la diferencia sin ajustar corresponde al centro y no al diagnóstico; en ADNI el ajuste no la reduce. La figura de la entropía conjunta por diagnóstico no está ajustada por centro.

== Objetivos específicos 3 y 4. Agrupamiento y concordancia con el diagnóstico

Las agrupaciones obtenidas casi no coinciden con el diagnóstico clínico.

=== Agrupamiento

Se agruparon las desviaciones z de 844 pacientes con demencia, con un modelo normativo ajustado por fuente: 372 de NACC (110 AD, 75 FTD, 127 LBD, 52 VaD y 8 PSP, normativo con 381 controles), 334 de BrainLAT (220 AD y 114 FTD, normativo con 147 controles) y 138 de ADNI con Alzheimer (normativo con 139 controles). Los datos se redujeron a 11 componentes principales. El estadístico de Hopkins fue 0,756, donde 0,5 corresponde a una distribución uniforme. La mejor silueta se obtuvo con k-medias y k = 2 (0,237; @t5).

#let t5 = csv(res + "t5_agrupamiento.csv").slice(1)
#figure(
  table(
    columns: (1.2fr, 0.5fr, 0.9fr, 0.8fr, 0.8fr, 0.9fr, 0.9fr, 0.9fr),
    align: (left,) + (right,) * 7,
    table.header([*Método*], [*k*], [*Silueta*], [*DB*], [*CH*], [*ARI*], [*NMI*], [*κ*]),
    ..t5.map(r => (
      if r.at(0) == "kmedias" { [k-medias] } else { [Ward] },
      r.at(1), dec(r.at(2)), dec(r.at(3)), dec(r.at(4)), dec(r.at(5)), dec(r.at(6)),
      if r.at(7) == "" { [—] } else { dec(r.at(7)) },
    )).flatten(),
  ),
  caption: [Calidad del agrupamiento de las desviaciones z y concordancia con el diagnóstico. DB: Davies-Bouldin; CH: Calinski-Harabasz; ARI: índice de Rand ajustado; NMI: información mutua normalizada; κ: kappa con emparejamiento húngaro, solo con k igual al número de diagnósticos (5).],
) <t5>

Con k = 2 el índice de Rand ajustado (ARI) con el diagnóstico es 0,001 en k-medias y 0,007 en Ward, y la información mutua normalizada (NMI) 0,034 y 0,011. La permutación del diagnóstico da p = 0,317 con 300 permutaciones. Con k = 5, igual al número de diagnósticos, el kappa de Cohen es 0,075 (k-medias) y 0,069 (Ward). Los grupos casi no se asocian con la fuente (ARI 0,032 y 0,012). Solo la demencia vascular se concentra en un grupo (50 de 52 en el grupo 0, @fig5); el Alzheimer, la demencia frontotemporal y PSP se reparten entre ambos.

#let t20 = csv(res + "t5c_contingencia_mejor_k.csv").slice(1)
#figure(
  table(
    columns: (1.4fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: (left,) + (right,) * 6,
    table.header([*Grupo*], [*AD*], [*VaD*], [*LBD*], [*FTD*], [*PSP*], [*Total*]),
    ..t20.map(r => (
      [Grupo #(int(r.at(0)) + 1)], r.at(1), r.at(5), r.at(3), r.at(2), r.at(4),
      str(r.slice(1).map(int).sum()),
    )).flatten(),
    [*Total*],
    ..(1, 5, 3, 2, 4).map(j => strong(str(t20.map(r => int(r.at(j))).sum()))),
    strong(str(t20.map(r => r.slice(1).map(int).sum()).sum())),
  ),
  caption: [Tabla de contingencia entre los grupos de k-medias con k = 2 y el diagnóstico (objetivo específico 4). ARI 0,001; NMI 0,034; p de permutación 0,317.],
) <t20>

Con estos resultados no hay evidencia de que los grupos sean concordantes con el diagnóstico en grado superior al azar ($kappa > 0$). El resultado es preliminar: el objetivo específico 2 está incompleto y no se usaron redes de similitud.

#figure(
  image(figs + "fig_agrupamiento.png", width: 100%),
  caption: [Agrupamiento de las desviaciones respecto del modelo normativo de 844 pacientes con demencia (NACC, BrainLAT y ADNI). A: silueta y concordancia con el diagnóstico (índice de Rand ajustado) según el número de grupos. B: composición de los dos grupos de k-medias; el subtítulo presenta la prueba χ² de independencia con la V de Cramér, y sobre cada barra el valor de p de la proporción en cada diagnóstico. C: proyección en los dos primeros componentes principales, coloreada por diagnóstico, con elipses que encierran alrededor de 68 % de cada diagnóstico.],
) <fig5>

// ---------------- 4 ----------------
#pagebreak(weak: true)
= Limitaciones y pasos siguientes

*Limitaciones.*
- No entran al análisis 52 de las 1.702 imágenes: 15 sin procesar, 14 procesadas sin fila de PyRadiomics (motivo sin aclarar), 20 de BrainLAT sin edad y 3 segmentaciones fallidas.
- La segmentación se evaluó solo con el volumen. No hay segmentaciones manuales, así que no se calculó Dice ni distancias de superficie.
- Las características no se armonizaron entre equipos. El efecto del centro se controló como covariable, y el ajuste cambia mucho las entropías de BrainLAT; las diferencias sin ajustar no deben leerse como efecto del diagnóstico.
- El modelo normativo es lineal y no GAMLSS, y no hay redes de similitud.
- Solo se usó PyRadiomics sobre el cerebelo completo. No se evaluaron subregiones.

*Pasos siguientes.*
- Reprocesar las 15 imágenes fallidas, aclarar las 14 sin tabla y repetir el análisis.
- Segmentar con ACAPULCO y seleccionar las características con CCI $gt.eq$ 0,75.
- Calcular MIRP en toda la muestra y compararlo con PyRadiomics.
- Extraer volúmenes por lóbulo y por sustancia gris y blanca.
- Ajustar GAMLSS en R y construir las redes de similitud.

#pagebreak(weak: true)
#heading(numbering: none)[Anexo. Descripción y fórmulas de las características radiómicas]

Las definiciones siguen la Iniciativa de Estandarización de Biomarcadores de Imagen @zwanenburg2020ibsi y su implementación en PyRadiomics @vanGriethuysen2017pyradiomics. $X$ es el conjunto de las $N_p$ intensidades de la región de interés (ROI) y $macron(X)$ su media; $c$ es un desplazamiento que evita valores negativos; $N_g$ es el número de niveles de gris tras la discretización y $p(i) = n_i / N_p$ la probabilidad del nivel $i$; $epsilon$ es una constante muy pequeña que evita $log_2(0)$. $V$ y $A$ son el volumen y el área de la malla de la ROI, $V_"vóxel"$ el volumen de un vóxel y $N_v$ el número de vóxeles; $lambda_"may"$, $lambda_"men"$ y $lambda_"min"$ son los valores propios mayor, intermedio y menor del análisis de componentes principales de las coordenadas de la ROI.

En las matrices de textura, $P(i,j)$ es el elemento $(i,j)$ de la matriz y $p(i,j)$ su versión normalizada (dividida entre la suma de todos sus elementos). En la GLCM, $i$ y $j$ son los niveles de gris de dos vóxeles vecinos; $p_x$ y $p_y$ son las marginales, $mu_x$, $mu_y$, $sigma_x$ y $sigma_y$ su media y desviación estándar, $p_(x+y)(k)$ y $p_(x-y)(k)$ las probabilidades de que la suma o la diferencia de los niveles sea $k$, y $"HX"$, $"HY"$, $"HXY"$, $"HXY1"$ y $"HXY2"$ las entropías de las marginales y de la distribución conjunta. En la GLRLM, $i$ es el nivel de gris, $j$ la longitud de la corrida y $N_r$ el número de corridas. En la GLSZM, $j$ es el tamaño de la zona y $N_z$ el número de zonas. En la GLDM, $j$ es el número de vecinos dependientes y $N_z$ el de dependencias. En la NGTDM, $s_i = sum abs(i - macron(A)_i)$ es la suma de las diferencias entre los vóxeles de nivel $i$ y el promedio de sus vecinos, $N_(v,p)$ el número de vóxeles con vecindad válida y $N_(g,p)$ el de niveles presentes. En todas, $mu$ es la media ponderada de los índices correspondientes. Las matrices se calcularon en 13 direcciones y se promediaron.

#let fam_a(k) = fam(k)
#[
#set text(size: 8pt, hyphenate: false)
#table(
  columns: (1.9fr, 2.6fr, 2.6fr),
  align: (left, left, left),
  table.header([*Característica*], [*Descripción*], [*Fórmula*]),
  ..grupos(carac.keys().map(k => (k,)), 3).map(r => if type(r) == array { (carac.at(r.at(0)).at(0), carac.at(r.at(0)).at(1), carac.at(r.at(0)).at(2)) } else { (r,) }).flatten(),
)
]

#bibliography("/protocolo_publico/referencias.bib", style: "cse-citation-sequence-brackets-8th-edition", title: "Referencias")
