# Datos — Olist Brazilian E-Commerce

Los CSV originales (~113 MB en total) **no se versionan en este repositorio** porque Git no está pensado para almacenar datasets pesados. Descárgalos desde Kaggle y colócalos en esta carpeta:

**Fuente:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle: `olistbr/brazilian-ecommerce`)

Descomprime el ZIP y deja los archivos directamente en `data/` con estos nombres:

| Archivo | Filas aprox. |
|---|---:|
| `olist_customers_dataset.csv` | 99,441 |
| `olist_geolocation_dataset.csv` | 1,000,163 |
| `olist_order_items_dataset.csv` | 112,650 |
| `olist_order_payments_dataset.csv` | 103,886 |
| `olist_order_reviews_dataset.csv` | 99,224 |
| `olist_orders_dataset.csv` | 99,441 |
| `olist_products_dataset.csv` | 32,951 |
| `olist_sellers_dataset.csv` | 3,095 |
| `product_category_name_translation.csv` | 71 |

Con los archivos en su sitio, ejecuta `Database_Creation.ipynb` desde la raíz del proyecto para cargarlos en PostgreSQL.
