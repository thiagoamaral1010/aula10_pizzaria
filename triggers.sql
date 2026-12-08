USE pizzaria;

-- Gatilho que atualiza o valor total do pedido apos inserir um item
DROP TRIGGER IF EXISTS trg_atualiza_valor_pedido_insert;
DELIMITER //
CREATE TRIGGER trg_atualiza_valor_pedido_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE pedidos
    SET valor = (
        SELECT COALESCE(SUM(valor * quantidade), 0)
        FROM itens_pedido
        WHERE pedido_id = NEW.pedido_id
    )
    WHERE pedido_id = NEW.pedido_id;
END //
DELIMITER ;

-- =====================================================================
-- TESTES DO DESAFIO 02
-- =====================================================================

-- 1) Claudiane Mendes Trigueiro Silva: 2 "Aliche" + 1 "Firense"
SET @cli_claudiane = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Claudiane Mendes Trigueiro Silva%' LIMIT 1);
SET @piz_aliche = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Aliche%' LIMIT 1);
SET @piz_firense = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Firense%' LIMIT 1);

INSERT INTO pedidos (cliente_id, data, hora, valor)
VALUES (@cli_claudiane, CURDATE(), CURTIME(), 0.00);
SET @ped_claudiane = LAST_INSERT_ID();

INSERT INTO itens_pedido (pedido_id, pizza_id, quantidade, valor)
VALUES
    (@ped_claudiane, @piz_aliche, 2, (SELECT valor FROM pizzas WHERE pizza_id = @piz_aliche LIMIT 1)),
    (@ped_claudiane, @piz_firense, 1, (SELECT valor FROM pizzas WHERE pizza_id = @piz_firense LIMIT 1));

SELECT * FROM pedidos WHERE pedido_id = @ped_claudiane;

-- 2) Diogo Matos da Silva: 2 "Toscana" + 1 "Grega"
SET @cli_diogo = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Diogo Matos da Silva%' LIMIT 1);
SET @piz_toscana2 = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Toscana%' LIMIT 1);
SET @piz_grega = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Grega%' LIMIT 1);

INSERT INTO pedidos (cliente_id, data, hora, valor)
VALUES (@cli_diogo, CURDATE(), CURTIME(), 0.00);
SET @ped_diogo = LAST_INSERT_ID();

INSERT INTO itens_pedido (pedido_id, pizza_id, quantidade, valor)
VALUES
    (@ped_diogo, @piz_toscana2, 2, (SELECT valor FROM pizzas WHERE pizza_id = @piz_toscana2 LIMIT 1)),
    (@ped_diogo, @piz_grega, 1, (SELECT valor FROM pizzas WHERE pizza_id = @piz_grega LIMIT 1));

SELECT * FROM pedidos WHERE pedido_id = @ped_diogo;

-- 3) Eder Almeida Batista de Oliveira: 1 "Canadense" + 2 "Margherita"
SET @cli_eder = (SELECT cliente_id FROM clientes WHERE nome LIKE '%Eder Almeida Batista de Oliveira%' LIMIT 1);
SET @piz_canadense2 = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Canadense%' LIMIT 1);
SET @piz_margherita = (SELECT pizza_id FROM pizzas WHERE nome LIKE '%Margherita%' LIMIT 1);

INSERT INTO pedidos (cliente_id, data, hora, valor)
VALUES (@cli_eder, CURDATE(), CURTIME(), 0.00);
SET @ped_eder = LAST_INSERT_ID();

INSERT INTO itens_pedido (pedido_id, pizza_id, quantidade, valor)
VALUES
    (@ped_eder, @piz_canadense2, 1, (SELECT valor FROM pizzas WHERE pizza_id = @piz_canadense2 LIMIT 1)),
    (@ped_eder, @piz_margherita, 2, (SELECT valor FROM pizzas WHERE pizza_id = @piz_margherita LIMIT 1));

SELECT * FROM pedidos WHERE pedido_id = @ped_eder;