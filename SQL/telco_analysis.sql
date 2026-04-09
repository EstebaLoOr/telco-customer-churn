CREATE TABLE customers_clean LIKE customers_dirty;
INSERT INTO customers_clean SELECT * FROM customers_dirty;

CREATE TABLE feedback_clean LIKE feedback_dirty;
INSERT INTO feedback_clean SELECT * FROM feedback_dirty;

/*
LIMPIEZA DE DATOS (DATA CLEANING)
*/
-- Conteo de celdas vacias y nulls en customers_clean con el propósito de identificar problemas
SELECT
	SUM(CASE WHEN customer_id IS NULL OR TRIM(customer_id) = '' THEN 1 ELSE 0 END) AS blank_or_null_customer_id,
    SUM(CASE WHEN gender IS NULL OR TRIM(gender) = '' THEN 1 ELSE 0 END) AS blank_or_null_gender,
    SUM(CASE WHEN senior_citizen IS NULL OR TRIM(senior_citizen) = '' THEN 1 ELSE 0 END) AS blank_or_null_senior_citizen,
    SUM(CASE WHEN partner IS NULL OR TRIM(partner) = '' THEN 1 ELSE 0 END) AS blank_or_null_partner,
    SUM(CASE WHEN dependents IS NULL OR TRIM(dependents) = '' THEN 1 ELSE 0 END) AS blank_or_null_dependents,
    SUM(CASE WHEN tenure IS NULL OR TRIM(tenure) = '' THEN 1 ELSE 0 END) AS blank_or_null_tenure,
    SUM(CASE WHEN phone_service IS NULL OR TRIM(phone_service) = '' THEN 1 ELSE 0 END) AS blank_or_null_phone_service,
    SUM(CASE WHEN multiple_lines IS NULL OR TRIM(multiple_lines) = '' THEN 1 ELSE 0 END) AS blank_or_null_multiple_lines,
    SUM(CASE WHEN internet_service IS NULL OR TRIM(internet_service) = '' THEN 1 ELSE 0 END) AS blank_or_null_internet_service,
    SUM(CASE WHEN online_security IS NULL OR TRIM(online_security) = '' THEN 1 ELSE 0 END) AS blank_or_null_online_security,
    SUM(CASE WHEN online_backup IS NULL OR TRIM(online_backup) = '' THEN 1 ELSE 0 END) AS blank_or_null_online_backup,
    SUM(CASE WHEN device_protection IS NULL OR TRIM(device_protection) = '' THEN 1 ELSE 0 END) AS blank_or_null_device_protection,
    SUM(CASE WHEN device_protection IS NULL OR TRIM(device_protection) = '' THEN 1 ELSE 0 END) AS blank_or_device_protection,
    SUM(CASE WHEN tech_support IS NULL OR TRIM(tech_support) = '' THEN 1 ELSE 0 END) AS blank_or_null_tech_support,
    SUM(CASE WHEN streaming_tv IS NULL OR TRIM(streaming_tv) = '' THEN 1 ELSE 0 END) AS blank_or_null_streaming_tv,
    SUM(CASE WHEN streaming_movies IS NULL OR TRIM(streaming_movies) = '' THEN 1 ELSE 0 END) AS blank_or_null_streaming_movies,
    SUM(CASE WHEN contract IS NULL OR TRIM(contract) = '' THEN 1 ELSE 0 END) AS blank_or_null_contract,
    SUM(CASE WHEN paperless_billing IS NULL OR TRIM(paperless_billing) = '' THEN 1 ELSE 0 END) AS blank_or_null_paperless_billing,
    SUM(CASE WHEN payment_method IS NULL OR TRIM(payment_method) = '' THEN 1 ELSE 0 END) AS blank_or_null_payment_method,
    SUM(CASE WHEN monthly_charges IS NULL OR TRIM(monthly_charges) = '' THEN 1 ELSE 0 END) AS blank_or_null_monthly_charges,
    SUM(CASE WHEN total_charges IS NULL OR TRIM(total_charges) = '' THEN 1 ELSE 0 END) AS blank_or_null_total_charges,
    SUM(CASE WHEN churn IS NULL OR TRIM(churn) = '' THEN 1 ELSE 0 END) AS churn
