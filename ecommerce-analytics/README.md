# E-Ticaret Müşteri Analitiği ve Talep Tahmin Platformu

Gerçek bir e-ticaret veri seti (Olist, Brezilya, 2016–2018, ~100K sipariş) üzerinde uçtan uca bir
veri analizi vaka çalışması: SQL ile iş sorularının cevaplanması, müşteri segmentasyonu (RFM +
kohort), bir A/B test simülasyonu, talep tahmini ve bunların tek bir Metabase panosunda
görselleştirilmesi.

**Veri kaynağı:** [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0)

## Neden bu proje

Parça parça küçük demolar yerine, gerçek bir şirketin analitik ekibinin sorabileceği soruları
baştan sona takip eden tek bir vaka çalışması: veri modelleme → SQL analizi → istatistiksel
düşünme → makine öğrenmesi (tahmin) → karar destek (dashboard).

## Mimari

```
CSV (Kaggle) → PostgreSQL (Docker) → SQL analizleri + Python (pandas/scipy/Prophet) → Metabase
```

## Kurulum

### Gereksinimler
- Docker & Docker Compose
- Python 3.10+

### Adımlar

```bash
# 1) Veritabanını ayağa kaldır (şema otomatik oluşturulur, sql/schema.sql'i çalıştırır)
docker compose up -d postgres

# 2) Python bağımlılıklarını kur
python -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt

# 3) Veri setini indirin ve data/ klasörüne çıkarın
#    https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

# 4) Veriyi yükle
python python/load_data.py

# 5) Metabase'i başlat
docker compose up -d metabase
# → http://localhost:3000  (ilk açılışta hesap oluşturup Admin > Databases > Add Database
#   ile Postgres'e bağlanın: host=postgres, port=5432, db=ecommerce, user=analytics,
#   password=analytics_dev_password)
```

## Proje Aşamaları

| Aşama | İçerik | Klasör |
|---|---|---|
| 0 — Veri Modeli | Şema, FK'ler, veri kalitesi kontrolü | `sql/schema.sql`, `docs/` |
| 1 — SQL Analizi | 15-20 iş sorusu, bulgu yorumlarıyla | `sql/business_questions.sql`, `reports/01_sql_insights.md` |
| 2 — Müşteri Segmentasyonu | RFM skorlama + kohort/retention analizi | `python/rfm_segmentation.py`, `python/cohort_analysis.py` |
| 3 — A/B Test Simülasyonu | Güç analizi, anlamlılık testi, pratik vs istatistiksel anlamlılık | `python/ab_test_simulation.py` |
| 4 — Talep Tahmini | Prophet ile 3 aylık tahmin, backtesting (MAPE/RMSE) | `python/demand_forecast.py` |
| 5 — Dashboard | Metabase panosu | `dashboard/` |

Her aşamanın detaylı bulguları `reports/` altındaki ilgili markdown dosyasında.

## Proje Yapısı

```
├── docker-compose.yml         # Postgres + Metabase
├── requirements.txt
├── sql/
│   ├── schema.sql              # Tablo tanımları (otomatik çalışır, docker-entrypoint-initdb.d)
│   └── business_questions.sql  # Faz 1 SQL sorguları
├── python/
│   ├── load_data.py             # CSV → Postgres yükleme
│   ├── rfm_segmentation.py
│   ├── cohort_analysis.py
│   ├── ab_test_simulation.py
│   └── demand_forecast.py
├── reports/                    # Her fazın bulgu raporu (markdown)
├── dashboard/                   # Metabase ekran görüntüleri
├── docs/                        # ER diyagramı vb.
└── data/                        # Ham CSV'ler (gitignore'da, siz indirirsiniz)
```

## Lisans

Kod MIT lisansı iledir. Veri seti Kaggle'ın kendi lisansına (CC BY-NC-SA 4.0) tabidir — bu
depoya dahil edilmemiştir, kullanıcı kendisi indirir.
