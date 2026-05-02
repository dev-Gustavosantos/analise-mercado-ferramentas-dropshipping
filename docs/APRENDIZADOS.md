# Aprendizados: Análise de Mercado para Dropshipping

> Documentação honesta dos erros, descobertas e técnicas aprendidas durante este projeto.

---

##  Erros que Cometi (e Como Corrigi)

### Erro 1: Contar Cancelados na Receita

**O que fiz:** No início, criei uma query que somava `valor_total` de todos os pedidos, sem filtrar por status.

```sql
-- VERSÃO ERRADA
SELECT
    COUNT(id_pedido) AS total_pedidos,
    SUM(valor_total) AS receita_bruta
FROM pedidos;
```

**Por que era errado:** Isso contava pedidos cancelados como se fossem vendas reais. Se Otávio tinha 100 pedidos e 20 foram cancelados, eu estava dizendo que ele ganhou com esses 20 — quando na verdade ele perdeu.

**Como descobri:** Otávio perguntou: *"Mas essa receita aí inclui os cancelados?"* Eu não tinha pensado nisso. Fui verificar os dados e percebi que sim — e que isso distorcia toda a análise.

**Como corrigi:** Adicionei `CASE WHEN status = 'concluido'` para contar só as vendas reais.

```sql
-- VERSÃO CORRIGIDA
SELECT
    COUNT(CASE WHEN status = 'concluido' THEN 1 END) AS pedidos_concluidos,
    SUM(CASE WHEN status = 'concluido' THEN valor_total ELSE 0 END) AS receita_real
FROM pedidos;
```

**Lição:** Sempre questione seus dados. Se o resultado parece bom demais pra ser verdade, provavelmente é.

---

### Erro 2: Modelagem Incompleta (Faltava `preco_custo`)

**O que fiz:** Criei a tabela `produtos` sem o campo `preco_custo`.

```sql
-- VERSÃO INICIAL (INCOMPLETA)
CREATE TABLE produtos (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    preco_venda DECIMAL(10, 2) NOT NULL,
    estoque INT DEFAULT 0,
    --  Faltava preco_custo
);
```

**Por que era errado:** Quando comecei a fazer análise de margem, percebi que não conseguia calcular o lucro real sem saber quanto Otávio pagava pelos produtos.

**Como descobri:** Tentei escrever a query de margem e percebi que não tinha o dado. Tive que voltar e refazer a modelagem no meio do projeto.

**Como corrigi:** Adicionei `preco_custo` e documentei isso como um aprendizado.

```sql
-- VERSÃO CORRIGIDA
CREATE TABLE produtos (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    preco_venda DECIMAL(10, 2) NOT NULL,
    preco_custo DECIMAL(10, 2) NOT NULL,  --  Adicionado depois
    estoque INT DEFAULT 0,
);
```

**Lição:** Antes de criar o schema, pense em todas as análises que você vai precisar fazer. Se você não tiver o dado, não consegue responder a pergunta.

---

### Erro 3: Usar Texto Livre para `status`

**O que fiz:** Inicialmente, deixei o campo `status` como texto livre.

```sql
-- VERSÃO INICIAL (RUIM)
CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    status VARCHAR(20),  --  Texto livre = caos
);

-- Dados inseridos assim:
-- 'concluído', 'Concluído', 'CONCLUÍDO', 'finalizado', 'ok'
-- Tudo significava a mesma coisa, mas escrito diferente
```

**Por que era errado:** Quando tentei fazer `GROUP BY status`, os dados ficaram fragmentados. Um pedido era 'concluído', outro era 'Concluído' — o SQL tratava como valores diferentes.

**Como descobri:** Fiz uma query simples de contagem por status e vi que tinha 5 valores diferentes significando a mesma coisa.

**Como corrigi:** Padronizei para: `'pendente'`, `'enviado'`, `'concluido'`, `'cancelado'` (tudo minúsculo, sem acento).

```sql
-- VERSÃO CORRIGIDA
CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    status VARCHAR(20) NOT NULL,
    -- Status possíveis: 'pendente', 'enviado', 'concluido', 'cancelado'
);
```

**Lição:** Sempre padronize dados categóricos. Texto livre é inimigo de análise.

---

##  Descobertas Importantes

### Descoberta 1: O Público-Alvo Não É o Que Otávio Pensava

**O que Otávio achava:** "Ferramenta todo mundo precisa, então vou vender pra todo mundo."

**O que os dados mostraram:** O cliente que compra ferramenta online de forma recorrente é o **profissional autônomo** (eletricista, encanador, pedreiro), não o consumidor casual.

**Por que isso muda tudo:**
- Profissional compra por necessidade, não por impulso
- Profissional exige prazo — e prazo em dropshipping é o calcanhar de Aquiles
- Profissional é fidelizável — compra de novo se tiver boa experiência

**Impacto na análise:** Mudei toda a recomendação. Em vez de "venda pra todo mundo", ficou "foque em profissional autônomo com ferramentas elétricas de marcas intermediárias".

---

### Descoberta 2: Ferramentas Manuais Estão Saturadas

**O que Otávio queria:** Vender martelo, chave, alicate — ferramentas básicas.

