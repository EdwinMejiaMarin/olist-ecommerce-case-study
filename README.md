# Olist E-Commerce Case Study

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-Analysis-150458?logo=pandas&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Views%20%26%20KPI%20Queries-336791?logo=postgresql&logoColor=white)

Estudio de caso de **análisis de crecimiento, retención y experiencia del cliente** para un marketplace de e-commerce (dataset público de **Olist Brasil**). El proyecto carga los datos en **PostgreSQL**, construye vistas analíticas en **SQL** y desarrolla el análisis completo en un notebook de Python (pandas, matplotlib, seaborn y scipy) con visualizaciones ejecutivas, segmentación **RFM**, prueba de hipótesis **chi-cuadrado** y recomendaciones de negocio.

---

## Contexto de negocio

Olist creció rápidamente en volumen de pedidos y adquisición de clientes, pero la dirección identificó cinco preocupaciones estructurales:

1. Alta tasa de abandono de compradores de una sola vez (*churn*).
2. Concentración de ingresos en determinadas categorías y regiones.
3. Retrasos en la entrega que afectan la satisfacción del cliente.
4. Economía poco clara de promociones y pagos.
5. Falta de visibilidad sobre el valor del cliente a largo plazo (LTV).

### Hoja de ruta analítica

| # | Objetivo | Qué se hizo |
|---|---|---|
| 1 | Validación de datos y KPIs base | Auditoría de granularidad, tipos, nulos y estados de pedidos; definición de KPIs núcleo. |
| 2 | Ingresos y desempeño por categoría/geografía | Tendencia mensual, concentración de ingresos, flete, métodos de pago y categorías de alto ingreso / baja satisfacción. |
| 3 | Comportamiento del cliente y segmentación RFM | Recompra, tiempo hasta la recompra, concentración de ingresos por cliente y segmentación RFM accionable. |
| 4 | Experiencia del cliente e investigación estadística | Impacto de los retrasos en las calificaciones mediante prueba de hipótesis chi-cuadrado. |
| 5 | Recomendaciones de negocio | Traducción de hallazgos en estrategias priorizadas y medibles. |

---

## Hallazgos principales

- **Volumen y calidad de servicio:** 99,441 pedidos realizados, de los cuales **96,478 (97.02%) fueron entregados**.
- **Ingresos entregados:** **$13,221,498.11** en producto + **$2,198,275.64** en flete (**16.63%** de los ingresos de producto). Ticket promedio (AOV, sin flete): **$137.04**.
- **Satisfacción:** calificación promedio de **4.16** sobre 5.
- **Crecimiento:** los ingresos mensuales crecieron casi **9x durante 2017** (de $111.8K en enero a un pico de $987.8K en noviembre, +52.4% MoM) y luego se **estancaron en 2018** en una meseta de ~$0.83M–$0.98M. El AOV se mantuvo plano ($124–$149), por lo que el crecimiento lo impulsó el **volumen de pedidos**, no el ticket.
- **Concentración por categoría:** las **top 5 categorías generan 39.83%** de los ingresos y las **top 10 el 62.43%** (lideran `health_beauty`, `watches_gifts` y `bed_bath_table`).
- **Categorías de riesgo:** `bed_bath_table`, `furniture_decor`, `computers_accessories`, `watches_gifts`, `housewares` y `auto` son categorías de alto ingreso con calificación **por debajo del promedio de la plataforma (4.16)**.
- **Concentración geográfica:** **São Paulo (SP) genera 38.33%** de los ingresos; **SP + RJ + MG concentran ~63%**. SP tiene el flete promedio más bajo ($17.33, 13.85% del AOV) y una tasa de retraso de 5.89%, mientras que RJ (13.47% de retrasos, review 3.97) y BA (14.04%, review 3.93) muestran peor logística y satisfacción.
- **Pagos:** tarjeta de crédito domina con **78.46%** del valor pagado (3.50 cuotas promedio); boleto 17.96%; voucher 2.22%; débito 1.35%.
- **Retención:** de **93,358** clientes entregados, **90,557 (97.00%) compraron una sola vez** y solo **2,801 (3.00%)** recompraron. Los compradores recurrentes generan apenas **5.51%** de los ingresos, mientras que el **top 20% de clientes concentra 56.6%** de los ingresos.
- **Oportunidad RFM:** los compradores de **alto valor de una sola vez** (`Dormant High-Spenders` + `High-Value Recent (1x)`) son **37.7% de los clientes** y generan **71.2% de los ingresos**.
- **Prueba de hipótesis:** existe una asociación estadísticamente significativa entre retraso en la entrega y satisfacción (**χ² = 13,249.82, p < 0.0001**): se rechaza H₀. La satisfacción **cae abruptamente en cuanto la entrega supera la fecha estimada**.

