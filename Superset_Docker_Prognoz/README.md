# Hamkorlar tushumi: Superset dashboard + avtomatik prognoz

Bu papka `DataScience_DataAnalytics` repozitoriyasining bir qismi. Hamkorlardan tushgan to'lovlar (Excel) tozalanib
PostgreSQL ga yuklanadi. Python servisi har soatda keyingi oy uchun to'lov prognozini hisoblab, shu bazaga yozadi.
Apache Superset dashboardda fakt va prognozni birga ko'rsatadi. Hammasi Docker da ishlaydi.

## Arxitektura

```mermaid
flowchart LR
    C[initdb: CSV + SQL] --> D
    subgraph Docker
        D[(datadb: PostgreSQL)]
        P[predictor: Python + scikit-learn] -- o'qiydi: partner_payments --> D
        P -- yozadi: payment_forecast, forecast_runs --> D
        S[superset] -- dataset --> D
        S --- M[(metadb)]
    end
    U[Brauzer :8088] --> S
    B[DBeaver :5434] --> D
```

## Ishga tushirish

Kerak: Docker Desktop va Git.

```powershell
git clone https://github.com/DildorakhonEshmurodova/DataScience_DataAnalytics.git
cd DataScience_DataAnalytics\Superset_Docker_Prognoz
docker compose up -d --build
```

| Nima | Manzil | Login |
|---|---|---|
| Superset | http://localhost:8088 | admin / admin |
| PostgreSQL (DBeaver uchun) | localhost:5434, baza `partners` | partner_user / partner_pass |

Prognozni kuzatish: `docker compose logs -f predictor`. Demo uchun har 60 soniyada:

```powershell
$env:PREDICT_EVERY_SECONDS = 60
docker compose up -d predictor
```

To'xtatish: `docker compose stop`. Dashboard larni ham o'chirish: `docker compose down -v`.

## Fayllar

| Yo'l | Nima |
|---|---|
| `docker-compose.yml` | 4 servis: metadb, datadb, predictor, superset |
| `Dockerfile`, `superset_config.py` | Superset image (PostgreSQL drayveri bilan) va sozlamalari |
| `initdb/01_partner_payments.sql` | jadval yaratish, CSV dan yuklash, `v_payments_by_method` view |
| `initdb/partner_payments_clean.csv` | Excel dan tozalangan ma'lumot (151 qator) |
| `predictor/forecast.py` | prognoz mantiqi (model, backtest) |
| `predictor/predict.py` | bazadan o'qish, natijani yozish, avtomatik takrorlash |
| `predictor/schema.sql` | `forecast_runs`, `payment_forecast` jadvallari va view lar |
| `predictor/test_forecast.py` | oddiy test: `python test_forecast.py` |

## Prognoz qanday ishlaydi

- **Nimani bashorat qiladi:** har bir faol hamkorning keyingi oydagi oldindan-to'lovi (prepay).
- **Model:** `LinearRegression(lag1, avg3)`: oldingi oy to'lovi va oxirgi 3 oy o'rtachasidan keyingi oyni topadi.
  Fakt kiritilmagan oylar (Iyun) o'rgatishdan chiqarib tashlanadi.
- **Tekshiruv (backtest):** oxirgi oy yashiriladi, model oldingi oylarda o'rgatiladi, xato (MAE) oddiy
  3 oylik o'rtacha bilan solishtiriladi. Natija `forecast_runs` jadvalida.
- **Cheklov:** o'rgatish uchun atigi 42 ta qator bor va model oddiy o'rtachadan sezilarli yaxshi emas
  (MAE ~0,66 mln ikkalasida). Natija taxminiy.
- **Avtomatik:** `predictor` konteyneri ishga tushganda va keyin har `PREDICT_EVERY_SECONDS` soniyada hisoblaydi.

## Superset da

Database Connections: host `datadb`, port `5432`, baza `partners`, foydalanuvchi `partner_user`.
Datasetlar: `partner_payments`, `v_payment_forecast_latest`, `v_prepay_actual_vs_forecast`, `forecast_runs`.
