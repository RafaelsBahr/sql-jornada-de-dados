# Northwind SQL Analytics

Business analysis of the Northwind sample database (orders from July 1996 to May 1998) using PostgreSQL. Seven reports answering common sales questions: revenue, growth, customer segmentation and top products.

Built as the Lesson 05 project of the *Jornada de Dados* data engineering course.

## Reports

| # | Question | File | Main SQL features |
|---|---|---|---|
| 1 | What was the total revenue in 1997? | `sql/01_total_revenue_1997.sql` | `JOIN`, `EXTRACT`, `SUM` |
| 2 | How did revenue grow month over month, and what is the year-to-date total? | `sql/02_monthly_growth_ytd.sql` | CTEs in layers, `SUM() OVER`, `LAG` |
| 3 | How much did each customer spend? | `sql/03_revenue_by_customer.sql` | `JOIN`, `GROUP BY` |
| 4 | How can customers be split into 5 revenue groups? | `sql/04_customer_segments.sql` | CTE, `NTILE` |
| 5 | Which customers belong to the lowest revenue groups? | `sql/05_low_revenue_customers.sql` | CTEs, filtering on a window function |
| 6 | Which 10 products generated the most revenue? | `sql/06_top_10_products.sql` | `GROUP BY`, `ORDER BY`, `LIMIT` |
| 7 | Which UK customers spent more than 1000? | `sql/07_uk_customers_over_1000.sql` | `CREATE VIEW`, `WHERE` + `HAVING` |

Revenue is always calculated with the discount applied, using the price at the time of sale:

```sql
SUM(od.unit_price * od.quantity * (1 - od.discount))
```

## Key findings

- **Total revenue:** 1,265,793.04 over the whole period; 617,085.20 in 1997, the only complete year in the data.
- **Growth:** monthly revenue went from 27,861.90 (July 1996) to 123,798.68 (April 1998), the highest month.
- **May 1998 is incomplete:** the last order is from May 6, 1998, so the 85% drop that month is a data cut, not a real decline.
- **Customer concentration:** the top revenue group (18 of 89 customers) generates about 60% of total revenue; the bottom group (17 customers) generates less than 2%.
- **Top customer:** QUICK-Stop, with 110,277.30.
- **Top product:** Côte de Blaye, with 141,396.73, about 11% of total revenue on its own.
- **UK:** 6 of the 7 UK customers spent more than 1000; Seven Seas Imports leads with 16,215.32.

## Notes

- Price and discount columns in this Northwind version are of type `real`, so sums may differ by a few cents across tools.
- `order_details.unit_price` (price at the time of sale) is used instead of `products.unit_price` (current list price); they differ in 662 of the 2,155 order lines.

## How to run

1. Create the Northwind database in PostgreSQL (script from the course repository).
2. Run each file in `sql/` with pgAdmin or `psql`.

## Resumo em português

Análise de vendas do banco Northwind em PostgreSQL: receita total e de 1997, crescimento mensal com acumulado do ano, receita por cliente, segmentação de clientes em 5 grupos com `NTILE`, os clientes de menor receita, os 10 produtos que mais faturaram e uma view com os clientes do Reino Unido acima de 1000. Projeto da Aula 05 do curso Jornada de Dados.
