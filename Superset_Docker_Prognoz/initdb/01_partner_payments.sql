-- Jadval yaratish va CSV fayldan yuklash.
-- Bu fayl datadb konteyneri BIRINCHI marta ishga tushganda avtomatik bajariladi.
-- /docker-entrypoint-initdb.d/ konteyner ichidagi papka: compose uni bizning initdb papkamizga ulaydi.

CREATE TABLE partner_payments (
    id              integer PRIMARY KEY,
    period_month    date         NOT NULL,   -- qaysi oy uchun (oyning 1-kuni)
    year            smallint     NOT NULL,
    month_num       smallint     NOT NULL,
    month_name      varchar(3)   NOT NULL,
    month_label     char(7)      NOT NULL,   -- YYYY-MM
    sheet_month     date         NOT NULL,   -- qaysi Excel varag'ida yozilgan
    partner         varchar(60)  NOT NULL,
    partner_group   varchar(20)  NOT NULL,
    payment_kind    varchar(12)  NOT NULL CHECK (payment_kind IN ('prepay','postpay','unspecified')),
    planned_amount  numeric(14,2),           -- NULL = reja kiritilmagan
    cash            numeric(14,2) NOT NULL DEFAULT 0,
    bank_transfer   numeric(14,2) NOT NULL DEFAULT 0,
    card            numeric(14,2) NOT NULL DEFAULT 0,
    paid_total      numeric(14,2) NOT NULL,  -- cash + bank_transfer + card
    balance         numeric(14,2),           -- planned_amount - paid_total
    status          varchar(15)  NOT NULL CHECK (status IN ('Paid in full','Partial','Unpaid','Overpaid','No plan')),
    pay_date        date,
    comment         text,
    source          varchar(40)  NOT NULL,   -- asl Excel katagi
    dq_flags        text,                    -- nima tuzatilgani haqida belgilar
    CONSTRAINT paid_sum_ok CHECK (paid_total = cash + bank_transfer + card)
);

-- CSV fayldan yuklash (birinchi qator sarlavha; bo'sh katak = NULL)
COPY partner_payments
FROM '/docker-entrypoint-initdb.d/partner_payments_clean.csv'
WITH (FORMAT csv, HEADER true);

-- Naqd / o'tkazma / karta ustunlarini bitta ustunga yig'adigan view
CREATE VIEW v_payments_by_method AS
SELECT id, period_month, month_label, partner, partner_group, payment_kind, status,
       'Cash' AS payment_method, cash AS amount FROM partner_payments WHERE cash <> 0
UNION ALL
SELECT id, period_month, month_label, partner, partner_group, payment_kind, status,
       'Bank transfer', bank_transfer FROM partner_payments WHERE bank_transfer <> 0
UNION ALL
SELECT id, period_month, month_label, partner, partner_group, payment_kind, status,
       'Card', card FROM partner_payments WHERE card <> 0;