FROM customers_clean;

-- Conteo de celdas vacias y nulls en feedback_clean para identificar posibles errores
SELECT
	SUM(CASE WHEN customer_id IS NULL OR TRIM(customer_id) = '' THEN 1 ELSE 0 END) AS blank_or_null_customer_id,
    SUM(CASE WHEN customer_feedback IS NULL OR TRIM(customer_feedback) = '' THEN 1 ELSE 0 END) AS blank_or_null_customer_feedback
FROM feedback_clean;

-- Conteo de duplicados en customers_clean para asegurar integridad del dataset (antes de limpieza)
WITH repeated_columns_customers AS (
	SELECT 
		*,
		ROW_NUMBER() 
		OVER(
			PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn
            ORDER BY customer_id
			) AS ranking
	FROM customers_clean
)
SELECT COUNT(*)
FROM repeated_columns_customers
WHERE ranking > 1;

-- Visualización de duplicados en customers_clean para confirmación visual (antes de limpieza)
WITH repeated_columns_customers AS (
	SELECT 
		*,
		ROW_NUMBER() 
		OVER(
			PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn
            ORDER BY customer_id
			) AS ranking
	FROM customers_clean
)
SELECT *
FROM repeated_columns_customers
WHERE ranking > 1;

-- Conteo de duplicados en feedback_clean para calcular el procentaje del total que se eliminará (antes de limpieza)
WITH repeated_columns_feedback AS (
	SELECT 
		*,
		ROW_NUMBER() 
		OVER(
			PARTITION BY customer_id, customer_feedback
            ORDER BY customer_id
			) AS ranking
	FROM feedback_clean
)
SELECT COUNT(*)
FROM repeated_columns_feedback
WHERE ranking > 1;

-- Visualización de las filas duplicadas en feedback_clean para confirmación visual (antes de limpieza)
WITH repeated_columns_feedback AS (
	SELECT 
		*,
		ROW_NUMBER() 
		OVER(
			PARTITION BY customer_id, customer_feedback
            ORDER BY customer_id
			) AS ranking
	FROM feedback_clean
)
SELECT *
FROM repeated_columns_feedback
WHERE ranking > 1;

-- Convertir valores vacíos ('') a NULL en customer_id para estandarizar datos faltantes
-- Se convierten strings vacíos ('') a NULL en customer_id
UPDATE customers_clean
SET customer_id = NULL
WHERE customer_id = '';

-- ¡IMPORTANTE!: Opté por crear una nueva tabla llamada final_dataset como solución más optima a las 146 celdas vacías (representaban menos del 5% del dataset total) que tenía la columna customer_id de customers_clean
CREATE TABLE final_dataset AS
SELECT 
	c.*,
    f.customer_feedback
FROM customers_clean c
INNER JOIN feedback_clean f
	ON c.customer_id = f.customer_id;

-- Nueva tabla con 7178 filas    
SELECT COUNT(*)
FROM final_dataset;

-- Conteo de duplicados en la tabla final_dataset
WITH duplicate_rows AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(
        PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn, customer_feedback
        ORDER BY customer_id
        ) AS ranking
FROM final_dataset
)
SELECT COUNT(*)
FROM duplicate_rows
WHERE ranking > 1;

-- Confirmación visual de las filas duplicadas en la tabla final_dataset
WITH duplicate_rows AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(
        PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn, customer_feedback
        ORDER BY customer_id
        ) AS ranking
FROM final_dataset
)
SELECT *
FROM duplicate_rows
WHERE ranking > 1;

-- ¡IMPORTANTE!: Creé una nueva tabla llamada final_dataset_dedup sin los duplicados
CREATE TABLE final_dataset_dedup AS 
WITH duplicate_rows AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(
        PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn, customer_feedback
        ORDER BY customer_id
        ) AS ranking
FROM final_dataset
)
SELECT *
FROM duplicate_rows
WHERE ranking = 1;

-- Eliminar columna "ranking" ya que no es necesaria
ALTER TABLE final_dataset_dedup
DROP COLUMN ranking;