> Nota: el notebook etiqueta los importes con `$`; los valores del dataset original de Olist están en reales brasileños (BRL).

---

## Dataset

**Fuente:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Los CSV crudos (~113 MB) **no están versionados en este repositorio** por buenas prácticas de Git. Consulta [`data/README.md`](data/README.md) para descargarlos y colocarlos en `data/`.

| Archivo / tabla | Filas | Descripción |
|---|---:|---|
| `olist_orders_dataset.csv` | 99,441 | Pedidos: estado, fechas de compra, aprobación, entrega al transportista, entrega al cliente y estimada. |
| `olist_customers_dataset.csv` | 99,441 | Cliente del pedido (`customer_id`), `customer_unique_id`, ciudad y estado. |
| `olist_order_items_dataset.csv` | 112,650 | Líneas de pedido: producto, vendedor, precio y flete. |
| `olist_order_payments_dataset.csv` | 103,886 | Pagos: tipo, cuotas y valor. |
| `olist_order_reviews_dataset.csv` | 99,224 | Reseñas: calificación (1–5), comentario y fechas. |
| `olist_products_dataset.csv` | 32,951 | Productos: categoría, peso, dimensiones, fotos, etc. |
| `olist_sellers_dataset.csv` | 3,095 | Vendedores: ciudad y estado. |
| `olist_geolocation_dataset.csv` | 1,000,163 | Coordenadas y prefijos postales por ciudad/estado (cargada, no usada en el análisis final). |
| `product_category_name_translation.csv` | 71 | Traducción de categorías de portugués a inglés. |

---

## Arquitectura del proyecto

```text
 data/*.csv (Olist, Kaggle)
        │
        ▼
 Database_Creation.ipynb          pandas.read_csv + DataFrame.to_sql()
        │
        ▼
 PostgreSQL · ecommerce_db
   tablas RAW: olist_orders_dataset, olist_customers_dataset, olist_order_items_dataset,
               olist_order_payments_dataset, olist_order_reviews_dataset, olist_products_dataset,
               olist_sellers_dataset, olist_geolocation_dataset, product_category_name_translation
        │
        ▼
 Querys.sql                       auditoría de calidad + vistas analíticas
   ├── vw_order_summary           grano: 1 fila por pedido
   └── vw_product_summary         grano: 1 fila por ítem de pedido
        │
        ▼
 Analysis.ipynb                   SQLAlchemy → pandas → EDA, KPIs, RFM y chi-cuadrado
   ├── validación de datos y KPIs base
   ├── crecimiento mensual (ingresos, AOV, MoM)
   ├── categorías, flete y regiones
   ├── métodos de pago
   ├── segmentación RFM
   └── prueba de hipótesis: retraso vs. satisfacción
```

### Estructura del repositorio

```text
.
├── Analysis.ipynb           # Análisis completo con visualizaciones y conclusiones
├── Database_Creation.ipynb  # Carga los CSV de data/ a PostgreSQL
├── Querys.sql               # Checks de calidad, KPIs y creación de vistas
├── requirements.txt         # Dependencias de Python
├── .env.example             # Plantilla de credenciales locales de PostgreSQL
├── .gitignore               # Ignora .env, data/*.csv y archivos temporales
├── data/
│   └── README.md            # Instrucciones para descargar el dataset
└── README.md
```

---

## Modelo de datos y SQL

`Querys.sql` incluye, en orden:

1. **Auditoría de calidad de datos**
   - Tipos de datos de todas las columnas en `public` (`information_schema.columns`).
   - Conteo de filas por tabla.
   - Conteo de valores nulos en `olist_orders_dataset` y `olist_order_items_dataset`.
   - Distribución de `order_status` y validación de fechas de entrega inconsistentes (`delivered_customer < delivered_carrier < purchase`).
   - Chequeo de duplicados en la clave de `olist_sellers_dataset`.
2. **Vista `vw_order_summary`** — una fila por pedido:
   - CTEs `item_summary`, `payment_summary`, `review_summary` y `orders_cleaned` (convierte textos vacíos a `NULL` y fechas `TEXT` a `TIMESTAMP`).
   - Métricas: ítems, productos y vendedores únicos, ingresos de producto, flete, valor del pedido, pagos, reseñas.
   - `delivery_status`: `Not Delivered`, `Delivery Date Missing`, `On Time` o `Late` (según la fecha de entrega frente a la fecha estimada).
   - `delivery_days`: días entre compra y entrega al cliente, solo para entregas válidas.
