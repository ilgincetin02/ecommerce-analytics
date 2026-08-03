"""
load_data.py — Olist CSV dosyalarını PostgreSQL'e yükler.

Kullanım:
    1) Kaggle'dan veri setini indirin:
       https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
       (Kaggle hesabıyla "Download" butonuna basmanız yeterli — API key gerekmez)
    2) İndirilen .csv dosyalarını bu projedeki data/ klasörüne çıkarın.
    3) Postgres'in ayakta olduğundan emin olun:  docker compose up -d postgres
    4) Bu betiği çalıştırın:  python python/load_data.py
"""

import os
import sys
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, text

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"

DB_URL = os.environ.get(
    "DATABASE_URL",
    "postgresql+psycopg2://analytics:analytics_dev_password@localhost:5432/ecommerce",
)

# (csv_dosya_adi, hedef_tablo, {orijinal_kolon: yeni_kolon, ...})
FILES = [
    ("olist_customers_dataset.csv", "raw.customers", {}),
    ("olist_sellers_dataset.csv", "raw.sellers", {}),
    (
        "product_category_name_translation.csv",
        "raw.product_category_translation",
        {},
    ),
    (
        "olist_products_dataset.csv",
        "raw.products",
        {
            "product_name_lenght": "product_name_length",
            "product_description_lenght": "product_description_length",
        },
    ),
    ("olist_orders_dataset.csv", "raw.orders", {}),
    ("olist_order_items_dataset.csv", "raw.order_items", {}),
    ("olist_order_payments_dataset.csv", "raw.order_payments", {}),
    ("olist_order_reviews_dataset.csv", "raw.order_reviews", {}),
    ("olist_geolocation_dataset.csv", "raw.geolocation", {}),
]

TIMESTAMP_COLS = {
    "raw.orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "raw.order_items": ["shipping_limit_date"],
    "raw.order_reviews": ["review_creation_date", "review_answer_timestamp"],
}


def check_files():
    missing = [f for f, _, _ in FILES if not (DATA_DIR / f).exists()]
    if missing:
        print("❌ Eksik CSV dosyaları bulundu, data/ klasörüne ekleyin:")
        for m in missing:
            print(f"   - {m}")
        print(
            "\nKaggle'dan indirin: "
            "https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce"
        )
        sys.exit(1)


def load():
    check_files()
    engine = create_engine(DB_URL)

    with engine.begin() as conn:
        conn.execute(text("SET search_path TO raw, public"))

    for filename, table, renames in FILES:
        path = DATA_DIR / filename
        print(f"→ {filename}  →  {table}")

        df = pd.read_csv(path)
        if renames:
            df = df.rename(columns=renames)

        schema, table_name = table.split(".")
        ts_cols = TIMESTAMP_COLS.get(table, [])
        for col in ts_cols:
            if col in df.columns:
                df[col] = pd.to_datetime(df[col], errors="coerce")

        df.to_sql(
            table_name,
            engine,
            schema=schema,
            if_exists="append",
            index=False,
            method="multi",
            chunksize=5000,
        )
        print(f"   ✅ {len(df):,} satır yüklendi")

    print("\n✅ Tüm veriler yüklendi.")


if __name__ == "__main__":
    load()