-- Comprobación que duplicados en final_dataset_dedup = 0
WITH duplicate_rows AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(
        PARTITION BY customer_id, gender, senior_citizen, partner, dependents, tenure, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies, contract, paperless_billing, payment_method, monthly_charges, total_charges, churn, customer_feedback
        ORDER BY customer_id
        ) AS ranking
FROM final_dataset_dedup
)
SELECT COUNT(*)
FROM duplicate_rows
WHERE ranking > 1;

SELECT 
	customer_id, 
    COUNT(*) AS total
FROM final_dataset_dedup
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Corregir ('') y cambiarlos por NULL para evitar errores en los próximos análisis
UPDATE final_dataset_dedup
SET senior_citizen = NULL
WHERE TRIM(senior_citizen) = '';

UPDATE final_dataset_dedup
SET total_charges = NULL
WHERE TRIM(total_charges) = '';

-- Corregir el data type de las columnas y cambiarlas por los correctos
ALTER TABLE final_dataset_dedup
MODIFY COLUMN senior_citizen INT;

ALTER TABLE final_dataset_dedup
MODIFY COLUMN tenure INT;

ALTER TABLE final_dataset_dedup
MODIFY COLUMN monthly_charges DECIMAL(10, 2),  
MODIFY COLUMN total_charges DECIMAL(10, 2);

-- Calcular el "lenght" de cada columna para un VARCHAR más exacto
SELECT 
	MAX(LENGTH(customer_id)),
    MAX(LENGTH(gender)),
    MAX(LENGTH(partner)),
    MAX(LENGTH(dependents)),
    MAX(LENGTH(phone_service)),
    MAX(LENGTH(multiple_lines)),
    MAX(LENGTH(internet_service)),
    MAX(LENGTH(online_security)),
    MAX(LENGTH(online_backup)),
    MAX(LENGTH(device_protection)),
    MAX(LENGTH(tech_support)),
    MAX(LENGTH(streaming_tv)),
    MAX(LENGTH(streaming_movies)),
    MAX(LENGTH(contract)),
    MAX(LENGTH(paperless_billing)),
    MAX(LENGTH(payment_method)),
    MAX(LENGTH(churn))
FROM final_dataset_dedup;

ALTER TABLE final_dataset_dedup
MODIFY COLUMN customer_id VARCHAR(15),
MODIFY COLUMN gender VARCHAR(15),
MODIFY COLUMN partner VARCHAR(15),
MODIFY COLUMN dependents VARCHAR(15),
MODIFY COLUMN phone_service VARCHAR(15),
MODIFY COLUMN multiple_lines VARCHAR(25),
MODIFY COLUMN internet_service VARCHAR(25),
MODIFY COLUMN online_security VARCHAR(25),
MODIFY COLUMN online_backup VARCHAR(25),
MODIFY COLUMN device_protection VARCHAR(25),
MODIFY COLUMN tech_support VARCHAR(25),
MODIFY COLUMN streaming_tv VARCHAR(25),
MODIFY COLUMN streaming_movies VARCHAR(25),
MODIFY COLUMN contract VARCHAR(25),
MODIFY COLUMN paperless_billing VARCHAR(15),
MODIFY COLUMN payment_method VARCHAR(55),
MODIFY COLUMN churn VARCHAR(15);

-- Rangos por columna en caso de que haya números que salgan de lo normal
SELECT 
	MAX(senior_citizen) AS max_citizen,
    MIN(senior_citizen) AS min_citizen,
    MAX(tenure) AS max_tenure,
    MIN(tenure) AS min_tenure,
    MAX(monthly_charges) AS max_monthly_charges,
    MIN(monthly_charges) AS min_monthly_charges,
    MAX(total_charges) AS max_total_charges,
    MIN(total_charges) AS min_total_charges
FROM final_dataset_dedup;

-- Identificar Outliers de manera visual
SELECT *
FROM final_dataset_dedup
ORDER BY monthly_charges DESC
LIMIT 10;

SELECT *
FROM final_dataset_dedup
ORDER BY total_charges DESC
LIMIT 10;

