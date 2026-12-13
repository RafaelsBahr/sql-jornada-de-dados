-- Lesson 13: table partitioning (LIST and RANGE)
-- The parent table only holds the rule; each partition is a real table with its slice.
-- You always read and write through the parent. Run in an empty database.

-- 1. LIST: one partition per state
CREATE OR REPLACE FUNCTION random_estado()
RETURNS VARCHAR
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE floor(random() * 5)
        WHEN 0 THEN 'SP' WHEN 1 THEN 'RJ' WHEN 2 THEN 'MG' WHEN 3 THEN 'ES' ELSE 'DF'
    END;
END;
$$;

CREATE TABLE pessoas_estado (
    id         SERIAL,
    first_name VARCHAR(3),
    last_name  VARCHAR(3),
    estado     VARCHAR(3),
    PRIMARY KEY (id, estado)                -- the key must include the partition column
) PARTITION BY LIST (estado);

CREATE TABLE pessoas_sp PARTITION OF pessoas_estado FOR VALUES IN ('SP');
CREATE TABLE pessoas_rj PARTITION OF pessoas_estado FOR VALUES IN ('RJ');
CREATE TABLE pessoas_mg PARTITION OF pessoas_estado FOR VALUES IN ('MG');
CREATE TABLE pessoas_es PARTITION OF pessoas_estado FOR VALUES IN ('ES');
CREATE TABLE pessoas_df PARTITION OF pessoas_estado FOR VALUES IN ('DF');

-- 2 million rows, routed automatically (my run: 47.8 s, about 400k per partition)
INSERT INTO pessoas_estado (first_name, last_name, estado)
SELECT substring(md5(random()::text), 0, 3),
       substring(md5(random()::text), 0, 3),
       random_estado()
FROM generate_series(1, 2000000);

VACUUM ANALYZE pessoas_estado;              -- run alone

-- Where did each row go? (tableoid is a hidden column; ::regclass shows its name)
SELECT tableoid::regclass AS particao, COUNT(*)
FROM pessoas_estado
GROUP BY particao
ORDER BY particao;


-- 2. Partition pruning: only the partitions that can match are read
EXPLAIN ANALYZE SELECT COUNT(*) FROM pessoas_estado WHERE estado = 'SP';           -- 1 partition
EXPLAIN ANALYZE SELECT COUNT(*) FROM pessoas_estado WHERE estado IN ('RJ', 'MG');  -- 2 (Append)
EXPLAIN ANALYZE SELECT COUNT(*) FROM pessoas_estado WHERE first_name = 'aa';      -- all 5: not the partition column


-- 3. A value with no partition is rejected...
-- INSERT INTO pessoas_estado (first_name, last_name, estado) VALUES ('ab', 'cd', 'RS');
-- ERROR: no partition of relation "pessoas_estado" found for row

--    ...unless there is a DEFAULT partition (like the ELSE of a CASE)
CREATE TABLE pessoas_outros PARTITION OF pessoas_estado DEFAULT;
INSERT INTO pessoas_estado (first_name, last_name, estado) VALUES ('ab', 'cd', 'RS');
SELECT tableoid::regclass AS particao, * FROM pessoas_estado WHERE estado = 'RS';


-- 4. List the partitions and their rules
SELECT c.relname                          AS particao,
       pg_get_expr(c.relpartbound, c.oid) AS regra
FROM pg_inherits i
JOIN pg_class c ON c.oid = i.inhrelid
WHERE i.inhparent = 'pessoas_estado'::regclass
ORDER BY particao;


-- 5. RANGE: one partition per month (the most common use in data engineering)
CREATE TABLE vendas (
    id         SERIAL,
    data_venda DATE,
    valor      NUMERIC(10, 2),
    PRIMARY KEY (id, data_venda)
) PARTITION BY RANGE (data_venda);

-- FROM is included, TO is not: each range starts where the previous one stops
CREATE TABLE vendas_2026_01 PARTITION OF vendas FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');
CREATE TABLE vendas_2026_02 PARTITION OF vendas FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

INSERT INTO vendas (data_venda, valor)
VALUES ('2026-01-31', 150.00),   -- last day of January
       ('2026-02-01', 320.00);   -- first day of February

SELECT tableoid::regclass AS particao, * FROM vendas ORDER BY data_venda;
