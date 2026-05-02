# Análise de Mercado: Dropshipping de Ferramentas

Um projeto de análise de dados usando SQL. Comecei estudando SQL e peguei um projeto real para aprender na prática.

---

## O Projeto

Fiz uma análise de viabilidade para entrar no mercado de dropshipping de ferramentas. Pesquisei dados públicos do Mercado Livre, Google Trends e preços de distribuidoras. Com esses dados, estruturei um banco de dados manualmente com ajuda de IA para partes da sintaxe e depois fiz as análises usando SQL.

O foco deste repositório é mostrar as análises SQL que fiz, não a estrutura do banco.

---

## Estrutura

```
analise-mercado-ferramentas-dropshipping/
├── README.md
├── .gitignore
├── dados/
│   └── 01_schema.sql              (banco estruturado manualmente com ajuda de IA)
├── analises/
│   ├── 02_analise_mercado.sql     (minhas queries de análise)
│   ├── 03_analise_riscos.sql      (minhas queries de risco)
│   └── 04_recomendacao.sql        (minhas queries de recomendação)
└── docs/
    ├── APRENDIZADOS.md            (o que aprendi fazendo)
    └── CONCLUSAO.md               (o que aconteceu depois)
```

---

## O Que Descobri

### Sobre o Mercado

Tem 3 segmentos diferentes:

- **Ferramentas Manuais** (martelo, chave, alicate): ticket baixo (R$45-80), muita concorrência, margem ruim
- **Ferramentas Elétricas** (furadeira, parafusadeira): ticket melhor (R$180-460), menos concorrência, margem interessante
- **EPI/Segurança**: ticket médio, boa recorrência

A conclusão foi que ferramentas manuais não vale a pena, mas ferramentas elétricas tem chance.

### Sazonalidade

Tem dois períodos bons:
- Janeiro a Março (FGTS, reformas de início de ano)
- Outubro a Novembro (Black Friday, reformas de fim de ano)

E um período ruim (junho-julho) quando construção civil desacelera.

### Quem Compra

Não é o consumidor casual. Quem compra ferramentas online de forma recorrente é profissional autônomo (eletricista, encanador, pedreiro). Isso muda tudo - preço, prazos, relacionamento.

---

## Os Riscos

Tem vários riscos que podem derrubar o negócio:

1. **Atraso do fornecedor** - Se atrasar, o Mercado Livre penaliza o ranking. Isso é crítico.
2. **Falta de dinheiro** - Precisa de R$3-5k/mês só em anúncio, além do estoque
3. **Ruptura de estoque** - Se o produto sai do estoque, perde visibilidade
4. **Devoluções** - Ferramentas elétricas têm taxa de devolução alta
5. **Algoritmo do Mercado Livre** - Se a plataforma muda, você sofre

---

## A Recomendação

Dá pra entrar, mas com cuidado:

- Precisa de R$5k no mínimo (R$3k estoque + R$2k anúncio)
- Focar em ferramentas elétricas de marcas intermediárias (Vonder, Worker, Gamma)
- Começar com 10-15 produtos, não lançar 100 SKUs de uma vez
- Validar o fornecedor ANTES de investir

Projeção realista pro primeiro trimestre: R$8-12k de faturamento, R$1-2k de lucro. Nada de ficar rico rápido.

---

## Nível Técnico

Esse projeto foi feito no começo da minha jornada em SQL. Domino com segurança SELECT, WHERE, ORDER BY, filtros com AND/OR/LIKE/IN/BETWEEN e agregações com GROUP BY, HAVING, COUNT e AVG.

Quando a análise exigiu algo além disso — CASE WHEN, EXTRACT, subconsultas — usei IA pra aprender a sintaxe e documentei nos comentários do código o que aprendi e por que precisei. Não escondo isso: faz parte do processo.

---

## Como Fiz

### Banco de Dados

O banco foi estruturado manualmente com ajuda de IA para partes da sintaxe. Tem essas tabelas:
- **categorias**: os tipos de ferramentas
- **produtos**: cada produto com preço de venda e custo
- **pedidos**: cada pedido com status (concluído, cancelado, etc)
- **itens_pedido**: cada item dentro de um pedido
- **sazonalidade_mensal**: dados de busca por mês
- **concorrencia_mercado**: quantos vendedores tem em cada categoria

### As Análises (SQL)

Fiz 8 queries principais pra responder perguntas específicas:

1. **Receita real vs bruta** - Mostrar quanto realmente ganha (sem contar cancelados)
2. **Ticket médio** - Qual categoria tem ticket maior
3. **Margem percentual** - Quais produtos são mais lucrativos
4. **Sazonalidade** - Quando vende mais
5. **Clientes recorrentes** - Quantos clientes compram mais de uma vez
6. **Taxa de cancelamento** - Qual categoria tem mais devoluções
7. **Estoque baixo** - Quais produtos vão faltar
8. **Produtos sem vendas** - O que não tá vendendo

Cada query tem comentários explicando o que faz e por que fiz daquele jeito.

---

## Arquivos

### 01_schema.sql

Estrutura do banco com decisões de modelagem comentadas.

### 02_analise_mercado.sql

As queries que respondem: qual tipo de ferramenta dá mais dinheiro? Quando investir em anúncio? Qual é a margem real?

Aqui tá o meu trabalho mesmo. Cada query tem comentários explicando o raciocínio.

### 03_analise_riscos.sql

Queries que mostram os riscos: produtos com estoque baixo, taxa de devolução, fluxo de caixa, matriz de risco consolidada.

### 04_recomendacao.sql

Consolida tudo em cenários e a recomendação final. Mostra o resumo executivo, cenários financeiros, produtos recomendados.

### APRENDIZADOS.md

Documentei os erros que cometi nas queries, como corrigi, e as técnicas SQL que aprendi no processo.

### CONCLUSAO.md

O que aconteceu depois que entreguei a análise. Como Otávio usou os dados pra tomar a decisão.

---

## Dados

Os dados são simulados mas baseados em pesquisa real:
- Preços reais do Mercado Livre
- Tendências de busca do Google Trends
- Preços de atacado de distribuidoras
- Padrões reais de sazonalidade em construção civil

---

## Por Que Fiz Assim

Quando comecei a aprender SQL, sentia que os exercícios da internet não ensinavam nada. Então peguei um problema real e resolvi com SQL. Errei bastante no caminho, mas foi aí que aprendi.

Documentei tudo honestamente:
- Mostro as queries erradas que fiz
- Explico por que estavam erradas
- Mostro como corrigi
- Digo quando tive que pesquisar ou pedir ajuda pra aprender algo novo

Acho que é mais útil que um projeto "perfeito" que parece que foi feito por IA.

---

## Licença

Público. Use como quiser.
