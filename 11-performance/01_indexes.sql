-- Lessons 11 and 12: reading query plans and B-tree indexes
-- 1 million rows of random 2-letter names. Run in an empty database.
-- Run each numbered block on its own and compare the EXPLAIN ANALYZE output.

-- 0. Setup
CREATE TABLE pessoas (
    id         SERIAL PRIMARY KEY,          -- the PK creates the index pessoas_pkey automatically
    first_name VARCHAR(3),
    last_name  VARCHAR(3)
);

INSERT INTO pessoas (first_name, last_name)
SELECT substring(md5(random()::text), 0, 3),
       substring(md5(random()::text), 0, 3)
FROM generate_series(1, 1000000);

-- Run alone (VACUUM cannot share an execution with other statements):
VACUUM ANALYZE pessoas;                     -- fresh statistics + visibility map


-- 1. Search by the primary key: Index Scan (B-tree walk, about 4 blocks)
EXPLAIN (ANALYZE, BUFFERS)
SELECT first_name FROM pessoas WHERE id = 100000;


-- 2. Search by a column with no index: the whole table is read
--    (Gather + Parallel Seq Scan; my run: ~5,400 blocks, 136 ms)
EXPLAIN (ANALYZE, BUFFERS)
SELECT first_name FROM pessoas WHERE first_name = 'aa';


-- 3. Create the index and repeat the same query
CREATE INDEX idx_pessoas_first_name ON pessoas (first_name);
VACUUM ANALYZE pessoas;                     -- run alone

--    Index Only Scan: the answer comes straight from the index
--    (my run: 7 blocks, 0.57 ms)
EXPLAIN (ANALYZE, BUFFERS)
SELECT first_name FROM pessoas WHERE first_name = 'aa';

--    Asking for other columns: Bitmap Index Scan + Bitmap Heap Scan
--    (the index finds the rows, then the table pages are visited; my run: 4.5 ms)
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pessoas WHERE first_name = 'aa';


-- 4. When the index does NOT help
--    '%aa%' can start anywhere, so the B-tree order is useless: Seq Scan (my run: 165 ms)
EXPLAIN ANALYZE
SELECT first_name FROM pessoas WHERE first_name LIKE '%aa%';


-- 5. UNIQUE index: also a rule. It fails here because last_name has duplicates.
-- CREATE UNIQUE INDEX idx_pessoas_last_name_unique ON pessoas (last_name);
-- ERROR: could not create unique index ... Key (last_name)=(8d) is duplicated.


-- 6. What indexes exist, and how much space they take
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'pessoas';

SELECT pg_size_pretty(pg_relation_size('pessoas'))                AS table_size,   -- my run: 42 MB
       pg_size_pretty(pg_relation_size('pessoas_pkey'))           AS pkey_size,    -- 21 MB
       pg_size_pretty(pg_relation_size('idx_pessoas_first_name')) AS name_idx_size; -- 6.9 MB


-- 7. The price of indexes: every INSERT also updates every index
--    Same 1M-row insert into three tables (my runs: 10.5 s, 17 s, 27 s)
CREATE TABLE teste_0_indices (id INTEGER, first_name VARCHAR(3), last_name VARCHAR(3));
CREATE TABLE teste_1_indice  (id INTEGER PRIMARY KEY, first_name VARCHAR(3), last_name VARCHAR(3));
CREATE TABLE teste_2_indices (id INTEGER PRIMARY KEY, first_name VARCHAR(3), last_name VARCHAR(3));
CREATE INDEX idx_teste_2_first_name ON teste_2_indices (first_name);

-- Run one at a time and note the time in the Messages tab:
INSERT INTO teste_0_indices SELECT g, substring(md5(random()::text), 0, 3), substring(md5(random()::text), 0, 3) FROM generate_series(1, 1000000) g;
INSERT INTO teste_1_indice  SELECT g, substring(md5(random()::text), 0, 3), substring(md5(random()::text), 0, 3) FROM generate_series(1, 1000000) g;
INSERT INTO teste_2_indices SELECT g, substring(md5(random()::text), 0, 3), substring(md5(random()::text), 0, 3) FROM generate_series(1, 1000000) g;