3. **Vista `vw_product_summary`** — una fila por ítem de pedido con información de pedido, cliente, producto, categoría traducida (con fallback a `Unknown`), vendedor, precio y flete.
4. **KPIs de negocio** sobre pedidos entregados: clientes únicos, ingresos, AOV, flete promedio y review promedio.

**Reglas de negocio del análisis:**

- Los ingresos, el AOV y las métricas de satisfacción del núcleo se calculan sobre **pedidos con estado `delivered`**.
- **Ingresos de producto** = `SUM(price)`; el flete se analiza por separado (`total_freight`).
- `is_late` = la entrega real ocurre **después** de la fecha estimada (`delay_days > 0`).
- Segmentación **RFM** sobre clientes entregados: `R` y `M` por quintiles; `F = 5` si frecuencia ≥ 3, `F = 3` si frecuencia = 2, `F = 1` en caso contrario. Fecha de referencia: último `order_purchase_timestamp` + 1 día.

---

## Análisis en detalle

### 1. Validación y KPIs base

**Distribución de estados de pedidos** (total 99,441):

| Estado | Pedidos | % | Sin fecha de entrega al cliente |
|---|---:|---:|---:|
| delivered | 96,478 | 97.02% | 8 |
| shipped | 1,107 | 1.11% | 1,107 |
| canceled | 625 | 0.63% | 619 |
| unavailable | 609 | 0.61% | 609 |
| invoiced | 314 | 0.32% | 314 |
| processing | 301 | 0.30% | 301 |
| created | 5 | 0.01% | 5 |
| approved | 2 | 0.00% | 2 |

**KPIs sobre pedidos entregados:**

| Métrica | Valor |
|---|---:|
| Pedidos realizados | 99,441 |
| Pedidos entregados | 96,478 |
| Ingresos de producto entregado | $13,221,498.11 |
| Flete entregado | $2,198,275.64 |
| Flete como % de ingresos de producto | 16.63% |
| AOV (ingresos de producto) | $137.04 |
| Clientes únicos entregados | 93,358 |
| Pedidos por cliente único | 1.03 |
| Calificación promedio | 4.16 |

### 2. Crecimiento mensual (2017–2018)

- Enero 2017: **$111.8K** → noviembre 2017: **$987.8K** (+52.4% MoM), un crecimiento de casi **8.8x** en el año.
- Diciembre 2017 cae **-26.5%** y en 2018 los ingresos se estabilizan entre **$0.83M y $0.98M** mensuales.
- El **AOV se mantiene plano** (~$124–$149, promedio $137), y las variaciones de ingresos siguen casi 1 a 1 a las variaciones del número de pedidos: **el crecimiento es impulsado por volumen**.
- Los meses de 2016 tienen muy pocos pedidos (1, 265 y 1) y se excluyen de la serie estable.

### 3. Categorías e ingresos

| Categoría | Ingresos | Participación | Órdenes | Review prom. | % retraso |
|---|---:|---:|---:|---:|---:|
| `health_beauty` | $1,233,131.72 | 9.33% | 8,647 | 4.19 | 9.05% |
| `watches_gifts` | $1,166,176.98 | 8.82% | 5,495 | 4.07 | 8.28% |
| `bed_bath_table` | $1,023,434.76 | 7.74% | 9,272 | 3.92 | 8.40% |
| `sports_leisure` | $954,852.55 | 7.22% | 7,530 | 4.17 | 7.41% |
| `computers_accessories` | $888,724.61 | 6.72% | 6,530 | 3.99 | 7.77% |

**Categorías de alto ingreso con satisfacción bajo el promedio (4.16):**

| Categoría | Ingresos | Órdenes | Review prom. | % retraso | Flete / precio |
|---|---:|---:|---:|---:|---:|
| `bed_bath_table` | $1,023,434.76 | 9,272 | 3.92 | 8.40% | 19.72% |
| `furniture_decor` | $711,927.69 | 6,307 | 3.95 | 8.43% | 23.65% |
| `computers_accessories` | $888,724.61 | 6,530 | 3.99 | 7.77% | 16.20% |
| `watches_gifts` | $1,166,176.98 | 5,495 | 4.07 | 8.28% | 8.42% |
| `housewares` | $615,628.69 | 5,743 | 4.11 | 6.49% | 23.19% |
| `auto` | $578,966.65 | 3,810 | 4.12 | 8.29% | 15.63% |

Las categorías voluminosas de hogar (`bed_bath_table`, `furniture_decor`, `housewares`) combinan **flete alto respecto al precio**, retrasos y reviews por debajo del promedio: son el principal objetivo de optimización logística y de surtido.

