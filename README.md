# PizzaManager

Projeto acadêmico de Banco de Dados II — UNOESC, Ciência da Computação.
Integrante: Eduardo Blank Arrais Silva (confirmar autoria antes de entregar).

Sistema local de gerenciamento de pedidos, cardápio, estoque de ingredientes e diárias de freelancers de uma pizzaria. Dados iniciais fictícios.

## Como executar no Windows

1. Abra Docker Desktop e aguarde o motor iniciar. Extraia o ZIP e abra a pasta `PizzaManager` no VS Code.
2. Abra o terminal integrado na pasta que contém `compose.yaml`.
3. Execute `docker compose up -d --build` e depois `docker compose ps`.
4. Abra http://localhost:8088 (sistema) e http://localhost:8089 (Adminer).
5. Adminer: sistema MySQL, servidor `db`, usuário `pizza`, senha `pizza_demo_local`, banco `pizzamanager`.

As credenciais padrão são fictícias e servem apenas ao ambiente local. Para personalizar, copie `.env.example` para `.env` antes da primeira inicialização e ajuste as senhas. Não envie `.env` ao Git. Não exponha o serviço à internet: não há autenticação de usuários na aplicação.

Para desligar: `docker compose down`. Os dados são preservados no volume. Para consultar erros: `docker compose logs --tail=100 web db`. **Não** use `docker compose down -v` a menos que queira apagar permanentemente os dados e reinicializar os exemplos.

## Tecnologias e organização

- PHP 8.3, Apache, PDO, MySQL 8.4 (InnoDB), HTML, CSS, JavaScript e Docker Compose.
- `database/01_schema.sql`: estrutura e views; `02_seed.sql`: exemplos; `03_consultas.sql`: consultas demonstrativas (executar manualmente no Adminer).
- `src/Database.php`: conexão; `src/Repository.php`: interface e implementação CRUD; `src/OrderService.php`: regras transacionais.
- `public/`: interface web; `docs/`: modelagem, documentação e roteiro de testes.

## Funcionalidades

CRUD de clientes, produtos, ingredientes e freelancers; fichas técnicas N:N; pedidos com múltiplos itens e preço histórico; baixa automática de estoque; cancelamento com estorno; entradas/saídas avulsas; diárias e situação do pagamento; relatórios e painel. Registros históricos vinculados são protegidos contra exclusão por chaves estrangeiras.

## Demonstração de Banco de Dados II

Crie um pedido com uma pizza Calabresa grande e um refrigerante. Observe o estoque diminuir e as movimentações aparecerem. Tente registrar quantidade superior ao estoque: o pedido e todas as alterações devem ser revertidos. Cancele o primeiro pedido e observe o estorno. Registre outra venda, avance o status até Finalizado e consulte os relatórios. Consulte `docs/testes.md` para os resultados esperados.

## Limitações

Protótipo local acadêmico; não há autenticação, pagamento eletrônico, emissão fiscal ou integração de delivery. O cancelamento devolve o estoque contabilmente, o que pressupõe ingredientes reaproveitáveis; perdas reais devem ser registradas por saída avulsa. O campo de pagamento representa a forma prevista, não confirmação de pagamento. A validação de requisitos com o professor e os testes integrados devem ser registrados após execução real.
