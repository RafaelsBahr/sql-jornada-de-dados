-- Lesson 09: triggers
-- Two classic uses: an audit log (AFTER UPDATE) and a stock check that can cancel an insert (BEFORE INSERT).
-- A trigger has two parts: a function (what to do) and the trigger itself (when to do it).

-- 1. Salary audit: every salary change is logged automatically
CREATE TABLE Funcionario (
    id            SERIAL PRIMARY KEY,
    nome          VARCHAR(100),
    salario       DECIMAL(10, 2),
    dtcontratacao DATE
);

CREATE TABLE Funcionario_Auditoria (
    id                             INT,
    salario_antigo                 DECIMAL(10, 2),
    novo_salario                   DECIMAL(10, 2),
    data_de_modificacao_do_salario TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id) REFERENCES Funcionario(id)
);

INSERT INTO Funcionario (nome, salario, dtcontratacao) VALUES
    ('Maria', 5000.00, '2021-06-01'),
    ('João',  4500.00, '2021-07-15'),
    ('Ana',   4000.00, '2022-01-10'),
    ('Pedro', 5500.00, '2022-03-20'),
    ('Lucas', 4700.00, '2022-05-25');

CREATE OR REPLACE FUNCTION registrar_auditoria_salario() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO Funcionario_Auditoria (id, salario_antigo, novo_salario)
    VALUES (OLD.id, OLD.salario, NEW.salario);       -- OLD = row before, NEW = row after
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_salario_modificado
AFTER UPDATE OF salario ON Funcionario
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_salario();

UPDATE Funcionario SET salario = 4300.00 WHERE nome = 'Ana';
SELECT * FROM Funcionario_Auditoria;                  -- 1 row: Ana, 4000.00 -> 4300.00


-- 2. Stock check: a sale larger than the stock is refused; otherwise the stock goes down
CREATE TABLE Produto (
    cod_prod        INT PRIMARY KEY,
    descricao       VARCHAR(50) UNIQUE,
    qtde_disponivel INT NOT NULL DEFAULT 0
);

INSERT INTO Produto VALUES (1, 'Basica', 10), (2, 'Dados', 5), (3, 'Verao', 15);

CREATE TABLE RegistroVendas (
    cod_venda    SERIAL PRIMARY KEY,
    cod_prod     INT,
    qtde_vendida INT,
    FOREIGN KEY (cod_prod) REFERENCES Produto(cod_prod) ON DELETE CASCADE
);

CREATE OR REPLACE FUNCTION verifica_estoque() RETURNS TRIGGER AS $$
DECLARE
    qtde_atual INTEGER;
BEGIN
    SELECT qtde_disponivel INTO qtde_atual
    FROM Produto
    WHERE cod_prod = NEW.cod_prod;

    IF qtde_atual < NEW.qtde_vendida THEN
        RAISE EXCEPTION 'Quantidade indisponivel em estoque';   -- cancels the INSERT
    END IF;

    UPDATE Produto
    SET qtde_disponivel = qtde_disponivel - NEW.qtde_vendida
    WHERE cod_prod = NEW.cod_prod;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verifica_estoque
BEFORE INSERT ON RegistroVendas
FOR EACH ROW
EXECUTE FUNCTION verifica_estoque();

INSERT INTO RegistroVendas (cod_prod, qtde_vendida) VALUES (1, 5);    -- ok: 10 in stock
INSERT INTO RegistroVendas (cod_prod, qtde_vendida) VALUES (2, 5);    -- ok: exactly 5 in stock
-- INSERT INTO RegistroVendas (cod_prod, qtde_vendida) VALUES (3, 16); -- refused: only 15
SELECT * FROM Produto ORDER BY cod_prod;                               -- 5, 0, 15
