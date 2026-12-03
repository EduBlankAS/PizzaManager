# Roteiro de testes manuais

Resultados esperados (a confirmar executando o sistema; não são evidência de testes realizados).

| Caso | Ação | Resultado esperado |
|---|---|---|
| CRUD | Cadastrar, editar, excluir um cliente sem pedidos | Alterações persistidas |
| Venda | Pedido com 1 Calabresa grande e 1 Refrigerante | R$ 71,90; farinha -300 g; refrigerante -1 un; demais ingredientes conforme ficha |
| Rollback | Tentar pedido de 999 pizzas usando estoque inicial | Pedido não gravado; estoque e movimentações inalterados |
| Estorno | Cancelar pedido recebido | Estoque recomposto, histórico preservado |
| Integridade | Excluir cliente associado a pedido | Operação rejeitada |
| Relatórios | Finalizar pedido passando por Em preparo | Venda aparece no relatório e no painel |
| Diária | Registrar freelancer e diária de R$ 100; marcar pago | Relatório reflete pagamento |
| Unicidade | Registrar outra diária do mesmo freelancer na mesma data | Operação rejeitada |
| Persistência | docker compose down; docker compose up -d | Registros permanecem |

Registre prints reais dos casos após testar. Não use resultados esperados como se fossem resultados observados.
