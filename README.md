# El empleo en San Juan, 1996–2026: qué cambió y qué tamaño tiene lo que viene

**En toda la construcción de San Juan hay hoy 10.595 puestos registrados. Para el pico de obra de Vicuña, la empresa proyecta entre 10.000 y 12.000 trabajadores.**

Con esa comparación en la cabeza, miré treinta años de empleo registrado en la provincia: cuánto creció, si creció distinto que otras provincias parecidas y qué sectores explican la suba y la baja. Los datos de empleo son públicos, del Ministerio de Trabajo; las proyecciones de Vicuña salen de dos notas de prensa. Usé Python para limpiar y analizar, SQL Server para guardar y consultar, y Power BI para el tablero.

![Tablero en Power BI](img/powerbi_1.png)

---

## Los hallazgos

### 1. El empleo casi se duplicó desde 2003, con un máximo en 2013

![Empleo privado registrado en San Juan](img/01_empleo_total.png)

San Juan pasó de 44.711 puestos privados registrados en 2003 a 85.901 en 2025, un 92% más. El máximo fue en 2013, con 96.026. Al año siguiente se perdieron casi 9.000 puestos y desde entonces el total se mueve entre 79.000 y 90.000.

**Conclusión:** hay mucho más empleo que en 2003, pero menos que en 2013. Las dos cosas son ciertas, y contar una sola cambia la historia.

> **Cómo leerlo:** 2003 venía de la crisis, así que una parte de la suba es recuperación. Por eso el gráfico empieza en 1996.

### 2. San Juan creció más que La Rioja y San Luis

![San Juan, La Rioja y San Luis, 2003 = 100](img/02_comparacion_provincias.png)

Las tres provincias tuvieron el mismo régimen de promoción industrial, y La Rioja y San Luis tienen muy poca minería (126 y 200 puestos en 2025, contra 2.988 de San Juan). Para compararlas saqué el agro, la pesca y la minería, y puse a las tres en 100 en el año 2003.

| | 2003 | 2013 | 2025 |
|---|---|---|---|
| San Juan | 100 | 231 | 216 |
| La Rioja | 100 | 157 | 147 |
| San Luis | 100 | 156 | 145 |

**Conclusión:** fuera de la minería y el agro, San Juan tiene más del doble de empleo que en 2003. En La Rioja y San Luis creció entre 45% y 47%.