### 4. Geografía y logística (top 10 estados)

| Estado | Ingresos | Participación | Órdenes | Flete prom. | % retraso | Review prom. | Flete / AOV |
|---|---:|---:|---:|---:|---:|---:|---:|
| SP | $5,067,633.16 | 38.33% | 40,501 | $17.33 | 5.89% | 4.25 | 13.85% |
| RJ | $1,759,651.13 | 13.31% | 12,350 | $23.95 | 13.47% | 3.97 | 16.81% |
| MG | $1,552,481.83 | 11.74% | 11,354 | $23.46 | 5.61% | 4.19 | 17.16% |
| RS | $728,897.47 | 5.51% | 5,345 | $24.80 | 7.15% | 4.19 | 18.19% |
| PR | $666,063.51 | 5.04% | 4,923 | $23.49 | 5.00% | 4.24 | 17.36% |
| SC | $507,012.13 | 3.83% | 3,546 | $24.85 | 9.76% | 4.13 | 17.38% |
| BA | $493,584.14 | 3.73% | 3,256 | $29.96 | 14.04% | 3.93 | 19.76% |
| DF | $296,498.41 | 2.24% | 2,080 | $23.86 | 7.07% | 4.13 | 16.74% |
| GO | $282,836.70 | 2.14% | 1,957 | $26.25 | 8.18% | 4.10 | 18.16% |
| ES | $268,643.45 | 2.03% | 1,995 | $24.57 | 12.23% | 4.08 | 18.25% |

- **SP + RJ + MG = 63.4%** de los ingresos.
- **SP** concentra la operación y presenta el flete más bajo y mejor satisfacción; **RJ** y **BA** destacan por retrasos (13.5% y 14.0%) y reviews bajo 4.0; **PE** registra el flete promedio más alto del top 10 ($35.83, 22.66% del AOV).
- Fuera del eje Sur-Sudeste, el flete pesa más sobre el ticket y la experiencia se deteriora.

### 5. Métodos de pago (pedidos entregados)

| Método | Pedidos | Valor total | Pago prom. | Cuotas prom. | Review prom. | % del valor pagado |
|---|---:|---:|---:|---:|---:|---:|
| `credit_card` | 74,304 | $12,101,094.88 | $162.24 | 3.50 | 4.16 | 78.46% |
| `boleto` | 19,191 | $2,769,932.58 | $144.33 | 1.00 | 4.16 | 17.96% |
| `voucher` | 3,679 | $343,013.19 | $62.45 | 1.00 | 4.12 | 2.22% |
| `debit_card` | 1,485 | $208,421.12 | $140.26 | 1.00 | 4.24 | 1.35% |

La tarjeta de crédito concentra el negocio (78.5%) y es el único método con cuotas (3.5 en promedio); `voucher` se asocia a tickets mucho menores ($62.45).

### 6. Retención y segmentación RFM

- **93,358** clientes entregados; **90,557 (97.00%)** compradores de una sola vez; **2,801 (3.00%)** con 2+ pedidos.
- Los compradores recurrentes solo generan **5.51%** de los ingresos de producto.
- El **top 20%** de clientes por valor genera **56.6%** de los ingresos.

| Segmento RFM | Clientes | % clientes | Ingresos | % ingresos | Recencia prom. (días) | Frecuencia prom. |
|---|---:|---:|---:|---:|---:|---:|
| Dormant High-Spenders | 20,687 | 22.16% | $5,537,802.53 | 41.88% | 336.4 | 1.00 |
| High-Value Recent (1x) | 14,520 | 15.55% | $3,877,788.42 | 29.33% | 91.9 | 1.00 |
| Hibernating / Lost (1x) | 33,646 | 36.04% | $1,872,321.53 | 14.16% | 337.5 | 1.00 |
| Recent One-Time Buyers | 21,704 | 23.25% | $1,205,176.88 | 9.12% | 89.8 | 1.00 |
| At-Risk Repeat | 1,592 | 1.71% | $401,757.89 | 3.04% | 319.9 | 2.08 |
| Champions / Loyal Repeat | 1,209 | 1.30% | $326,650.86 | 2.47% | 89.2 | 2.15 |

**Lectura:** el negocio vive de compradores de **alto valor de una sola vez**: `Dormant High-Spenders` y `High-Value Recent (1x)` representan **37.7% de los clientes y 71.2% de los ingresos**. La base recurrente es mínima (3.0%), por lo que la mayor oportunidad está en **reactivar a los gastadores dormidos y convertir en recurrentes a los de alto valor reciente**.

