-- ============================================================================
-- ANÁLISE DE RISCOS: Operacional, Mercado e Financeiro
-- ============================================================================
-- Queries que identificam os principais riscos que Otávio vai enfrentar
-- se entrar nesse mercado.
-- ============================================================================

-- ============================================================================
-- RISCOS OPERACIONAIS
-- ============================================================================

-- QUERY 1: Produtos com estoque crítico
-- ============================================================================
-- Se o fornecedor atrasar e o produto sai do estoque, o Mercado Livre
-- penaliza o ranking. Esse é um dos maiores riscos operacionais.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.estoque AS estoque_atual
FROM produtos prod
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE prod.estoque < 5
ORDER BY prod.estoque ASC;

-- ============================================================================
-- RISCOS DE MERCADO
-- ============================================================================

-- QUERY 2: Produtos com vendas muito baixas
-- ============================================================================
-- Se um produto nao vende, pode ser problema de visibilidade no algoritmo.
-- Aqui a gente ve quais produtos estao "invisiveis" apesar de ter estoque.
-- DATE_SUB(CURDATE(), INTERVAL 90 DAY) = pega a data de 90 dias atras.
-- Aprendi isso com IA quando precisei filtrar por periodo.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.estoque,
    COUNT(DISTINCT p.id_pedido) AS vendas_ultimos_90_dias
FROM produtos prod
LEFT JOIN itens_pedido ip ON prod.id_produto = ip.id_produto
LEFT JOIN pedidos p ON ip.id_pedido = p.id_pedido 
    AND p.data_pedido >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
WHERE prod.ativo = TRUE
GROUP BY prod.id_produto, prod.nome, c.nome, prod.estoque
HAVING COUNT(DISTINCT p.id_pedido) < 2
ORDER BY vendas_ultimos_90_dias ASC;

-- ============================================================================
-- RISCOS FINANCEIROS
-- ============================================================================

-- QUERY 3: Taxa de devolução por categoria
-- ============================================================================
-- Ferramentas elétricas têm taxa de devolução maior que a média.
-- Cada devolução é um chargeback potencial que consome margem.

SELECT
    c.nome AS categoria,
    COUNT(CASE WHEN p.status = 'concluido' THEN 1 END) AS pedidos_concluidos,
    COUNT(CASE WHEN p.status = 'cancelado' THEN 1 END) AS cancelados,
    ROUND(
        (COUNT(CASE WHEN p.status = 'cancelado' THEN 1 END) * 100.0) / 
        COUNT(p.id_pedido), 
        2
    ) AS taxa_devolucao_pct
FROM pedidos p
INNER JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
INNER JOIN produtos prod ON ip.id_produto = prod.id_produto
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nome
ORDER BY taxa_devolucao_pct DESC;

-- ============================================================================
-- QUERY 4: Receita mensal e lucro estimado
-- ============================================================================
-- O Mercado Livre repassa o dinheiro em até 14 dias. Isso significa que
-- Otávio precisa de capital de giro para anúncio enquanto espera receber.
-- Aqui eu simplifiquei: em vez de calcular o primeiro dia do mês com
-- DATE_SUB (que é complicado), agrupei por mês usando EXTRACT.

SELECT
    EXTRACT(MONTH FROM p.data_pedido) AS mes,
    SUM(CASE WHEN p.status = 'concluido' THEN p.valor_total ELSE 0 END) AS receita_concluida,
    ROUND(
        SUM(CASE WHEN p.status = 'concluido' THEN p.valor_total ELSE 0 END) * 0.15, 
        2
    ) AS comissao_mercado_livre,
    ROUND(
        SUM(CASE WHEN p.status = 'concluido' THEN p.valor_total ELSE 0 END) * 0.85, 
        2
    ) AS valor_liquido_recebivel
FROM pedidos p
WHERE p.status IN ('concluido', 'cancelado')
GROUP BY EXTRACT(MONTH FROM p.data_pedido)
ORDER BY mes DESC;

-- ============================================================================
-- QUERY 5: Matriz de risco resumida
-- ============================================================================
-- Aqui a gente consolida os principais riscos em um único view.
-- Essa query é mais para documentação do que para análise diária.
-- UNION ALL = junta resultados de várias queries em uma só. Aprendi com IA
-- quando precisei consolidar dados de diferentes fontes em um único resultado.

SELECT
    'Atraso do fornecedor' AS risco,
    'Alta' AS probabilidade,
    'Alto' AS impacto,
    'Crítico' AS nivel_risco
UNION ALL
SELECT
    'Ruptura de estoque',
    'Média',
    'Alto',
    'Alto'
UNION ALL
SELECT
    'Entrada de grandes players',
    'Baixa',
    'Alto',
    'Médio'
UNION ALL
SELECT
    'Sazonalidade mal calculada',
    'Média',
    'Médio',
    'Médio'
UNION ALL
SELECT
    'Chargeback e devoluções',
    'Média',
    'Baixo',
    'Baixo'
UNION ALL
SELECT
    'Falta de capital de giro',
    'Alta',
    'Alto',
    'Crítico'
UNION ALL
SELECT
    'Dependência do algoritmo do ML',
    'Alta',
    'Médio',
    'Médio'
ORDER BY risco;