-- Identificar número de variables en caso de que alla algunas que desentonen de la columna
SELECT 
	COUNT(DISTINCT customer_id),
    COUNT(DISTINCT gender),
    COUNT(DISTINCT partner),
    COUNT(DISTINCT dependents),
    COUNT(DISTINCT phone_service),
    COUNT(DISTINCT multiple_lines),
    COUNT(DISTINCT internet_service),
    COUNT(DISTINCT online_security),
    COUNT(DISTINCT online_backup),
    COUNT(DISTINCT device_protection),
    COUNT(DISTINCT tech_support),
    COUNT(DISTINCT streaming_tv),
    COUNT(DISTINCT streaming_movies),
    COUNT(DISTINCT contract),
    COUNT(DISTINCT paperless_billing),
    COUNT(DISTINCT payment_method),
    COUNT(DISTINCT churn)
FROM final_dataset_dedup;

SELECT DISTINCT gender
FROM final_dataset_dedup;

SELECT DISTINCT internet_service
FROM final_dataset_dedup;

SELECT DISTINCT multiple_lines
FROM final_dataset_dedup;

SELECT DISTINCT online_security
FROM final_dataset_dedup;

SELECT DISTINCT online_backup
FROM final_dataset_dedup;

SELECT DISTINCT device_protection
FROM final_dataset_dedup;

SELECT DISTINCT tech_support
FROM final_dataset_dedup;

SELECT DISTINCT streaming_tv
FROM final_dataset_dedup;

SELECT DISTINCT streaming_movies
FROM final_dataset_dedup;

SELECT DISTINCT contract
FROM final_dataset_dedup;

SELECT DISTINCT payment_method
FROM final_dataset_dedup;

-- Corrección de valores incorrecto en distintas columnas
UPDATE final_dataset_dedup
SET multiple_lines = 'no'
WHERE multiple_lines = 'no phone service';

UPDATE final_dataset_dedup
SET online_security = 'no'
WHERE online_security = 'no internet service';

UPDATE final_dataset_dedup
SET online_backup = 'no'
WHERE online_backup = 'no internet service';

UPDATE final_dataset_dedup
SET device_protection = 'no'
WHERE device_protection = 'no internet service';

UPDATE final_dataset_dedup
SET tech_support = 'no'
WHERE tech_support = 'no internet service';

UPDATE final_dataset_dedup
SET streaming_tv = 'no'
WHERE streaming_tv = 'no internet service';

UPDATE final_dataset_dedup
SET streaming_movies = 'no'
WHERE streaming_movies = 'no internet service';

-- Asegurarme de que las columnas tengan TRIM en caso de que haya alguna que no lo tenga
UPDATE final_dataset_dedup
SET 
    customer_id = TRIM(customer_id),
    gender = TRIM(gender),
    partner = TRIM(partner),
    dependents = TRIM(dependents),
    phone_service = TRIM(phone_service),
    multiple_lines = TRIM(multiple_lines),
    internet_service = TRIM(internet_service),
    online_security = TRIM(online_security),
    online_backup = TRIM(online_backup),
    device_protection = TRIM(device_protection),
    tech_support = TRIM(tech_support),
    streaming_tv = TRIM(streaming_tv),
    streaming_movies = TRIM(streaming_movies),
    contract = TRIM(contract),
    paperless_billing = TRIM(paperless_billing),
    payment_method = TRIM(payment_method),
    churn = TRIM(churn),
    customer_feedback = TRIM(customer_feedback);

-- Se estandarizó el texto convirtiendo todas las columnas a minúsculas    
    UPDATE final_dataset_dedup
SET 
    gender = LOWER(gender),
    partner = LOWER(partner),
    dependents = LOWER(dependents),
    phone_service = LOWER(phone_service),
    multiple_lines = LOWER(multiple_lines),
    internet_service = LOWER(internet_service),
    online_security = LOWER(online_security),
    online_backup = LOWER(online_backup),
    device_protection = LOWER(device_protection),
    tech_support = LOWER(tech_support),
    streaming_tv = LOWER(streaming_tv),
    streaming_movies = LOWER(streaming_movies),
    contract = LOWER(contract),
    paperless_billing = LOWER(paperless_billing),
    payment_method = LOWER(payment_method),
    churn = LOWER(churn),
    customer_feedback = LOWER(customer_feedback);

