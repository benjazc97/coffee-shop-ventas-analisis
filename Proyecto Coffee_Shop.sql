-- CREAR LA DATABASE

CREATE DATABASE IF NOT EXISTS coffee_dw
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE coffee_dw;

-- CREAR LA TABLA

CREATE TABLE IF NOT EXISTS coffee_shop_sales (
    transaction_id   INT PRIMARY KEY,
    transaction_date VARCHAR(20),
    transaction_time VARCHAR(20),
    transaction_qty  INT,
    store_id         INT,
    store_location   VARCHAR(100),
    product_id       INT,
    unit_price       DECIMAL(10, 2),
    product_category VARCHAR(100),
    product_type     VARCHAR(100),
    product_detail   VARCHAR(150)
);

-- GUARDO EL ARCHIVO EN LA SIGUIENTE RUTA DE ACCESO 

SELECT @@secure_file_priv; -- AQUI TENGO QUE GUARDAR EL ARCHIVO EN CSV PARA PODER DESCARGARLO


-- LO DESCARGO EN LA TABLA QUE SE CREO ARRIBA: 

/*LOAD DATA INFILE '/ruta/a/Uploads/Coffee Shop Sales(Transactions).csv'
INTO TABLE coffee_shop_sales
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;*/ 

-- VERFICAR QUE LA CANTIDAD DE DATOS COINCIDA CON LA CANTIDAD DE DATOS DEL ARCHIVO ORIGINAL

SELECT COUNT(*) FROM coffee_shop_sales; 

-- SOLO PARA VER LA TABLA

SELECT * FROM coffee_shop_sales; 

-- --------------------------------------------------------------------------------------------------------------------------------- --
-- ---------------------------------------- A TRABAJAR ---------------------------------------- --

-- DETECTAR NULOS, DUPLICADOS, PRECIOS/CANTIDADES RAROS O FORMATOS DE FECHA /HORA QUE ROMPAR STR_TO_DATE o TIME: 

SELECT
    COUNT(*) AS total_filas,
    COUNT(DISTINCT transaction_id) AS ids_unicos,
    SUM(transaction_id IS NULL OR transaction_date IS NULL OR transaction_time IS NULL) AS nulos_clave, 
    SUM(transaction_qty <= 0 OR unit_price <= 0) AS filas_no_positivas,
    MIN(STR_TO_DATE(transaction_date, '%m/%d/%Y')) AS fecha_min_raw,
    MAX(STR_TO_DATE(transaction_date, '%m/%d/%Y')) AS fecha_max_raw
FROM coffee_shop_sales;

SELECT * FROM coffee_shop_sales;

-- ------------------------------- PARTE IMPORTANTE: HACER LAS VISTAS -------------------------------

-- VISTA 1: COMPACTANDO LA INFORMACIÓN--

CREATE OR REPLACE VIEW ventas_compacto AS
SELECT
    transaction_id,
     CONCAT_WS('|',
        store_id,
        STR_TO_DATE(transaction_date, '%m/%d/%Y'),
        CAST(transaction_time AS TIME)
    ) AS order_id,
    STR_TO_DATE(transaction_date, '%m/%d/%Y') AS tx_date,
    CAST(transaction_time AS TIME) AS tx_time,
    HOUR(CAST(transaction_time AS TIME)) AS tx_hour,
    store_id,
    store_location,
    product_id,
    product_category,
    product_type,
    product_detail,
    transaction_qty,
    unit_price,
    ROUND(transaction_qty * unit_price, 2) AS gross_revenue
FROM coffee_shop_sales
WHERE transaction_qty > 0
  AND unit_price > 0;


-- VISTA 2: CREA KPIS POR CATEGORIA --

CREATE OR REPLACE VIEW ventas_diarias_kpis AS
SELECT
    tx_date,
    store_location,
    product_category,
    COUNT(DISTINCT transaction_id) AS total_orders,
    SUM(transaction_qty) AS total_units,
    SUM(gross_revenue) AS total_revenue,
    ROUND(SUM(gross_revenue) / NULLIF(COUNT(DISTINCT transaction_id), 0), 2) AS avg_ticket
FROM ventas_compacto
GROUP BY tx_date, store_location, product_category;

-- VISTA 3: KPIS DE VENTAS POR HORA

CREATE OR REPLACE VIEW ventas_hora AS
SELECT 
    tx_hour,
    SUM(gross_revenue) AS ventas_por_hora
FROM ventas_compacto
GROUP BY tx_hour;

 -- CARGA DIRECTA DE LAS VISTAS A POWER BI DESKTOP MEDIANTE 'MySQL Connector/NET'

SELECT * FROM ventas_compacto;

SELECT * FROM ventas_diarias_kpis;

SELECT * FROM ventas_hora;

SELECT * FROM coffee_shop_sales;

SHOW CREATE VIEW coffee_dw.ventas_diarias_kpis;


-- CONFIRMANDO LOS DATOS OBTNEIDOS EN POWERBI

SELECT
    COUNT(*) AS filas,
    MIN(tx_date) AS fecha_min,
    MAX(tx_date) AS fecha_max,
    SUM(total_orders) AS ordenes_totales,
    SUM(total_revenue) AS Ventas_totales
FROM ventas_diarias_kpis;


SELECT
    DATE_FORMAT(tx_date, '%Y-%m') AS mes,
    SUM(total_orders) AS ordenes_totales,
    SUM(total_revenue) AS Ventas_totales
FROM ventas_diarias_kpis
GROUP BY DATE_FORMAT(tx_date, '%Y-%m')
ORDER BY mes;


-- PARA VER LOS DATOS DE ABRIL Y MAYO

 SELECT product_category,
       SUM(IF(MONTH(tx_date)=4, total_revenue, 0)) AS abril,
       SUM(IF(MONTH(tx_date)=5, total_revenue, 0)) AS mayo
FROM ventas_diarias_kpis
GROUP BY product_category;


-- PARA VER LAS ORDENES TOTALES
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT store_id, tx_date, tx_time) AS ordenes
FROM ventas_compacto;



