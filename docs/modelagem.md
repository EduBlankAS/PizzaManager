# Modelagem relacional

```mermaid
erDiagram
 CLIENTES ||--o{ PEDIDOS : realiza
 PEDIDOS ||--o{ ITENS_PEDIDO : contem
 PRODUTOS ||--o{ ITENS_PEDIDO : vendido
 PRODUTOS ||--o{ RECEITAS : possui
 INGREDIENTES ||--o{ RECEITAS : compoe
 INGREDIENTES ||--o{ MOVIMENTACOES : registra
 PEDIDOS o|--o{ MOVIMENTACOES : origina
 FREELANCERS ||--o{ DIARIAS : trabalha
```

Nove tabelas: clientes, produtos, ingredientes, receitas, pedidos, itens_pedido, movimentacoes, freelancers e diarias. As fichas técnicas materializam a relação N:N entre produtos e ingredientes com chave composta. Itens de pedido preservam o preço praticado no momento da venda. Diárias usam unicidade de freelancer e data. Movimentações preservam o histórico de estoque e sua origem opcional em um pedido.

## Decisões técnicas

- PK e FK garantem identidade e integridade referencial. Restrições CHECK e tipos DECIMAL controlam valores e quantidades; ENUM restringe domínios simples.
- InnoDB e PDO: o serviço registra pedido, itens e movimentações em uma transação. Atualizações condicionais impedem estoque negativo; falhas provocam rollback. Bloqueios de linhas protegem a leitura de preços e o cancelamento concorrente.
- Cancelamento preserva histórico e estorna as quantidades realmente registradas, não a receita atual. Estados finais não são reabertos.
- Views `vw_pedidos` e `vw_estoque_baixo` centralizam consultas. Relatórios usam JOIN, LEFT JOIN, SUM, COUNT, AVG e GROUP BY. O script adicional demonstra HAVING e subconsulta.
- Consultas parametrizadas, escape de HTML, token CSRF, tratamento de exceções e credenciais locais configuráveis. O repositório genérico usa identificadores vindos apenas de uma configuração interna.
- O projeto prioriza Banco de Dados II. Usa encapsulamento e interface de repositório; não pretende demonstrar todos os pilares e relações de POO do roteiro de Programação II.
