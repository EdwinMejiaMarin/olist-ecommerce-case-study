# Caso de Estudio E-Commerce Olist

**Español** | [English](README.md)

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-Analysis-150458?logo=pandas&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Views%20%26%20KPI%20Queries-336791?logo=postgresql&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)

**Demo en vivo:** [Abrir el dashboard interactivo de Olist](https://edwinmejiamarin.github.io/olist-ecommerce-case-study/) — crecimiento de ingresos, satisfacción vs retraso de entrega, mezcla de categorías/estados y pagos (demo estático en GitHub Pages, sin instalación).

![Ingresos mensuales, AOV y crecimiento MoM de Olist](images/monthly_revenue_aov.png)

Un **caso de estudio de crecimiento, retención y experiencia del cliente** sobre el dataset público del marketplace brasileño Olist (99,441 pedidos, 2016–2018). El proyecto carga los CSV crudos en **PostgreSQL**, crea vistas analíticas en SQL y luego usa Python (pandas, matplotlib, seaborn, scipy) para KPIs ejecutivos, segmentación RFM y una prueba chi-cuadrado que relaciona retrasos de entrega con satisfacción del cliente.

---

## Problema de negocio y KPIs

Olist escaló los pedidos rápidamente, pero la dirección necesitaba claridad sobre cinco preocupaciones estructurales: compradores de una sola vez, concentración por categoría/región, entregas tardías que dañan la satisfacción, economía opaca de promociones/pagos y valor de vida del cliente poco claro.

| KPI | Definición |
|---|---|
| Ingresos entregados | `SUM(price)` en pedidos `delivered` (el flete se analiza por separado) |
| AOV | Ingresos de producto entregado / pedidos entregados |
| Tasa de retraso | Entregado después de la fecha estimada de entrega |
| Tasa de recompra | Clientes con 2+ pedidos entregados / clientes entregados |
| Satisfacción | Promedio del puntaje de reseña del pedido (1–5) |

Reglas de negocio: ingresos, AOV y satisfacción usan **solo pedidos entregados**; `is_late` = fecha real de entrega > fecha estimada; RFM usa clientes entregados con fecha de referencia = última compra + 1 día.

---

## Resultados principales

| Métrica | Valor |
|---|---:|
| Pedidos realizados / entregados | 99,441 / **96,478 (97.02%)** |
| Ingresos de producto entregado | **R$13,221,498.11** |
| Flete entregado | R$2,198,275.64 (**16.63%** de los ingresos de producto) |
| AOV (solo producto) | **R$137.04** |
| Clientes entregados | 93,358 |
| Clientes recurrentes | 2,801 (**3.00%**) |
| Puntaje promedio de reseña | **4.16 / 5** |
| Crecimiento de ingresos en 2017 | ~**9x** (ene R$111.8K → nov R$987.8K) |
| Participación top 5 / top 10 categorías | **39.83% / 62.43%** |
| Participación de SP en ingresos | **38.33%** (SP + RJ + MG = 63.4%) |
| Compradores de alto valor de una sola vez | **37.7% de los clientes, 71.2% de los ingresos** |
| Prueba retraso vs satisfacción | χ² = **13,249.82**, p < 0.0001 |

```text
data/*.csv (Olist, Kaggle)
      │  Database_Creation.ipynb  (pandas → PostgreSQL)
      ▼
PostgreSQL ecommerce_db  (9 tablas crudas)
      │  Querys.sql  (controles de calidad + 2 vistas analíticas)
      ▼
vw_order_summary / vw_product_summary
      │  Analysis.ipynb  (SQLAlchemy → pandas → KPIs, RFM, chi-cuadrado)
      ▼
Insights → recomendaciones
```

---

## Hallazgos clave y recomendaciones

### 1. El crecimiento vino del volumen de pedidos, no del tamaño de canasta

- Ene 2017 **R$111.8K** → nov 2017 **R$987.8K** (+52.4% MoM), casi **9x** en un año.
- Dic 2017 cayó **-26.5%**; 2018 se estancó en **R$0.83M–R$0.98M** por mes.
- El AOV se mantuvo plano en **R$124–R$149** (promedio R$137) y los ingresos siguieron al volumen de pedidos casi 1:1. **El crecimiento fue impulsado por volumen.**
- *Acción:* reactivar compradores dormidos en lugar de depender solo de adquisición nueva; investigar el estancamiento de 2018 con datos de cohortes y canales de marketing.

### 2. Los ingresos se concentran por categoría, estado y cliente

- Top 5 categorías = **39.83%** de los ingresos; top 10 = **62.43%**.
- **SP + RJ + MG = 63.4%** de los ingresos; SP solo = **38.33%**.
- El top 20% de clientes genera **56.6%** de los ingresos.

**Categorías de alto ingreso con satisfacción bajo el promedio (4.16):**

| Categoría | Ingresos | Pedidos | Reseña prom. | % retraso | Flete / precio |
|---|---:|---:|---:|---:|---:|
| `bed_bath_table` | R$1,023,434.76 | 9,272 | 3.92 | 8.40% | 19.72% |
| `furniture_decor` | R$711,927.69 | 6,307 | 3.95 | 8.43% | 23.65% |
| `computers_accessories` | R$888,724.61 | 6,530 | 3.99 | 7.77% | 16.20% |
| `watches_gifts` | R$1,166,176.98 | 5,495 | 4.07 | 8.28% | 8.42% |
| `housewares` | R$615,628.69 | 5,743 | 4.11 | 6.49% | 23.19% |
| `auto` | R$578,966.65 | 3,810 | 4.12 | 8.29% | 15.63% |

- *Acción:* priorizar revisiones de logística/proveedores para categorías voluminosas del hogar (`bed_bath_table`, `furniture_decor`, `housewares`), donde ratios altos de flete/precio coinciden con retrasos y puntajes más bajos.

**Geografía (principales estados):**

| Estado | Ingresos | Participación | Flete prom. | % retraso | Reseña prom. |
|---|---:|---:|---:|---:|---:|
| SP | R$5,067,633.16 | 38.33% | R$17.33 | 5.89% | 4.25 |
| RJ | R$1,759,651.13 | 13.31% | R$23.95 | 13.47% | 3.97 |
| MG | R$1,552,481.83 | 11.74% | R$23.46 | 5.61% | 4.19 |
| RS | R$728,897.47 | 5.51% | R$24.80 | 7.15% | 4.19 |
| PR | R$666,063.51 | 5.04% | R$23.49 | 5.00% | 4.24 |
| SC | R$507,012.13 | 3.83% | R$24.85 | 9.76% | 4.13 |
| BA | R$493,584.14 | 3.73% | R$29.96 | 14.04% | 3.93 |

- *Acción:* atacar **RJ y BA** (tasas de retraso 13.5% y 14.0%, reseñas bajo 4.0) y revisar subsidios de flete/selección de socios fuera del eje Sur-Sureste. PE tuvo el flete promedio más alto del top 10 (R$35.83, 22.66% del AOV).

**Pagos (pedidos entregados):** tarjeta de crédito **78.46%** del valor (3.50 cuotas en promedio), boleto 17.96%, voucher 2.22%, débito 1.35%. Los tickets con voucher son mucho más pequeños (R$62.45 vs R$162.24 con tarjeta de crédito).

### 3. La retención es la mayor palanca sin aprovechar

- **97.00%** de los clientes entregados compró solo una vez; los compradores recurrentes generan solo **5.51%** de los ingresos de producto.

| Segmento RFM | Clientes | % clientes | Ingresos | % ingresos |
|---|---:|---:|---:|---:|
| Dormant High-Spenders | 20,687 | 22.16% | R$5,537,802.53 | **41.88%** |
| High-Value Recent (1x) | 14,520 | 15.55% | R$3,877,788.42 | **29.33%** |
| Hibernating / Lost (1x) | 33,646 | 36.04% | R$1,872,321.53 | 14.16% |
| Recent One-Time Buyers | 21,704 | 23.25% | R$1,205,176.88 | 9.12% |
| At-Risk Repeat | 1,592 | 1.71% | R$401,757.89 | 3.04% |
| Champions / Loyal Repeat | 1,209 | 1.30% | R$326,650.86 | 2.47% |

- *Acción:* ejecutar **campañas de reactivación para Dormant High-Spenders** y **ofertas de segunda compra para High-Value Recent (1x)** — juntos representan 37.7% de los clientes y 71.2% de los ingresos.

### 4. La entrega tardía está fuertemente asociada con menor satisfacción

![Satisfacción por tramo de retraso](images/delivery_delay_satisfaction.png)

- Prueba chi-cuadrado de independencia: **χ² = 13,249.82, p < 0.0001** → se rechaza H₀ (el estado de entrega y la satisfacción están asociados).
- El puntaje de reseña cae de **4.32** (antes de tiempo) / **4.20** (a tiempo) a **3.77** (1–3 días tarde), **2.32** (4–7 días tarde) y **1.71** (>14 días tarde).
- *Acción:* tratar la fecha estimada de entrega como un compromiso de nivel de servicio; alertar sobre pedidos que se acercan a la fecha prometida y priorizar la gestión del desempeño de vendedores/transportistas en RJ, BA y categorías voluminosas.
- *Advertencia:* asociación observacional, no prueba de causalidad; la muestra grande hace que diferencias pequeñas sean estadísticamente significativas.

---

## Dataset

**Fuente:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Los CSV crudos (~113 MB) **no están versionados**; ver [`data/README.md`](data/README.md) para descargarlos en `data/`.

| Archivo | Filas | Descripción |
|---|---:|---|
| `olist_orders_dataset.csv` | 99,441 | Estado del pedido y fechas de compra/aprobación/entrega |
| `olist_customers_dataset.csv` | 99,441 | Cliente y estado |
| `olist_order_items_dataset.csv` | 112,650 | Líneas de pedido: producto, vendedor, precio, flete |
| `olist_order_payments_dataset.csv` | 103,886 | Método de pago, cuotas, valor |
| `olist_order_reviews_dataset.csv` | 99,224 | Puntaje y comentarios de reseña |
| `olist_products_dataset.csv` | 32,951 | Categoría y atributos de producto |
| `olist_sellers_dataset.csv` | 3,095 | Ubicación del vendedor |
| `olist_geolocation_dataset.csv` | 1,000,163 | Coordenadas (cargadas, no usadas en el análisis final) |
| `product_category_name_translation.csv` | 71 | Traducción de categorías |

---

## Modelo SQL y vistas

`Querys.sql` contiene:

1. **Auditoría de calidad de datos** — tipos de columnas, conteos, nulos, distribución de estados de pedido, fechas de entrega inconsistentes y duplicados de claves de vendedor.
2. **`vw_order_summary`** — una fila por pedido: ítems, productos, vendedores, ingresos de producto, flete, pagos, reseñas, `delivery_status` (`Not Delivered`, `Delivery Date Missing`, `On Time`, `Late`) y `delivery_days`.
3. **`vw_product_summary`** — una fila por ítem de pedido con pedido, cliente, producto, categoría traducida (fallback `Unknown`), vendedor, precio y flete.
4. **KPIs de negocio** sobre pedidos entregados (clientes únicos, ingresos, AOV, flete promedio, reseña promedio).

---

## Estructura del repositorio

```text
.
├── Analysis.ipynb           # KPIs, crecimiento, categorías, RFM, chi-cuadrado
├── Database_Creation.ipynb  # Carga data/*.csv en PostgreSQL
├── Querys.sql               # Controles de calidad, consultas KPI, vistas analíticas
├── requirements.txt
├── .env.example             # Plantilla de credenciales locales de PostgreSQL
├── .gitignore
├── data/
│   └── README.md            # Instrucciones de descarga del dataset
├── images/
│   ├── monthly_revenue_aov.png
│   └── delivery_delay_satisfaction.png
└── README.md
```

---

## Cómo reproducir

**Requisitos:** Python 3.12+ y una instancia de PostgreSQL corriendo con una base vacía (p. ej., `ecommerce_db`).

```powershell
git clone https://github.com/EdwinMejiaMarin/olist-ecommerce-case-study.git
cd olist-ecommerce-case-study
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

1. **Descargar los datos** — seguir [`data/README.md`](data/README.md) y colocar los 9 CSV en `data/`.
2. **Configurar credenciales:**

   ```powershell
   Copy-Item .env.example .env
   ```

   ```dotenv
   PGHOST=localhost
   PGPORT=5432
   PGDATABASE=ecommerce_db
   PGUSER=postgres
   PGPASSWORD=your-local-password
   ```

3. **Cargar los datos:** abrir Jupyter desde la raíz del repo y ejecutar `Database_Creation.ipynb` (crea/reemplaza las 9 tablas).
4. **Crear las vistas:** ejecutar `Querys.sql` en pgAdmin, DBeaver o `psql -U postgres -d ecommerce_db -f Querys.sql`. Como mínimo ejecutar los dos bloques `CREATE OR REPLACE VIEW`; el resto son auditorías y verificaciones de KPI.
5. **Ejecutar el análisis:** abrir `Analysis.ipynb` y correr todas las celdas. Los resultados y gráficos quedan guardados en el notebook, así que también se puede leer directamente en GitHub.

> Ambos notebooks cargan `.env` con `load_dotenv()` y usan rutas relativas `data/`, así que iniciar Jupyter desde la raíz del repositorio.

### Seguridad

- Las credenciales se leen de variables de entorno (`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`) vía `.env`; no hay contraseñas escritas en los notebooks.
- `.env` y los `data/*.csv` crudos están ignorados por git; solo se versionan `.env.example` y `data/README.md`.

---

## Limitaciones y siguientes pasos

- El análisis cubre **pedidos entregados**; los pedidos `shipped`, `canceled` y `unavailable` se auditan pero no se modelan como ingresos.
- Los ingresos de producto **excluyen el flete**, y el AOV es solo de producto, no el monto total pagado.
- La geolocalización se carga pero no se usa; integrarla permitiría análisis de tiempo de entrega basado en distancia.
- Solo **3.0%** de los clientes repite, lo que limita la granularidad de frecuencia en RFM.
- Sin datos de promociones/campañas, no se puede medir directamente la economía de promociones.
- El dataset termina en 2018 y no tiene COGS, gasto en marketing ni datos de ganancia; los resultados describen esta foto del marketplace.
- **Siguientes pasos:** modelo de propensión a churn/segunda compra, predicción de retraso de entrega, análisis de flete basado en geolocalización, seguimiento de retención por cohortes y medición de ROI de campañas.

## Autor

**Edwin Mejía** — [@EdwinMejiaMarin](https://github.com/EdwinMejiaMarin)