> **Lo que el gráfico no dice:** por qué. Veladero [empezó a producir en 2005](https://www.diariodecuyo.com.ar/cuyominero/en-los-20-anos-de-veladero-san-juan-fue-una-escuela-para-barrick-1783898.html), pero San Juan ya crecía algo más rápido antes de esa fecha, y en esos años también pasaron otras cosas en la provincia. Además, si se suma el agro, la distancia se achica: en 2025 queda 188 contra 155 y 144.

### 3. La construcción es el sector que más se mueve

![Cambio por sector entre 2013 y 2025](img/03_sectores_desde_2013.png)

La construcción tenía 2.423 puestos en 2003, llegó a 17.079 en 2013 y bajó a 9.479 en 2025. El agro también perdió: 4.116 puestos desde 2013, y es el único sector que hoy está por debajo de 2003. La enseñanza privada fue la que más creció desde 2013, con 3.002 puestos más.

**Conclusión:** entre los sectores que cayeron desde 2013, la construcción y el agro concentran tres de cada cuatro puestos perdidos.

> **Cómo leerlo:** este gráfico compara contra 2013, que fue el mejor año. Por eso se ve tanto rojo. Si se compara contra 2003, crecieron todos los sectores menos el agro.

### 4. Una sola obra, del tamaño de toda la construcción de hoy

| | Trabajadores | Fuente |
|---|---|---|
| Construcción registrada en San Juan, 1° trimestre de 2026 | 10.595 | Ministerio de Trabajo |
| Pico de obra de Vicuña, proyección de la empresa | 12.000 | [iProfesional, 23/02/2026](https://www.iprofesional.com/energia/448491-el-ceo-de-vicuna-revela-las-divisas-por-exportaciones-y-el-empleo-que-generara-el-proyecto) |
| Pico de obra de Vicuña, proyección de la empresa | 10.000 | [Forbes Argentina, 09/12/2026](https://www.forbesargentina.com/negocios/el-ceo-vicuna-anticipa-boom-empleos-san-juan-impacto-superior-oil-gas-n104267) |
| Máximo de la construcción en San Juan, 2° trimestre de 2013 | 18.650 | Ministerio de Trabajo |

**Conclusión:** con cualquiera de las dos proyecciones, el pico de obra equivale, más o menos, a toda la construcción registrada de hoy. La provincia ya tuvo un número más alto, en 2013.

> **Cómo leerlo:** es una comparación de tamaño, no un pronóstico. No todos esos trabajadores serían sanjuaninos ni estarían contados en la construcción.

---

## Cómo lo hice

El archivo del Ministerio es un Excel de 28 hojas: 25 con datos, una por jurisdicción, y tres de referencia. Cada trimestre es una columna. Con Python (pandas) lo convertí en una sola tabla de 42.350 filas: provincia, sector, trimestre y puestos.

**Un error que no avisaba.** Cuatro encabezados del Excel tienen un espacio al final, por ejemplo `"3º Trim 2005 "`. Al sacar el año de esos textos, quedaba en 5 en vez de 2005. La cantidad de filas era correcta y Python no marcaba ningún problema. Apareció al mirar el año mínimo y el máximo de la tabla.

**Lo que controlé antes de confiar en los números:**
- 25 jurisdicciones por 14 sectores por 121 trimestres dan 42.350, que son las filas de la tabla.
- La suma de los 14 sectores es igual al total que publica el Ministerio en las 25 jurisdicciones y los 121 trimestres: 3.025 comparaciones, ninguna distinta.
- Los 1.681 datos que faltan son los que el Ministerio no publica por secreto estadístico. Los dejé vacíos, no en cero.

**Después repetí los cálculos en SQL Server.** Cargué la misma tabla, hice de nuevo los promedios, el índice y el cambio por sector, y los resultados coincidieron con los de Python. Los tres archivos se corren en orden:

| Archivo | Qué hace |
|---|---|
| [`01_crear_base.sql`](sql/01_crear_base.sql) | Crea la base y la tabla, y carga los datos |
| [`02_consultas.sql`](sql/02_consultas.sql) | Controla la carga y calcula los números de este análisis |
| [`03_vistas.sql`](sql/03_vistas.sql) | Crea las dos vistas que lee Power BI |

Para correrlos hace falta `sql_empleo.csv`, que se genera con el notebook, y cambiar la ruta del archivo en `01_crear_base.sql`.

Entre Python y SQL Server puede aparecer un puesto de diferencia. El promedio de la construcción en 2013, por ejemplo, es 17.078,5: Python lo muestra como 17.078 y SQL Server como 17.079.

**El tablero** ([`proyecto8_empleo.pbix`](powerbi/proyecto8_empleo.pbix)) es una sola página. Lee las dos vistas de SQL Server y calcula con medidas en DAX. La del índice compara cada año con el 2003 de la misma provincia:

```
Índice 2003 = DIVIDE([Total puestos], CALCULATE([Total puestos], vw_empleo_anual[anio] = 2003)) * 100
```

En el código, la columna de los años se llama `anio`. Es a propósito: evité la ñ en los nombres para que Python, SQL Server y Power BI los lean igual.

**Otro error que no avisaba.** Tenía un filtro aplicado a toda la página para dejar afuera el agro, la pesca y la minería. Cuando lo cambié para que el agro apareciera en el gráfico de sectores, también entró en el de provincias, y el índice de San Juan en 2013 pasó de 231 a 209 sin ningún mensaje. El error apareció al comparar con el resultado de SQL. Ahora ese filtro está solo en el gráfico que lo necesita.

---

## Estructura del repositorio

```
├── notebooks/
│   └── empleo_san_juan.ipynb     # Descarga, limpieza, análisis y gráficos
├── sql/
│   ├── 01_crear_base.sql         # Base, tabla y carga
│   ├── 02_consultas.sql          # Control de carga y consultas
│   └── 03_vistas.sql             # Las dos vistas que lee Power BI
├── powerbi/
│   └── proyecto8_empleo.pbix     # Tablero de una página
├── img/                          # Gráficos y captura del tablero
└── requirements.txt
```

El archivo de datos no está en el repositorio: el notebook baja el Excel del Ministerio. El tablero guarda adentro los promedios anuales. Antes de correrlo hay que crear las carpetas `data/raw` y `data/processed`. Si el Ministerio ya publicó trimestres nuevos, algunos números pueden cambiar.

---

## Limitaciones

- Cuenta solo empleo registrado privado. El empleo informal, el público y el trabajo independiente quedan afuera.
- Minería es solo extracción (3.247 puestos en el primer trimestre de 2026). Los servicios mineros están contados en otros sectores.
- De 2026 solo está el primer trimestre, así que los promedios anuales llegan hasta 2025.
- Los datos muestran qué pasó. No alcanzan para decir cuánto de ese cambio se debe a la minería.

---

## Sobre el uso de IA

Usé Claude Code como herramienta de trabajo para el análisis.

---

## Autor

Lucas Espinosa · [LinkedIn](https://www.linkedin.com/in/lucasespinosaa/) · [Portfolio](https://lucasees.github.io/portfolio/)

**Fuente:** Ministerio de Trabajo, Observatorio de Empleo y Dinámica Empresarial, en base a SIPA. [Estadísticas provinciales](https://www.argentina.gob.ar/trabajo/estadisticas/oede-estadisticas-provinciales), empleo asalariado registrado privado, 1° trimestre de 1996 a 1° trimestre de 2026.