-- Se comprobó la lógica de las columnas donde alguién que no cuenta con servicio telefónico por alguna razón tiene a su vez contratadas múltiples línea telefónicas    
SELECT *
FROM final_dataset_dedup
WHERE phone_service = 'no' AND multiple_lines = 'yes';

-- Se comprobó la lógica de que alguien sin servicio de internet no tenga servicios extras asociados al mismo
SELECT *
FROM final_dataset_dedup
WHERE internet_service = 'no'
	AND (online_security = 'yes' OR
		online_backup = 'yes' OR
		device_protection = 'yes' OR
        tech_support = 'yes' OR 
        streaming_tv = 'yes' OR 
        streaming_movies = 'yes');
        
SELECT *
FROM final_dataset_dedup
WHERE phone_service = 'yes'
AND multiple_lines NOT IN ('yes', 'no');

-- Se comprobó de que la tabla esté limpieza, sin errores de celdas vacías o NULL
SELECT
	SUM(CASE WHEN customer_id IS NULL OR TRIM(customer_id) = '' THEN 1 ELSE 0 END) AS blank_or_null_customer_id,
    SUM(CASE WHEN gender IS NULL OR TRIM(gender) = '' THEN 1 ELSE 0 END) AS blank_or_null_gender,
    SUM(CASE WHEN senior_citizen IS NULL THEN 1 ELSE 0 END) AS blank_or_null_senior_citizen,
    SUM(CASE WHEN partner IS NULL OR TRIM(partner) = '' THEN 1 ELSE 0 END) AS blank_or_null_partner,
    SUM(CASE WHEN dependents IS NULL OR TRIM(dependents) = '' THEN 1 ELSE 0 END) AS blank_or_null_dependents,
    SUM(CASE WHEN tenure IS NULL THEN 1 ELSE 0 END) AS blank_or_null_tenure,
    SUM(CASE WHEN phone_service IS NULL OR TRIM(phone_service) = '' THEN 1 ELSE 0 END) AS blank_or_null_phone_service,
    SUM(CASE WHEN multiple_lines IS NULL OR TRIM(multiple_lines) = '' THEN 1 ELSE 0 END) AS blank_or_null_multiple_lines,
    SUM(CASE WHEN internet_service IS NULL OR TRIM(internet_service) = '' THEN 1 ELSE 0 END) AS blank_or_null_internet_service,
    SUM(CASE WHEN online_security IS NULL OR TRIM(online_security) = '' THEN 1 ELSE 0 END) AS blank_or_null_online_security,
    SUM(CASE WHEN online_backup IS NULL OR TRIM(online_backup) = '' THEN 1 ELSE 0 END) AS blank_or_null_online_backup,
    SUM(CASE WHEN device_protection IS NULL OR TRIM(device_protection) = '' THEN 1 ELSE 0 END) AS blank_or_null_device_protection,
    SUM(CASE WHEN device_protection IS NULL OR TRIM(device_protection) = '' THEN 1 ELSE 0 END) AS blank_or_device_protection,
    SUM(CASE WHEN tech_support IS NULL OR TRIM(tech_support) = '' THEN 1 ELSE 0 END) AS blank_or_null_tech_support,
    SUM(CASE WHEN streaming_tv IS NULL OR TRIM(streaming_tv) = '' THEN 1 ELSE 0 END) AS blank_or_null_streaming_tv,
    SUM(CASE WHEN streaming_movies IS NULL OR TRIM(streaming_movies) = '' THEN 1 ELSE 0 END) AS blank_or_null_streaming_movies,
    SUM(CASE WHEN contract IS NULL OR TRIM(contract) = '' THEN 1 ELSE 0 END) AS blank_or_null_contract,
    SUM(CASE WHEN paperless_billing IS NULL OR TRIM(paperless_billing) = '' THEN 1 ELSE 0 END) AS blank_or_null_paperless_billing,
    SUM(CASE WHEN payment_method IS NULL OR TRIM(payment_method) = '' THEN 1 ELSE 0 END) AS blank_or_null_payment_method,
    SUM(CASE WHEN monthly_charges IS NULL THEN 1 ELSE 0 END) AS blank_or_null_monthly_charges,
    SUM(CASE WHEN total_charges IS NULL THEN 1 ELSE 0 END) AS blank_or_null_total_charges,
    SUM(CASE WHEN churn IS NULL OR TRIM(churn) = '' THEN 1 ELSE 0 END) AS churn
