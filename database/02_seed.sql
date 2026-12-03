USE pizzamanager;
INSERT INTO clientes(nome,telefone) VALUES ('Consumidor balcão',''),('Cliente demonstração','');
INSERT INTO produtos(nome,tipo,preco) VALUES ('Calabresa grande','Pizza',59.90),('Margherita grande','Pizza',54.90),('Refrigerante 2 L','Bebida',12.00);
INSERT INTO ingredientes(nome,unidade,estoque,minimo) VALUES ('Farinha','g',15000,3000),('Muçarela','g',8000,1500),('Calabresa','g',5000,1000),('Molho de tomate','g',4000,1000),('Refrigerante 2 L','un',24,5),('Manjericão','g',300,50);
INSERT INTO receitas VALUES (1,1,300),(1,2,250),(1,3,200),(1,4,100),(2,1,300),(2,2,250),(2,4,100),(2,6,10),(3,5,1);
INSERT INTO movimentacoes(ingrediente_id,tipo,quantidade) SELECT id,'Entrada',estoque FROM ingredientes WHERE estoque>0;
INSERT INTO freelancers(nome,funcao,valor_diaria) VALUES ('Trabalhador exemplo','Forno',100),('Auxiliar exemplo','Atendimento',100);
