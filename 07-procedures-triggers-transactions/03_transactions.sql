-- Lesson 10: transactions (all or nothing) and isolation
-- Uses the clients table from 01_stored_procedures.sql.

-- 1. A transfer is two UPDATEs: either both happen or neither does
BEGIN;
UPDATE clients SET saldo = saldo - 100 WHERE id = 1;
UPDATE clients SET saldo = saldo + 100 WHERE id = 2;
SELECT id, saldo FROM clients WHERE id IN (1, 2) ORDER BY id;   -- check before saving
COMMIT;                                                         -- or ROLLBACK; to discard both

-- 2. ROLLBACK: nothing since BEGIN is kept
BEGIN;
UPDATE clients SET saldo = 0;          -- oops: no WHERE, every client affected
ROLLBACK;                              -- undone; balances are back
SELECT id, saldo FROM clients ORDER BY id;

-- 3. Isolation (needs two Query Tool tabs, i.e. two sessions)
-- Tab A:
--   BEGIN ISOLATION LEVEL REPEATABLE READ;
--   SELECT saldo FROM clients WHERE id = 3;      -- e.g. 0
-- Tab B:
--   UPDATE clients SET saldo = saldo + 500 WHERE id = 3;   -- committed immediately
-- Tab A:
--   SELECT saldo FROM clients WHERE id = 3;      -- still 0: A keeps reading the same snapshot
--   COMMIT;
--   SELECT saldo FROM clients WHERE id = 3;      -- now 500
-- With the default level (READ COMMITTED), the second SELECT in tab A would already show 500.
