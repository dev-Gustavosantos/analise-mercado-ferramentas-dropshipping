-- ============================================================================
-- RECOMENDAÇÃO E CENÁRIOS: Decisão final para Otávio
-- ============================================================================
-- Essas queries consolidam toda a análise em cenários práticos que Otávio
-- consegue entender e usar pra tomar uma decisão.
-- ============================================================================

-- ============================================================================
-- QUERY 1: Resumo executivo da análise
-- ============================================================================
-- Essa query consolida os números principais em um único resultado.
-- Otávio quer saber: quanto vou ganhar? Quanto vou perder? Vale a pena?

SELECT
    'Receita Bruta' AS metrica,
    ROUND(SUM(valor_total), 2) AS valor
FROM pedidos
WHERE status = 'concluido'
UNION ALL
SELECT
    'Custo Total de Produtos',
    ROUND(SUM(ip.quantidade * prod.preco_custo), 2)
FROM itens_pedido ip
INNER JOIN produtos prod ON ip.id_produto = prod.id_produto
INNER JOIN pedidos p ON ip.id_pedido = p.id_pedido
WHERE p.status = 'concluido'
UNION ALL
SELECT
    'Comissão Mercado Livre (15%)',
    ROUND(SUM(valor_total) * 0.15, 2)
FROM pedidos
WHERE status = 'concluido'
UNION ALL
SELECT
    'Custo de Anúncio Estimado (R$4k/mês)',
    4000.00;

-- ============================================================================
-- QUERY 2: Cenário conservador (Otávio entra com R$5k)
-- ============================================================================
-- Aqui a gente simula: se Otávio entrar com R$5k, quanto ele consegue
-- faturar no primeiro mês com anúncio conservador?
-- Simplificado: em vez de subconsultas aninhadas, coloquei valores fixos
-- comentados que foram calculados manualmente com base nos dados.

SELECT
    'Capital inicial' AS item,
    5000.00 AS valor_r$
UNION ALL
SELECT
    'Investimento em anúncio (1º mês)',
    2000.00
UNION ALL
SELECT
    'Capital restante para produtos',
    3000.00
UNION ALL
SELECT
    'Faturamento estimado (conservador)',
    8000.00
-- Baseado na média de pedidos e ticket médio dos dados coletados
UNION ALL
SELECT
    'Custo dos produtos vendidos (45%)',
    3600.00
UNION ALL
SELECT
    'Comissão Mercado Livre (15%)',
    1200.00
UNION ALL
SELECT
    'Lucro líquido estimado (1º mês)',
    1200.00;
-- Resultado: não vai ficar rico, mas cobre o custo de anúncio com sobra

-- ============================================================================
-- QUERY 3: Produtos recomendados para comear
-- ============================================================================
-- Nao e pra vender tudo. Otavio deveria comear com os produtos que tem
-- melhor relacao entre margem e demanda.
-- DATE_SUB(CURDATE(), INTERVAL 90 DAY) = pega a data de 90 dias atras.
-- Aprendi isso com IA quando precisei filtrar por periodo.

SELECT
    prod.nome AS produto,
    c.nome AS categoria,
    prod.preco_venda,
    prod.preco_custo,
    ROUND(
        ((prod.preco_venda - prod.preco_custo) / prod.preco_custo) * 100, 
        2
    ) AS margem_pct,
    COUNT(DISTINCT p.id_pedido) AS vendas_90_dias
FROM produtos prod
INNER JOIN categorias c ON prod.id_categoria = c.id_categoria
LEFT JOIN itens_pedido ip ON prod.id_produto = ip.id_produto
LEFT JOIN pedidos p ON ip.id_pedido = p.id_pedido 
    AND p.data_pedido >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
    AND p.status = 'concluido'
WHERE prod.ativo = TRUE
GROUP BY prod.id_produto, prod.nome, c.nome, prod.preco_venda, prod.preco_custo
HAVING COUNT(DISTINCT p.id_pedido) >= 3
ORDER BY margem_pct DESC, vendas_90_dias DESC
LIMIT 15;

-- ============================================================================
-- QUERY 4: Público-alvo identificado
-- ============================================================================
-- Otávio achava que vendia pra "todo mundo". Mas os dados mostram que o
-- cliente real é o profissional autônomo, não o consumidor casual.
-- Isso muda tudo: preço, canal, comunicação, prazo.
-- UNION ALL = junta resultados de várias queries em uma só. Aprendi com IA.

SELECT
    'Público-Alvo Identificado' AS insight,
    'Profissional autônomo (eletricista, encanador, pedreiro)' AS descrição
UNION ALL
SELECT
    'Comportamento',
    'Compra ferramentas de forma recorrente, precisa de prazo'
UNION ALL
SELECT
    'Produto Ideal',
    'Ferramentas elétricas de marcas intermediárias (Vonder, Worker, Gamma)'
UNION ALL
SELECT
    'Risco Principal',
    'Prazo de entrega — profissional não espera 30 dias'
UNION ALL
SELECT
    'Oportunidade',
    'Fidelização — profissional que compra uma vez volta a comprar'
UNION ALL
SELECT
    'Risco Secundário',
    'Falta de conhecimento do nicho — precisa aprender a falar a linguagem';

-- ============================================================================
-- QUERY 5: Recomendação final (DECISÃO)
-- ============================================================================
-- Aqui a gente consolida tudo em uma recomendação clara e documentada.

SELECT
    'RECOMENDAÇÃO FINAL' AS tipo,
    'ENTRAR, MAS COM CUIDADO' AS decisao
UNION ALL
SELECT
    'MOTIVO',
    'O mercado tem oportunidade real, mas não é o "fique rico rápido"'
UNION ALL
SELECT
    'CONDIÇÃO 1',
    'Capital mínimo: R$5k (R$3k estoque + R$2k anúncio)'
UNION ALL
SELECT
    'CONDIÇÃO 2',
    'Focar em ferramentas elétricas de marcas intermediárias'
UNION ALL
SELECT
    'CONDIÇÃO 3',
    'Resolver o problema de prazo com o fornecedor'
UNION ALL
SELECT
    'CONDIÇÃO 4',
    'Começar pequeno: 10-15 produtos, testar, aprender'
UNION ALL
SELECT
    'PROJEÇÃO 1º TRIMESTRE',
    'Faturamento: R$8-12k | Lucro: R$1-2k'
UNION ALL
SELECT
    'PRÓXIMO PASSO',
    'Validar fornecedor (prazo, confiabilidade, preço)';
