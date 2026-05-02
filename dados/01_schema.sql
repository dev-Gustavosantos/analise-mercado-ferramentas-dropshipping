-- ============================================================================
-- SCHEMA: Análise de Mercado de Ferramentas para Dropshipping
-- ============================================================================
-- Projeto: Análise de viabilidade para Otávio entrar no mercado de 
-- ferramentas elétricas via dropshipping
--
-- Decisões de modelagem explicadas:
-- 1. Separei pedidos de itens_pedido porque precisava calcular ticket médio
--    por item, não só por pedido. Aprendi isso da pior forma no meio do projeto.
-- 2. Criei tabela de categorias separada mesmo com poucos registros — pensando
--    em escalabilidade e em facilitar GROUP BY nas análises.
-- 3. Adicionei preco_custo depois de começar as análises. Típico erro de quem
--    está aprendendo, mas documentado e corrigido.
-- ============================================================================

-- Tabela de categorias de produtos
CREATE TABLE categorias (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de produtos
-- Nota: adicionei preco_custo depois de perceber que não conseguia calcular
-- margem sem ele. Refiz a modelagem no meio do projeto.
CREATE TABLE produtos (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    preco_venda DECIMAL(10, 2) NOT NULL,
    preco_custo DECIMAL(10, 2) NOT NULL,
    estoque INT DEFAULT 0,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- Tabela de pedidos
-- Separei de itens_pedido porque cada pedido pode ter vários itens
-- e preciso calcular métricas diferentes para cada nível.
CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    data_pedido DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    -- Status possíveis: 'pendente', 'enviado', 'concluido', 'cancelado'
    -- Padronizei isso depois de usar texto livre no início.
    valor_total DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de itens do pedido
-- Cada pedido tem N itens. Isso permite análises mais granulares.
CREATE TABLE itens_pedido (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

-- Tabela de sazonalidade (dados agregados do Google Trends)
-- Simulada com base em pesquisa real de termos como "furadeira", "martelo", "EPI trabalho"
CREATE TABLE sazonalidade_mensal (
    id_sazonalidade INT PRIMARY KEY AUTO_INCREMENT,
    mes INT NOT NULL,
    termo_busca VARCHAR(100) NOT NULL,
    indice_busca INT NOT NULL,
    -- Índice de 0 a 100, onde 100 é o pico de buscas do período
    ano INT DEFAULT 2024
);

-- Tabela de concorrência (dados simulados do Mercado Livre)
-- Contagem de vendedores ativos por subcategoria com +100 vendas/mês
CREATE TABLE concorrencia_mercado (
    id_concorrencia INT PRIMARY KEY AUTO_INCREMENT,
    categoria VARCHAR(100) NOT NULL,
    vendedores_ativos INT NOT NULL,
    ticket_medio DECIMAL(10, 2),
    margem_media_pct DECIMAL(5, 2),
    data_coleta DATE DEFAULT CURDATE()
);

-- Índices para otimizar as queries mais comuns
CREATE INDEX idx_pedidos_data ON pedidos(data_pedido);
CREATE INDEX idx_pedidos_status ON pedidos(status);
CREATE INDEX idx_produtos_categoria ON produtos(id_categoria);
CREATE INDEX idx_itens_pedido ON itens_pedido(id_pedido);
CREATE INDEX idx_itens_produto ON itens_pedido(id_produto);
