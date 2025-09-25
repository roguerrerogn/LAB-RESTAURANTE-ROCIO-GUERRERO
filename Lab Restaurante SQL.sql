-- Crear la BBDD
CREATE DATABASE Restaurante;

USE Restaurante;

-- Crear tabla de ventas
CREATE TABLE sales (
    customer_id VARCHAR(50),
    order_date DATE,
    product_id INT
);

INSERT INTO sales (customer_id, order_date, product_id) VALUES
('A', '2021-01-01', 1),
('A', '2021-01-01', 2),
('A', '2021-01-07', 2),
('A', '2021-01-10', 3),
('A', '2021-01-11', 3),
('A', '2021-01-11', 3),
('B', '2021-01-01', 2),
('B', '2021-01-02', 2),
('B', '2021-01-04', 1),
('B', '2021-01-11', 1),
('B', '2021-01-16', 3),
('B', '2021-02-01', 3),
('C', '2021-01-01', 3),
('C', '2021-01-01', 3),
('C', '2021-01-07', 3);

-- Crear tabla del menú
CREATE TABLE menu (
    product_id INT,
    product_name VARCHAR(100),
    price INT
);

INSERT INTO menu (product_id, product_name, price) VALUES
(1, 'sushi', 10),
(2, 'curry', 15),
(3, 'ramen', 12);

-- Crear tabla de miembros
CREATE TABLE members (
    customer_id VARCHAR(50),
    join_date DATE
);

INSERT INTO members (customer_id, join_date) VALUES
('A', '2021-01-07'),
('B', '2021-01-09');


-- 1. ¿Cuál es la cantidad total que gastó cada cliente en el restaurante?
SELECT s.customer_id, SUM(m.price) AS total_gastado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- 2. ¿Cuántos días ha visitado cada cliente el restaurante?
SELECT 
    customer_id,
    COUNT(DISTINCT order_date) AS dias_visitados
FROM sales
GROUP BY customer_id;

-- 3. ¿Cuál fue el primer artículo del menú comprado por cada cliente?
SELECT 
    t.customer_id,
    t.product_name
FROM (SELECT 
        s.customer_id,
        m.product_name,
        s.order_date,
        ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY s.order_date, s.product_id) AS rn
    FROM sales s
    JOIN menu m ON s.product_id = m.product_id
) t
WHERE t.rn = 1;

-- 4. ¿Cuál es el artículo más comprado en el menú y cuántas veces lo compraron todos los clientes?
SELECT m.product_name, COUNT(*) AS cantidad_comprada
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY cantidad_comprada DESC
LIMIT 1;

-- 5. ¿Qué artículo fue el más popular para cada cliente?
SELECT customer_id, product_name, cantidad
FROM (SELECT 
        s.customer_id,
        m.product_name,
        COUNT(*) AS cantidad,
        RANK() OVER (PARTITION BY s.customer_id ORDER BY COUNT(*) DESC) AS rnk
    FROM sales s
    JOIN menu m ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
) t
WHERE rnk = 1;

-- 6. ¿Qué artículo compró primero el cliente después de convertirse en miembro?
SELECT customer_id, product_name, order_date
FROM (SELECT 
        s.customer_id,
        m.product_name,
        s.order_date,
        ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY s.order_date) AS rn
    FROM sales s
    JOIN menu m ON s.product_id = m.product_id
    JOIN members mb ON s.customer_id = mb.customer_id
    WHERE s.order_date >= mb.join_date
) t
WHERE rn = 1;

-- 7. ¿Qué artículo se compró justo antes de que el cliente se convirtiera en miembro?
SELECT customer_id, product_name, order_date
FROM (SELECT 
        s.customer_id,
        m.product_name,
        s.order_date,
        ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY s.order_date DESC) AS rn
    FROM sales s
    JOIN menu m ON s.product_id = m.product_id
    JOIN members mb ON s.customer_id = mb.customer_id
    WHERE s.order_date < mb.join_date
) t
WHERE rn = 1;

-- 8. ¿Cuál es el total de artículos y la cantidad gastada por cada miembro antes de convertirse en miembro?
SELECT 
    s.customer_id,
    COUNT(*) AS total_articulos,
    SUM(m.price) AS total_gastado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date < mb.join_date
GROUP BY s.customer_id;

-- 9. Si cada \$1 gastado equivale a 10 puntos y el sushi tiene un multiplicador de puntos 2x, 
-- ¿Cuántos puntos tendría cada cliente?
SELECT 
    s.customer_id,
    SUM(
        CASE 
            WHEN m.product_name = 'sushi' THEN m.price * 10 * 2
            ELSE m.price * 10
        END
    ) AS puntos
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date >= mb.join_date
GROUP BY s.customer_id;

-- 10. En la primera semana después de que un cliente se une al programa (incluida la fecha de ingreso), gana el doble de puntos en todos los artículos, no solo en sushi. 
-- ¿Cuántos puntos tienen los clientes A y B a fines de enero?
SELECT s.customer_id,
    SUM(CASE WHEN s.order_date BETWEEN mb.join_date AND DATE_ADD(mb.join_date, INTERVAL 6 DAY) 
                THEN m.price * 10 * 2  -- Doble puntos en la primera semana
            WHEN m.product_name = 'sushi'
                THEN m.price * 10 * 2  -- Sushi siempre da 2x
            ELSE m.price * 10
        END
    ) AS puntos_hasta_enero
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date >= mb.join_date
  AND s.order_date <= '2021-01-31'
GROUP BY s.customer_id;





