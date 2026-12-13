# Stored Procedures, Triggers and Transactions

Logic that lives inside the database (PostgreSQL, PL/pgSQL): business rules that run on the server, automatic audit trails, and all-or-nothing changes.

Built during Lessons 07 to 10 of the *Jornada de Dados* data engineering course.

## Scripts

| File | What it shows | Main SQL features |
|---|---|---|
| `01_stored_procedures.sql` | A small bank: deposit, debit with a credit limit, and a statement | `CREATE PROCEDURE`, PL/pgSQL (`DECLARE`, `IF`, `RAISE EXCEPTION`, `FOR ... LOOP`, `RAISE NOTICE`), `CALL` |
| `02_triggers.sql` | (1) Every salary change is written to an audit table. (2) A sale is refused when there is not enough stock | Trigger functions (`RETURNS TRIGGER`, `OLD`, `NEW`), `AFTER UPDATE OF`, `BEFORE INSERT` |
| `03_transactions.sql` | A transfer as two updates that succeed or fail together; undoing a mistake; isolation between two sessions | `BEGIN`, `COMMIT`, `ROLLBACK`, `REPEATABLE READ` |

## Example

```sql
CALL depositar(1, 5000);                       -- credit 5000 to client 1
CALL realizar_transacao('d', 'carro', 12000, 1);  -- debit, refused if it goes past the limit
CALL ver_extrato(1);                           -- balance and last 10 transactions
```

```
NOTICE:  Saldo atual do cliente: -7000
NOTICE:  Últimas 10 transações do cliente:
NOTICE:  ID: 2, Tipo: d, Descrição: carro, Valor: 12000, ...
NOTICE:  ID: 1, Tipo: c, Descrição: deposito, Valor: 5000, ...
```

## What I learned

- A procedure bundles validation, `UPDATE` and `INSERT` in one call, so every application that uses the database follows the same rule.
- A trigger runs by itself on `INSERT`, `UPDATE` or `DELETE`. `BEFORE` can block or change the row; `AFTER` reacts to a change that already happened (ideal for audit logs).
- A transaction makes several statements one unit: if any of them fails, none is kept.

## How to run

Create an empty database and run the files in order in pgAdmin or `psql`. `03_transactions.sql` uses the `clients` table from `01`. The isolation example needs two Query Tool tabs; the steps are in the comments.

## Resumo em português

Procedures (depósito, débito com limite e extrato), triggers (auditoria de salário e bloqueio de venda sem estoque) e transações (`BEGIN`/`COMMIT`/`ROLLBACK` e isolamento). Aulas 07 a 10 do curso Jornada de Dados.
