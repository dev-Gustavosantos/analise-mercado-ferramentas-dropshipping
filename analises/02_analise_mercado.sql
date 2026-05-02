-- ANÁLISE DE MERCADO: Ticket Médio, Margem e Sazonalidade
-- ============================================================================
-- Queries que respondem: qual tipo de ferramenta dá mais dinheiro?
-- quando investir em anúncio? qual é a margem real?
-- ============================================================================

-- QUERY 1: Receita real vs receita bruta
-- ============================================================================
-- Otávio queria saber quanto ele realmente ganharia. No início, eu contava
-- todos os pedidos na receita, inclusive os cancelados. Aprendi da pior forma
-- que isso inflava os números e distorcia toda a análise.
--
-- VERSÃO 1 (ERRADA - comentada para mostrar o processo):
-- SELECT
--     COUNT(id_pedido) AS total_pedidos,
--     SUM(valor_total) AS receita_bruta
-- FROM pedidos;
-- ❌ Problema: conta pedidos cancelados como se fossem vendas reais
--
-- VERSÃO 2 (CORRIGIDA):
-- Aqui eu precisava usar CASE WHEN. Pedi ajuda pra IA e aprendi que é tipo
-- um "se/senão" dentro do SQL. Funciona assim: se o status é 'concluido',
-- conta esse pedido; senão, ignora.

SELECT
    COUNT(CASE WHEN status = 'concluido' THEN 1 END) AS pedidos_concluidos,
    SUM(CASE WHEN status = 'concluido' THEN valor_total ELSE 0 END) AS receita_real,
    COUNT(CASE WHEN status = 'cancelado' THEN 1 END) AS pedidos_cancelados,
    ROUND(
        (COUNT(CASE WHEN status = 'cancelado' THEN 1 END) * 100.0) / 
        COUNT(id_pedido), 
        2
    ) AS taxa_cancelamento_pct
FROM pedidos;

-- ============================================================================
-- QUERY 2: Ticket médio por categoria
-- ============================================================================
-- Otávio precisava saber onde focar os esforços. Cada categoria tem um
-- ticket diferente e isso muda a estratégia de anúncio.

SELECT
    c.nome AS categoria,
    COUNT(DISTINCT p.id_pedido) AS total_pedidos,
    ROUND(AVG(p.valor_total), 2) AS ticket_medio,
    MIN(p.valor_total) AS ticket_minimo,
    MAX(p.valor_total) AS ticket_maximo
FROM pedidos p
INNER JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
INNER JOIN produtos prod ON ip.id_produto = prod.id_produto
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE p.status = 'concluido'
GROUP BY c.id_categoria, c.nome
ORDER BY ticket_medio DESC;

-- ============================================================================
-- QUERY 3: Margem percentual por produto
-- ============================================================================
-- Aqui eu precisava calcular a margem percentual mas não sabia como fazer
-- a divisão dentro do SELECT. Usei IA para entender a sintaxe e aprendi
-- que dá pra colocar expressões matemáticas direto no SELECT.
-- Faz sentido — vou usar isso de novo com certeza.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.preco_venda,
    prod.preco_custo,
    ROUND(
        ((prod.preco_venda - prod.preco_custo) / prod.preco_custo) * 100, 
        2
    ) AS margem_percentual,
    prod.preco_venda - prod.preco_custo AS margem_absoluta
FROM produtos prod
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE prod.ativo = TRUE
ORDER BY margem_percentual DESC;

-- ============================================================================
-- QUERY 4: Sazonalidade por mês
-- ============================================================================
-- Otávio não sabia quando investir em anúncio. Os dados mostram picos claros.
-- EXTRACT foi novidade pra mim. A IA me mostrou que dá pra puxar
-- só o mês de uma data sem precisar de ferramenta externa.

SELECT
    EXTRACT(MONTH FROM p.data_pedido) AS mes,
    COUNT(DISTINCT p.id_pedido) AS total_pedidos,
    SUM(CASE WHEN p.status = 'concluido' THEN p.valor_total ELSE 0 END) AS receita_mes
FROM pedidos p
WHERE YEAR(p.data_pedido) = 2024
GROUP BY EXTRACT(MONTH FROM p.data_pedido)
ORDER BY mes;

-- ============================================================================
-- QUERY 5: Clientes que compram mais de uma vez
-- ============================================================================
-- Otávio achava que cada venda era de um cliente diferente. Mas os dados
-- mostram que tem clientes que compram mais de uma vez — e isso muda tudo
-- sobre a estratégia de fidelização.

SELECT
    id_cliente,
    COUNT(id_pedido) AS total_compras,
    SUM(valor_total) AS valor_total_gasto
FROM pedidos
WHERE status = 'concluido'
GROUP BY id_cliente
HAVING COUNT(id_pedido) > 1
ORDER BY total_compras DESC;

-- ============================================================================
-- QUERY 6: Taxa de cancelamento por categoria
-- ============================================================================
-- Qual categoria tem mais risco de cancelamento? Isso afeta a reputação
-- no Mercado Livre e o ranking.

SELECT
    c.nome AS categoria,
    COUNT(CASE WHEN p.status = 'cancelado' THEN 1 END) AS cancelados,
    COUNT(p.id_pedido) AS total_pedidos,
    ROUND(
        (COUNT(CASE WHEN p.status = 'cancelado' THEN 1 END) * 100.0) / 
        COUNT(p.id_pedido), 
        2
    ) AS taxa_cancelamento_pct
FROM pedidos p
INNER JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
INNER JOIN produtos prod ON ip.id_produto = prod.id_produto
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nome
ORDER BY taxa_cancelamento_pct DESC;

-- ============================================================================
-- QUERY 7: Produtos com estoque baixo (alerta operacional)
-- ============================================================================
-- Esse é o tipo de query que Otávio precisa rodar todo dia para não
-- ficar sem estoque no fornecedor.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.estoque
FROM produtos prod
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE prod.estoque < 10
ORDER BY prod.estoque ASC;

-- ============================================================================
-- QUERY 8: Produtos sem nenhuma venda no período
-- ============================================================================
-- Esses produtos estão puxando a margem média pra baixo. Otávio deveria
-- considerar remover do catálogo ou reprojetar a estratégia de preço.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.preco_venda,
    prod.preco_custo
FROM produtos prod
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE prod.id_produto NOT IN (
    SELECT DISTINCT id_produto FROM itens_pedido
)
AND prod.ativo = TRUE
ORDER BY prod.preco_venda DESC;