FROM final_dataset_dedup;

SELECT *
FROM final_dataset_dedup
WHERE tenure = 0;

-- Se actualizó la tabla para corregir los NULL donde en realidad debería ser cero
UPDATE final_dataset_dedup
SET total_charges = 0
WHERE total_charges IS NULL;

SELECT senior_citizen, COUNT(*)
FROM final_dataset_dedup
GROUP BY senior_citizen;

UPDATE final_dataset_dedup
SET senior_citizen = 0
WHERE senior_citizen IS NULL;

UPDATE final_dataset_dedup
SET customer_feedback = NULL
WHERE TRIM(customer_feedback) = '';

UPDATE final_dataset_dedup
SET customer_feedback = NULL
WHERE TRIM(customer_feedback) = 'n/a';

/*
EDA (EXPLORATORY DATA ANALYSIS)
*/
SELECT 
	AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate,
    AVG(CASE WHEN churn = 'no' THEN 1 ELSE 0 END) * 100.0 AS retention_rate
FROM final_dataset_dedup;

SELECT 
	MIN(tenure),
    AVG(tenure),
    MAX(tenure)
FROM final_dataset_dedup;

SELECT 
	MIN(monthly_charges) AS min_monthly_charges,
	AVG(monthly_charges) AS avg_monthly_charges,
    MAX(monthly_charges) AS max_monthly_charges,
    MIN(total_charges) AS min_total_charges,
    AVG(total_charges) AS avg_total_charges,
    MAX(total_charges) AS max_total_charges
FROM final_dataset_dedup;

SELECT
	AVG(CASE WHEN tenure <=12 THEN 1 ELSE 0 END) * 100.0 AS less_than_12_months_rate,
    AVG(CASE WHEN tenure > 12 THEN 1 ELSE 0 END) * 100.0 AS more_than_12_months_rate
FROM final_dataset_dedup;

SELECT
	AVG(CASE WHEN payment_method = 'mailed check' THEN 1 ELSE 0 END) * 100.0 AS mailed_rate,
    AVG(CASE WHEN payment_method = 'electronic check' THEN 1 ELSE 0 END) * 100.0 AS electronic_check_rate,
    AVG(CASE WHEN payment_method = 'credit card (automatic)' THEN 1 ELSE 0 END) * 100.0 AS credit_card_rate,
    AVG(CASE WHEN payment_method = 'bank transfer (automatic)' THEN 1 ELSE 0 END) * 100.0 AS bank_transfer_rate
FROM final_dataset_dedup;

-- Se contrastó el número de clientes con tipos de pago manuales (3899) contra automáticos (3003)
SELECT
	CASE WHEN payment_method LIKE "%automatic%" THEN 'automatic' ELSE 'manual' END AS payment_type,
    COUNT(*) AS total
FROM final_dataset_dedup
GROUP BY payment_type;

-- Se indentificó mont-to-rate como el tipo de contrato más común entre los clientes
SELECT
	AVG(CASE WHEN contract = 'one year' THEN 1 ELSE 0 END) * 100.0 AS one_year_rate,
    AVG(CASE WHEN contract = 'month-to-month' THEN 1 ELSE 0 END) * 100.0 AS month_to_month_rate,
    AVG(CASE WHEN contract = 'two year' THEN 1 ELSE 0 END) * 100.0 AS two_year_rate
FROM final_dataset_dedup;

-- Se contrastó a los clientes que tienen el servicio de soporte contra los que no lo tienen, al igual que otros servicios
SELECT
	AVG(CASE WHEN tech_support = 'yes' THEN 1 ELSE 0 END) * 100.0 AS support_rate,
    AVG(CASE WHEN tech_support = 'no' THEN 1 ELSE 0 END) * 100.0 AS no_support_rate
