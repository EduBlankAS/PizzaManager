USE pizzamanager;
-- INNER JOIN + agregação: produtos mais vendidos (pedidos finalizados)
SELECT pr.nome,SUM(i.quantidade) AS unidades,SUM(i.quantidade*i.preco_unitario) AS receita
FROM itens_pedido i JOIN produtos pr ON pr.id=i.produto_id JOIN pedidos p ON p.id=i.pedido_id
WHERE p.status='Finalizado' GROUP BY pr.id,pr.nome ORDER BY unidades DESC;
-- LEFT JOIN: clientes sem pedidos
SELECT c.id,c.nome FROM clientes c LEFT JOIN pedidos p ON p.cliente_id=c.id WHERE p.id IS NULL;
-- GROUP BY + HAVING
SELECT cliente_id,COUNT(*) AS quantidade FROM pedidos WHERE status='Finalizado' GROUP BY cliente_id HAVING COUNT(*)>=2;
-- Subconsulta: produtos acima do preço médio
SELECT nome,preco FROM produtos WHERE preco>(SELECT AVG(preco) FROM produtos);
-- View: total e ticket médio por dia
SELECT DATE(criado_em) AS dia,COUNT(*) AS pedidos,SUM(total) AS faturamento,AVG(total) AS ticket_medio FROM vw_pedidos WHERE status='Finalizado' GROUP BY DATE(criado_em) ORDER BY dia DESC;
SELECT * FROM vw_estoque_baixo;
-- Despesas com diárias
SELECT f.nome,SUM(d.valor) AS total,SUM(CASE WHEN d.pago=1 THEN d.valor ELSE 0 END) AS pago FROM freelancers f JOIN diarias d ON d.freelancer_id=f.id GROUP BY f.id,f.nome;
