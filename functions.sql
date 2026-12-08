USE pizzaria;

SHOW FUNCTION STATUS WHERE Db = 'pizzaria';

-- Versao 1
DROP FUNCTION IF EXISTS moeda;
CREATE FUNCTION moeda(v FLOAT) RETURNS TEXT
    DETERMINISTIC
    RETURN CONCAT('R$ ', v);

SELECT moeda(4.9);

-- Versao 2
DROP FUNCTION IF EXISTS moeda;
DELIMITER //
CREATE FUNCTION moeda(v FLOAT) RETURNS TEXT
    DETERMINISTIC
BEGIN
    RETURN CONCAT('R$ ', v);
END //
DELIMITER ;

SELECT moeda(5.99);

-- Versao 3 (formatada em reais com 2 casas decimais)
DROP FUNCTION IF EXISTS moeda;
DELIMITER //
CREATE FUNCTION moeda(v FLOAT) RETURNS TEXT
    DETERMINISTIC
BEGIN
    DECLARE x VARCHAR(20);
    SET x = FORMAT(v, 2, 'de_DE');
    RETURN CONCAT('R$ ', x);
END //
DELIMITER ;

-- Teste na tabela de pizzas
SELECT pizza_id, nome, moeda(valor) AS 'preço' FROM pizzas;