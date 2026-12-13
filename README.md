# SQL: Jornada de Dados

My SQL work in PostgreSQL, from business analysis queries to database logic and performance tuning. Each folder is a self-contained project with its own scripts and README.

Built while taking the *Jornada de Dados* data engineering course. Each script reproduces exercises I ran during the course, and the numbers in each README are from my own runs.

## Projects

| Folder | What it is | Highlights |
|---|---|---|
| [`05-northwind-analytics`](05-northwind-analytics/) | Seven sales reports on the Northwind database | CTEs, window functions (`LAG`, `SUM() OVER`, `NTILE`), customer segmentation, views |
| [`07-procedures-triggers-transactions`](07-procedures-triggers-transactions/) | Business rules inside the database | PL/pgSQL procedures, audit and validation triggers, transactions and isolation |
| [`11-performance`](11-performance/) | Query plans, indexes and partitioning on 1 to 2 million rows | A search went from 136 ms to 0.57 ms with an index; partition pruning by state and by month |

## Skills covered

- **Querying and analysis:** `JOIN`, `GROUP BY` / `HAVING`, subqueries, CTEs, window functions, views and materialized views
- **Database logic:** stored procedures and functions in PL/pgSQL, triggers, transactions (`BEGIN` / `COMMIT` / `ROLLBACK`)
- **Performance:** reading `EXPLAIN ANALYZE`, B-tree indexes and their trade-offs, `LIST` and `RANGE` partitioning

## Tools

PostgreSQL, pgAdmin, Git and GitHub.

## Resumo em português

Meus projetos de SQL em PostgreSQL feitos durante o curso Jornada de Dados: análise de vendas do Northwind (aula 05), lógica no banco com procedures, triggers e transações (aulas 07 a 10) e desempenho com plano de execução, índices e particionamento (aulas 11 a 13). Cada pasta tem seus scripts e um README com os resultados.