**O que os dados mostraram:** +500 vendedores ativos no Mercado Livre vendendo a mesma coisa. Margem praticamente zero porque o frete consome tudo.

**Por que isso muda tudo:** Não é oportunidade, é armadilha. Otávio ia gastar R$5k em estoque e não conseguia vender porque tinha 500 concorrentes.

**Impacto na análise:** Recomendei ferramentas elétricas de marcas intermediárias em vez disso. Menos concorrência, melhor margem, cliente fidelizável.

---

### Descoberta 3: Sazonalidade é Real e Previsível

**O que Otávio achava:** "Vendo o ano todo, não tem sazonalidade."

**O que os dados mostraram:**
- Pico 1: Janeiro–Março (FGTS liberado, obras de início de ano)
- Pico 2: Outubro–Novembro (Black Friday + reformas de fim de ano)
- Vale: Junho–Julho (inverno, construção civil mais lenta)

**Por que isso muda tudo:** Otávio não pode investir em anúncio de forma uniforme. Precisa concentrar no pico e economizar no vale.

**Impacto na análise:** Criei query de sazonalidade para Otávio acompanhar mês a mês.

---

##  Técnicas SQL Aprendidas

### Técnica 1: CASE WHEN para Lógica Condicional

**O que aprendi:** Você pode colocar "se/senão" dentro do SQL.

```sql
-- Antes: eu fazia isso em Python
-- Depois: aprendi a fazer direto no SQL

SELECT
    COUNT(CASE WHEN status = 'concluido' THEN 1 ELSE 0 END) AS concluidos,
    COUNT(CASE WHEN status = 'cancelado' THEN 1 ELSE 0 END) AS cancelados
FROM pedidos;
```

**Quando usar:** Sempre que você precisa contar coisas diferentes na mesma query.

**Onde aprendi:** Pedi ajuda pra IA quando precisava calcular cancelados vs concluídos na mesma linha.

---

### Técnica 2: EXTRACT para Puxar Parte de Data

**O que aprendi:** Você pode puxar só o mês, ano, dia de uma data sem ferramenta externa.

```sql
-- Antes: eu não sabia como fazer isso
-- Depois: aprendi EXTRACT

SELECT
    EXTRACT(MONTH FROM data_pedido) AS mes,
    EXTRACT(YEAR FROM data_pedido) AS ano,
    COUNT(id_pedido) AS total_pedidos
FROM pedidos
GROUP BY EXTRACT(MONTH FROM data_pedido), EXTRACT(YEAR FROM data_pedido);
```

**Quando usar:** Sempre que você precisa agrupar por período (mês, trimestre, ano).

**Onde aprendi:** Pedi ajuda pra IA quando precisava fazer análise de sazonalidade.

---

### Técnica 3: Expressões Matemáticas no SELECT

**O que aprendi:** Você pode fazer contas direto no SELECT, não precisa fazer em Python depois.

```sql
-- Antes: eu puxava os dados e fazia conta em Python
-- Depois: aprendi a fazer no SQL

SELECT
    preco_venda,
    preco_custo,
    ROUND(
        ((preco_venda - preco_custo) / preco_custo) * 100, 
        2
    ) AS margem_percentual
FROM produtos;
```

**Quando usar:** Sempre que você precisa fazer contas com os dados (margem, desconto, taxa, etc.).

**Onde aprendi:** Pedi ajuda pra IA quando precisava calcular margem percentual.

---

### Técnica 4: Agregações com GROUP BY e HAVING

**O que aprendi:** `GROUP BY` agrupa dados, `HAVING` filtra grupos (diferente de `WHERE` que filtra linhas).

```sql
-- Contar quantas vezes cada cliente comprou
SELECT
    id_cliente,
    COUNT(id_pedido) AS total_compras
FROM pedidos
WHERE status = 'concluido'
GROUP BY id_cliente
HAVING COUNT(id_pedido) > 1;  -- Só clientes que compraram mais de uma vez
```

**Quando usar:** Sempre que você precisa fazer análise por grupo (por cliente, por categoria, por período).

**Onde aprendi:** Isso eu já sabia, mas reforcei fazendo análise de clientes recorrentes.

---

### Técnica 5: Subconsultas (Aprendi Mas Evito Usar)

**O que aprendi:** Você pode colocar uma query dentro de outra query.

```sql
-- Produtos que nunca foram vendidos
SELECT
    nome,
    preco_venda
FROM produtos
WHERE id_produto NOT IN (
    SELECT DISTINCT id_produto FROM itens_pedido
);
```

**Quando usar:** Quando você precisa filtrar por resultado de outra query.

**Onde aprendi:** Pedi ajuda pra IA quando precisava encontrar produtos sem vendas.

**Nota:** Subconsultas podem ficar lentas com dados grandes. Prefiro usar `LEFT JOIN` quando possível.

---

##  Próximos Passos para Aprender

1. **Window Functions:** Para análise de ranking, comparação com período anterior, etc.
2. **CTEs:** Para queries mais legíveis e reutilizáveis
3. **Performance:** Como otimizar queries com índices e EXPLAIN
4. **Visualização:** Conectar SQL com ferramentas de BI (Tableau, Power BI, etc.)