FROM final_dataset_dedup;

SELECT
	AVG(CASE WHEN device_protection = 'yes' THEN 1 ELSE 0 END) * 100.0 AS device_protection_rate,
    AVG(CASE WHEN device_protection = 'no' THEN 1 ELSE 0 END) * 100.0 AS no_device_protection_rate
FROM final_dataset_dedup;

SELECT
	AVG(CASE WHEN internet_service = 'dsl' THEN 1 ELSE 0 END) * 100.0 AS dsl_rate,
    AVG(CASE WHEN internet_service = 'fiber optic' THEN 1 ELSE 0 END) * 100.0 AS fiber_rate,
    AVG(CASE WHEN internet_service = 'no' THEN 1 ELSE 0 END) * 100.0 AS no_internet_rate
FROM final_dataset_dedup;

SELECT
	AVG(CASE WHEN phone_service = 'yes' THEN 1 ELSE 0 END) * 100.0 AS phone_service_rate,
    AVG(CASE WHEN phone_service = 'no' THEN 1 ELSE 0 END) * 100.0 AS no__phone_service_rate
FROM final_dataset_dedup;

/*
Análisis profundo
*/

-- Hipótesis 1: Los clientes con contratos mensuales tienen un churn mayor debido a la flexibilidad de cancelación y un menor compromiso con el servicio 
SELECT 
	contract, 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) AS churned_customers,
    AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate
FROM final_dataset_dedup
GROUP BY contract;

-- Hipótesis 2: El tipo de pago (manual vs automático) influye en el churn rate, dando como resultado que los clientes con un tipo de pago manual 
-- tienen un churn rate mayor a los que tienen un pago automático
SELECT 
	CASE WHEN payment_method LIKE '%automatic%' THEN 'automatic' ELSE 'manual' END AS payment_type,
    COUNT(*) AS total_payment_type,
    SUM(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) AS churned_customers,
    AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate
FROM final_dataset_dedup
GROUP BY payment_type;

-- Hipótesis 3: Los clientes del tercer cuartil son los que menos valor encuentran en su servicio con respecto al pago mensual que hacen 
WITH quartile_table AS (
	SELECT
		monthly_charges,
		churn,
		NTILE(4) OVER(ORDER BY monthly_charges) AS quartil
	FROM final_dataset_dedup
)
SELECT 
	quartil,
	COUNT(*) AS total_quartil,
    SUM(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) AS churned_quartil,
    AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate
FROM quartile_table
GROUP BY quartil;

-- Ajuste a hipótesis 4: Los clientes del primer cuartil (los más nuevos) son los clientes que más abandonan el servicio 
-- lo que indica una fricción inicial al contratar los servicios
WITH quartile_table_5 AS (
	SELECT
		tenure,
		churn,
		NTILE(4) OVER(ORDER BY tenure) AS quartil
	FROM final_dataset_dedup
)
SELECT
	quartil,
	COUNT(*) AS total,
    SUM(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) AS churned_tenure,
    AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate
FROM quartile_table_5
GROUP BY quartil;

-- Análisis extra, comparar quartil(por tenure) con contrato y churn_rate
-- Los clientes el primer cuartil (por tenure) y que tienen el contrato "month-to-month" son los clientes con mayor churn rate, debido tanto 
-- a una fricción al contratar el servicio como a una falta de compromiso con el mismo
WITH quartil_contract AS (
	SELECT
		NTILE(4) OVER(ORDER BY tenure) AS quartil,
        contract,
        churn
	FROM final_dataset_dedup
)
SELECT 
	quartil,
    contract,
    COUNT(*) AS total,
	SUM(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) AS churned,
    AVG(CASE WHEN churn = 'yes' THEN 1 ELSE 0 END) * 100.0 AS churn_rate
FROM quartil_contract
GROUP BY quartil, contract
ORDER BY quartil;


/* 
   CONCLUSIONES FINALES


- Los contratos "month-to-month" presentan el mayor churn
- Los métodos de pago manuales están asociados a mayor abandono
- Los clientes nuevos (bajo tenure) tienen mayor probabilidad de churn
- El churn no es lineal respecto al precio mensual

*/

