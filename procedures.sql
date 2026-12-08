USE pizzaria;

-- Quest 1: Walter Paulo Costenaro (cliente_id 98) -> 1 Atum (5) e 2 Napolitanas (28)
SELECT valor FROM pizzas WHERE pizza_id = 5;
SELECT valor FROM pizzas WHERE pizza_id = 28;

INSERT INTO pedidos VALUES (DEFAULT, 98, CURDATE(), NOW(), NULL);
SET @pedido_walter = LAST_INSERT_ID();

INSERT INTO itens_pedido VALUES
    (@pedido_walter, 5, 1, (SELECT valor FROM pizzas WHERE pizza_id = 5)),
    (@pedido_walter, 28, 2, (SELECT valor FROM pizzas WHERE pizza_id = 28));

SELECT * FROM itens_pedido WHERE pedido_id = @pedido_walter;

UPDATE pedidos
SET valor = (
    SELECT SUM(valor * quantidade)
    FROM itens_pedido
    WHERE pedido_id = @pedido_walter
)
WHERE pedido_id = @pedido_walter;

SELECT * FROM pedidos WHERE pedido_id = @pedido_walter;

-- Procedure atulizaValorPedido
DROP PROCEDURE IF EXISTS atulizaValorPedido;
DELIMITER $
CREATE PROCEDURE atulizaValorPedido(IN id INT)
BEGIN
    UPDATE pedidos
    SET valor = (
        SELECT SUM(valor * quantidade)
        FROM itens_pedido
        WHERE pedido_id = id
    )
    WHERE pedido_id = id;
END $
DELIMITER ;

-- Testando a procedure
UPDATE pedidos SET valor = NULL WHERE pedido_id = @pedido_walter;
CALL atulizaValorPedido(@pedido_walter);
SELECT * FROM pedidos WHERE pedido_id = @pedido_walter;

SHOW PROCEDURE STATUS WHERE Db = 'pizzaria';

-- Missao 2: Sara Luzia de Melo (cliente_id 91) -> 2 Napolitanas (28)
INSERT INTO pedidos VALUES (DEFAULT, 91, CURDATE(), NOW(), NULL);
SET @pedido_sara = LAST_INSERT_ID();

INSERT INTO itens_pedido VALUES
    (@pedido_sara, 28, 2, (SELECT valor FROM pizzas WHERE pizza_id = 28));

CALL atulizaValorPedido(@pedido_sara);
SELECT * FROM pedidos WHERE pedido_id = @pedido_sara;

-- Desafio 01: pedidoDeUmItem(cli_id, piz_id, qtd)
DROP PROCEDURE IF EXISTS pedidoDeUmItem;
DELIMITER //
CREATE PROCEDURE pedidoDeUmItem(IN cli_id INT, IN piz_id INT, IN qtd INT)
BEGIN
    DECLARE v_pedido INT;
    DECLARE v_valor DECIMAL(8,2);

    SELECT valor INTO v_valor
    FROM pizzas
    WHERE pizza_id = piz_id
    LIMIT 1;

    INSERT INTO pedidos (cliente_id, data, hora, valor)
    VALUES (cli_id, CURDATE(), CURTIME(), 0.00);

    SET v_pedido = LAST_INSERT_ID();

    INSERT INTO itens_pedido (pedido_id, pizza_id, quantidade, valor)
    VALUES (v_pedido, piz_id, qtd, v_valor);

    CALL atulizaValorPedido(v_pedido);

    SELECT p.*, ip.pizza_id, ip.quantidade, ip.valor AS valor_unitario
    FROM pedidos p
    JOIN itens_pedido ip ON ip.pedido_id = p.pedido_id
    WHERE p.pedido_id = v_pedido;
END //
DELIMITER ;

-- Testes do Desafio 01
-- 1) Thamires de Campos Luz quer 1 "Vienense"
SET @cli_thamires = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Thamires de Campos Luz%' LIMIT 1);
SET @piz_vienense = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Vienense%' LIMIT 1);
CALL pedidoDeUmItem(@cli_thamires, @piz_vienense, 1);

-- 2) Everton Jose de Souza quer 2 "Toscana"
SET @cli_everton = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Everton%' AND nome LIKE '%Souza%' LIMIT 1);
SET @piz_toscana = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Toscana%' LIMIT 1);
CALL pedidoDeUmItem(@cli_everton, @piz_toscana, 2);

-- 3) Silvia Roberta de Jesus Garcia quer 1 "Canadense" e 2 "Cubanas"
SET @cli_silvia = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Silvia Roberta de Jesus Garcia%' LIMIT 1);
SET @piz_canadense = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Canadense%' LIMIT 1);
SET @piz_cubana = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Cubana%' LIMIT 1);

CALL pedidoDeUmItem(@cli_silvia, @piz_canadense, 1);
SET @pedido_silvia = LAST_INSERT_ID();

INSERT INTO itens_pedido (pedido_id, pizza_id, quantidade, valor)
VALUES (@pedido_silvia, @piz_cubana, 2, (SELECT valor FROM pizzas WHERE pizza_id = @piz_cubana LIMIT 1));

CALL atulizaValorPedido(@pedido_silvia);
SELECT * FROM pedidos WHERE pedido_id = @pedido_silvia;
SELECT * FROM itens_pedido WHERE pedido_id = @pedido_silvia;