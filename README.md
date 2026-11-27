# Resultados: radiómica del cerebelo en demencias

Informe de avance (26 de noviembre de 2026) del proyecto de maestría «Agrupamiento no supervisado de demencias con características radiómicas cerebelares» (Maestría en Ingeniería con énfasis en Sistemas y Computación, Universidad del Valle).

Contiene el informe, las tablas agregadas con las que se hicieron las cifras, las figuras y el video explicativo. **No contiene imágenes ni datos por paciente.**
El código está en <https://github.com/mariorengifo1986/radiomica-cerebelar-codigo>.

## Contenido

| Ruta | Qué es |
|---|---|
| `informe_preliminar/informe_avance.pdf` | Informe compilado |
| `informe_preliminar/informe_avance.typ` | Fuente en Typst; lee las tablas de `resultados/` y las figuras de `figuras/` |
| `informe_preliminar/caracteristicas.typ` | Nombres, descripciones y fórmulas de las 107 características radiómicas |
| `informe_preliminar/resultados/` | Tablas agregadas (CSV) por fuente, diagnóstico, etiología e intensidad de campo (1.650 pacientes) |
| `informe_preliminar/figuras/` | Figuras del informe |
| `informe_preliminar/video/` | Video explicativo (70 s) y su imagen de ejemplo |
| `protocolo_publico/` | Bibliografía y logotipo que usa el informe |

## Regenerar el informe

Con [Typst](https://typst.app):

```bash
typst compile --root . informe_preliminar/informe_avance.typ informe_preliminar/informe_avance.pdf
```

## Fuentes de datos (no se redistribuyen)

| Fuente | Dónde se solicita |
|---|---|
| NACC (National Alzheimer's Coordinating Center) | <https://naccdata.org> |
| ADNI (Alzheimer's Disease Neuroimaging Initiative) | <https://adni.loni.usc.edu> |
| BrainLat | Prado et al., 2023, *Scientific Data* |
| IXI (solo la imagen de ejemplo del video, CC BY-SA 3.0) | <https://brain-development.org/ixi-dataset/> |

Cada fuente exige su propio acuerdo de uso de datos.