### 7. Prueba de hipótesis: retraso vs. satisfacción

- **H₀:** las distribuciones de calificaciones son iguales para entregas a tiempo y entregas tarde.
- **H₁:** las distribuciones de calificaciones difieren.

Se clasificó la satisfacción con `avg_review_score` en `Negative` (≤2), `Neutral` (2–3] y `Positive` (>3–5].

| `is_late` | Negative | Neutral | Positive |
|---|---:|---:|---:|
| A tiempo (`False`) | 8,101 | 7,071 | 72,999 |
| Tarde (`True`) | 4,136 | 874 | 2,651 |

**Resultado:** χ² = **13,249.82**, p-valor ≈ **0.0000** → se rechaza H₀. Hay evidencia de asociación entre el desempeño de la entrega y la satisfacción. En el análisis por tramos de retraso, la satisfacción **cae de forma abrupta en cuanto la entrega supera la fecha estimada**. La relación es observacional, no implicación causal, y el gran tamaño de muestra hace que aun diferencias pequeñas sean significativas.

---

## Cómo reproducirlo

### 1. Requisitos

- Python 3.12+ (probado con 3.12.9)
- PostgreSQL en ejecución con una base de datos vacía (p. ej. `ecommerce_db`)

```powershell
git clone https://github.com/EdwinMejiaMarin/olist-ecommerce-case-study.git
cd olist-ecommerce-case-study
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 2. Descargar los datos

Sigue las instrucciones de [`data/README.md`](data/README.md): descarga el dataset de Kaggle y coloca los 9 CSV en `data/`.

### 3. Configurar credenciales

```powershell
Copy-Item .env.example .env
```

Edita `.env` con los datos de tu PostgreSQL local:

```dotenv
PGHOST=localhost
PGPORT=5432
PGDATABASE=ecommerce_db
PGUSER=postgres
PGPASSWORD=tu-password-local
```

### 4. Cargar los datos y crear las vistas

Desde la raíz del proyecto:

```powershell
jupyter notebook
```

1. Abre `Database_Creation.ipynb` y ejecuta todas las celdas: crea/reemplaza las 9 tablas en PostgreSQL a partir de los CSV.
2. Ejecuta `Querys.sql` en tu cliente de PostgreSQL (pgAdmin, DBeaver o `psql -U postgres -d ecommerce_db -f Querys.sql`). Al menos deben ejecutarse los bloques `CREATE OR REPLACE VIEW vw_order_summary` y `CREATE OR REPLACE VIEW vw_product_summary`; el resto del archivo contiene consultas de auditoría y KPIs.
3. Abre `Analysis.ipynb` y ejecuta todas las celdas. Los resultados y gráficos están guardados en el notebook, así que también puedes verlos directamente en GitHub sin volver a ejecutarlo.

> Importante: ambos notebooks cargan `.env` con `load_dotenv()` y usan rutas relativas (`data/`), por lo que Jupyter debe iniciarse desde la raíz del repositorio.

---

## Seguridad

- Las credenciales de PostgreSQL se leen de **variables de entorno** (`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`) cargadas desde `.env`; no hay contraseñas ni cadenas de conexión escritas en los notebooks.
- `.env` está en `.gitignore`; solo se versiona `.env.example` con valores de ejemplo.
- Los CSV crudos de `data/` también se ignoran para no inflar el repositorio.

---

## Limitaciones y siguientes pasos

- El análisis se enfoca en pedidos **entregados**; los estados `shipped`, `canceled`, `unavailable`, etc. se auditan pero no se modelan como ingresos.
- Los **ingresos de producto excluyen el flete**, que se evalúa por separado; el AOV es de producto, no el ticket total pagado.
- La tabla de **geolocalización** se carga pero no se usa en el análisis final; integrarla permitiría estimar distancias y tiempos de entrega.
- La **frecuencia de compra** es muy baja (3.0% de recompra), lo que limita la granularidad del puntaje F en RFM.
- El dataset no contiene información de promociones/campañas, por lo que la economía de promociones no puede medirse directamente.
- **Recomendaciones propuestas:** priorizar campañas de reactivación sobre `Dormant High-Spenders` y de conversión a recurrente sobre `High-Value Recent (1x)`; enfocar mejoras logísticas en RJ, BA y el Noreste; revisar flete y calidad de categorías voluminosas de hogar; y monitorear el cumplimiento de la fecha estimada como palanca directa de satisfacción.

---

## Autor

**Edwin Mejía** — [@EdwinMejiaMarin](https://github.com/EdwinMejiaMarin)
