SELECT COUNT(*) FROM aml_transaction_db.aml_transactions;
USE aml_transaction_db;
DESCRIBE aml_transactions;
CREATE DATABASE IF NOT EXISTS aml_transaction_db;
CREATE TABLE aml_transactions (
    Time TIME,
    Date DATE,
    Sender_account BIGINT,
    Receiver_account BIGINT,
    Amount DECIMAL(15, 2),
    Payment_currency VARCHAR(15),
    Received_currency VARCHAR(15),
    Sender_bank_location VARCHAR(50),
    Receiver_bank_location VARCHAR(50),
    Payment_type VARCHAR(50),
    Is_laundering INT,
    Laundering_type VARCHAR(100)
);

-- ============================================================================
-- AML Portfolio Risk Dashboard (SAML-D) — Analytical Problem Statements
-- ============================================================================
-- Question 1 (Page 1: Executive Triage -> fact_typology_triage)
-- Which laundering typologies create the widest mismatch between alert volume
-- and dollar exposure, and how should they be grouped into Tier 1 (High),
-- Tier 2 (Medium), and Tier 3 (High-Count / Lower-Dollar) triage queues?

select Is_laundering, Laundering_type, Round(SUM(Amount),2) total_amount, count(*) as tx_count
from aml_transactions
group by Is_laundering, Laundering_type
order by Is_laundering desc,count(*) DESC;

-- Question 2 (Page 2: Rails, FX & Corridors -> fact_corridor_friction)
-- How do average flagged ticket sizes compare against normal baseline tickets
-- across cross-border vs. domestic and currency-matched vs. mismatch corridors?

select Payment_type, Payment_currency, count(*) total_txs, ROUND(sum(CASE WHEN Is_Laundering = 1 THEN 1 ELSE 0 END),2) flagged_txs, ROUND(sum(CASE WHEN Is_laundering =1 THEN Amount ELSE 0 END),2) flagged_amount, 
ROUND(
        (SUM(CASE WHEN Is_Laundering = 1 THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(*), 0), 
        2
    ) AS laundering_rate_pct
from aml_transactions
group by Payment_type, Payment_currency
ORDER BY flagged_amount DESC;

-- Question 3 (Page 2: Rails, FX & Corridors -> fact_corridor_friction)
-- Which payment corridors exhibit the highest laundering rate (%), and does
-- global ranking change when corridors are compared side by side?

SELECT
    CASE
        WHEN Sender_bank_location <> Receiver_bank_location THEN 'Cross-Border'
        ELSE 'Domestic'
    END AS location_type,
    CASE
        WHEN Payment_currency <> Received_currency THEN 'Currency-Mismatch'
        ELSE 'Same-Currency'
    END AS currency_type,
    ROUND(AVG(CASE WHEN Is_laundering = 1 THEN Amount ELSE NULL END), 2) AS avg_flagged_amount,
    ROUND(AVG(CASE WHEN Is_laundering = 0 THEN Amount ELSE NULL END), 2) AS avg_normal_amount,
    COUNT(*) AS total_txs,
    SUM(CASE WHEN Is_laundering = 1 THEN 1 ELSE 0 END) AS flagged_txs,
    ROUND(
        (SUM(CASE WHEN Is_laundering = 1 THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(*), 0),
        2
    ) AS laundering_rate_pct
FROM aml_transactions
GROUP BY location_type, currency_type
ORDER BY laundering_rate_pct DESC;

-- Question 4 (Page 2: Rails, FX & Corridors -> fact_channel_currency)
-- Where is flagged dollar exposure concentrated across payment rails
-- (ACH, Cash Deposit, Cash Withdrawal, Cheque, Credit card, Cross-border,
-- Debit card) and top currencies (e.g., UK pounds, Swiss franc, Dirham)?

select 
HOUR(Time) AS tx_hour,
count(*) total_txs,
ROUND(sum(CASE WHEN Is_Laundering = 1 THEN 1 ELSE 0 END),2) flagged_txs,
ROUND((SUM(CASE WHEN Is_Laundering = 1 THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(*), 0), 2) AS laundering_rate_pct,
ROUND(SUM(CASE WHEN Is_laundering = 1 THEN Amount ELSE 0 END), 2) AS flagged_amount
from aml_transactions
GROUP BY tx_hour
ORDER BY tx_hour ASC;

-- Question 5 (Page 3: Velocity & Top Senders -> fact_hourly_velocity & fact_top_senders)
-- During which hours of the day (00:00-23:00) does flagged transaction volume
-- spike, and which individual sender accounts represent the top 10 dollar
-- exposures (with transaction counts and distinct receiver spread)?

SELECT
    Sender_account,
    COUNT(*) AS flagged_txs,
    ROUND(SUM(Amount), 2) AS flagged_amount,
    COUNT(DISTINCT Receiver_account) AS distinct_receivers
FROM aml_transactions
WHERE Is_laundering = 1
GROUP BY Sender_account
ORDER BY flagged_txs DESC, flagged_amount DESC
LIMIT 10;

-- Question 6
SELECT
    Laundering_type,
    COUNT(*) AS flagged_txs,
    ROUND(SUM(Amount), 2) AS flagged_amount,
    ROUND(AVG(Amount), 2) AS avg_flagged_amount,
    CASE
        WHEN SUM(Amount) >= 50000000 THEN 'Tier 1: High Exposure'
        WHEN SUM(Amount) >= 5000000 THEN 'Tier 2: Medium Exposure'
        ELSE 'Tier 3: High-Count / Lower-Dollar'
    END AS triage_tier
FROM aml_transactions
WHERE Is_laundering = 1
GROUP BY Laundering_type
ORDER BY flagged_amount DESC;

-- ============================================================================