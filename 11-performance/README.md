# Query Performance: Plans, Indexes and Partitioning

How PostgreSQL decides to run a query, and two tools to make it faster on large tables: B-tree indexes and table partitioning. All numbers below are from my own runs on a laptop (PostgreSQL 18, pgAdmin).

Built during Lessons 11 to 13 of the *Jornada de Dados* data engineering course.

## Scripts

| File | What it shows | Main SQL features |
|---|---|---|
| `01_indexes.sql` | 1 million rows: the same search with and without an index, when an index does not help, and what indexes cost | `EXPLAIN (ANALYZE, BUFFERS)`, `CREATE INDEX`, `CREATE UNIQUE INDEX`, `pg_indexes`, `pg_relation_size` |
| `02_partitioning.sql` | 2 million rows split by state (LIST) and sales split by month (RANGE); reading only the partition a query needs | `PARTITION BY LIST / RANGE`, `PARTITION OF ... DEFAULT`, `tableoid::regclass`, `pg_inherits` |

## Results

**Index on `first_name`** (1 million rows, `WHERE first_name = 'aa'`):

| | Plan | Blocks read | Time |
|---|---|---|---|
| No index | Gather + Parallel Seq Scan | ~5,400 | 136 ms |
| With index | Index Only Scan | 7 | 0.57 ms |
| With index, `SELECT *` | Bitmap Index Scan + Bitmap Heap Scan | ~2,800 | 4.5 ms |
| `LIKE '%aa%'` | Seq Scan (index not usable) | whole table | 165 ms |

**The cost of indexes** (inserting 1 million rows):

| Indexes on the table | Insert time |
|---|---|
| 0 | 10.5 s |
| 1 (primary key) | 17 s |
| 2 | 27 s |

Sizes: table 42 MB, primary key index 21 MB, `first_name` index 6.9 MB.

**Partition pruning** (`pessoas_estado`, 5 partitions of ~400k rows):

| Query | Partitions read |
|---|---|
| `WHERE estado = 'SP'` | 1 |
| `WHERE estado IN ('RJ', 'MG')` | 2 |
| `WHERE first_name = 'aa'` | all 5 (not the partition column) |

## What I learned

- SQL says *what* I want; the planner chooses *how*. `EXPLAIN ANALYZE` shows the chosen plan, read from the most indented line up, with estimated and actual rows.
- An index is a sorted copy of a column (a B-tree) pointing to the rows. It turns a full scan into a few block reads, but it takes disk space and slows down every write. Index the columns that are searched often and filter down to few rows.
- A leading wildcard (`LIKE '%x%'`) cannot use a B-tree index.
- Partitioning splits one big table into smaller real tables behind one name. Queries that filter on the partition column skip the other partitions, and old data can be dropped a whole partition at a time. The primary key must include the partition column.

## How to run

Create an empty database and run each numbered block separately in pgAdmin. `VACUUM ANALYZE` must run on its own (it cannot share an execution with other statements). Timings will vary with the machine.

## Resumo em português

Desempenho de consultas: leitura do plano com `EXPLAIN ANALYZE`, índices B-tree (busca de 136 ms para 0,57 ms em 1 milhão de linhas, e o custo do índice na escrita) e particionamento por estado (LIST) e por mês (RANGE), com o banco lendo só a partição necessária. Aulas 11 a 13 do curso Jornada de Dados.
