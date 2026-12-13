-- Lessons 07 and 08: stored procedures (PL/pgSQL)
-- A small bank: clients with a credit limit, and a statement (transactions).
-- Run in an empty database. Each procedure bundles validation + UPDATE + INSERT in one call.

CREATE TABLE IF NOT EXISTS clients (
    id     SERIAL PRIMARY KEY NOT NULL,
    limite INTEGER NOT NULL,
    saldo  INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS transactions (
    id           SERIAL PRIMARY KEY NOT NULL,
    tipo         CHAR(1) NOT NULL,            -- 'c' = credit, 'd' = debit
    descricao    VARCHAR(10) NOT NULL,
    valor        INTEGER NOT NULL,
    cliente_id   INTEGER NOT NULL,
    realizada_em TIMESTAMP NOT NULL DEFAULT NOW()
);

INSERT INTO clients (limite, saldo)
VALUES (10000, 0), (80000, 0), (1000000, 0), (10000000, 0), (500000, 0);


-- 1. depositar: credit a positive amount to an existing client
CREATE OR REPLACE PROCEDURE depositar(
    IN p_cliente_id INTEGER,
    IN p_valor INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    saldo_atual INTEGER;
BEGIN
    SELECT saldo INTO saldo_atual
    FROM clients
    WHERE id = p_cliente_id;

    IF saldo_atual IS NULL THEN
        RAISE EXCEPTION 'Cliente não encontrado';
    END IF;

    IF p_valor <= 0 THEN
        RAISE EXCEPTION 'O valor do depósito precisa ser positivo';
    END IF;

    UPDATE clients
    SET saldo = saldo + p_valor
    WHERE id = p_cliente_id;

    INSERT INTO transactions (tipo, descricao, valor, cliente_id)
    VALUES ('c', 'deposito', p_valor, p_cliente_id);
END;
$$;


-- 2. realizar_transacao: credit or debit, refusing debits beyond the credit limit
CREATE OR REPLACE PROCEDURE realizar_transacao(
    IN p_tipo character,
    IN p_descricao character varying,
    IN p_valor integer,
    IN p_cliente_id integer
)
LANGUAGE plpgsql
AS $$
DECLARE
    saldo_atual INTEGER;
    limite_cliente INTEGER;
BEGIN
    -- 1. Ler o saldo do cliente e guardar na variável
    SELECT saldo, limite INTO saldo_atual, limite_cliente
    FROM clients
    WHERE id = p_cliente_id;

    -- 2. Validar: tipo? se cliente tem limite?
    IF p_tipo = 'd' AND (saldo_atual - p_valor) < -limite_cliente THEN
        RAISE EXCEPTION 'Saldo insuficiente';
    END IF;

    -- 3. Atualizar o saldo
    UPDATE clients
    SET saldo = saldo + CASE WHEN p_tipo = 'd' THEN -p_valor ELSE p_valor END
    WHERE id = p_cliente_id;

    -- 4. Registrar no extrato
    INSERT INTO transactions (tipo, descricao, valor, cliente_id)
    VALUES (p_tipo, p_descricao, p_valor, p_cliente_id);
END;
$$;


-- 3. ver_extrato (lesson challenge): current balance + last 10 transactions, via RAISE NOTICE
CREATE OR REPLACE PROCEDURE ver_extrato(
    IN p_cliente_id integer
)
LANGUAGE plpgsql
AS $$
DECLARE
    saldo_atual INTEGER;
    transacao RECORD;
BEGIN
    SELECT saldo INTO saldo_atual
    FROM clients
    WHERE id = p_cliente_id;

    RAISE NOTICE 'Saldo atual do cliente: %', saldo_atual;
    RAISE NOTICE 'Últimas 10 transações do cliente:';

    FOR transacao IN
        SELECT id, tipo, descricao, valor, realizada_em
        FROM transactions
        WHERE cliente_id = p_cliente_id
        ORDER BY realizada_em DESC
        LIMIT 10
    LOOP
        RAISE NOTICE 'ID: %, Tipo: %, Descrição: %, Valor: %, Data: %',
            transacao.id, transacao.tipo, transacao.descricao, transacao.valor, transacao.realizada_em;
    END LOOP;
END;
$$;


-- Try it (results appear in the Messages tab)
CALL depositar(1, 5000);
CALL realizar_transacao('d', 'carro', 12000, 1);     -- balance goes to -7000, within the 10000 limit
-- CALL realizar_transacao('d', 'moto', 5000, 1);    -- would fail: -12000 is beyond the limit
CALL ver_extrato(1);
