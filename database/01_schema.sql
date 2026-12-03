USE pizzamanager;
CREATE TABLE clientes (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL,
 telefone VARCHAR(30) NOT NULL DEFAULT ''
) ENGINE=InnoDB;
CREATE TABLE produtos (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL UNIQUE,
 tipo ENUM('Pizza','Bebida') NOT NULL, preco DECIMAL(10,2) NOT NULL CHECK (preco > 0)
) ENGINE=InnoDB;
CREATE TABLE ingredientes (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL UNIQUE,
 unidade ENUM('g','ml','un') NOT NULL, estoque DECIMAL(12,3) NOT NULL DEFAULT 0 CHECK (estoque >= 0),
 minimo DECIMAL(12,3) NOT NULL DEFAULT 0 CHECK (minimo >= 0)
) ENGINE=InnoDB;
CREATE TABLE receitas (
 produto_id INT UNSIGNED NOT NULL, ingrediente_id INT UNSIGNED NOT NULL,
 quantidade DECIMAL(12,3) NOT NULL CHECK (quantidade > 0), PRIMARY KEY(produto_id,ingrediente_id),
 FOREIGN KEY(produto_id) REFERENCES produtos(id) ON DELETE CASCADE,
 FOREIGN KEY(ingrediente_id) REFERENCES ingredientes(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE pedidos (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, cliente_id INT UNSIGNED NOT NULL,
 canal ENUM('Local','Retirada','Delivery') NOT NULL,
 status ENUM('Recebido','Em preparo','No forno','Finalizado','Cancelado') NOT NULL DEFAULT 'Recebido',
 pagamento ENUM('Dinheiro','Pix','Cartao') NOT NULL,
 criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(cliente_id) REFERENCES clientes(id) ON DELETE RESTRICT,
 INDEX idx_pedidos_data_status(criado_em,status)
) ENGINE=InnoDB;
CREATE TABLE itens_pedido (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, pedido_id INT UNSIGNED NOT NULL, produto_id INT UNSIGNED NOT NULL,
 quantidade INT UNSIGNED NOT NULL CHECK (quantidade > 0), preco_unitario DECIMAL(10,2) NOT NULL CHECK (preco_unitario > 0),
 FOREIGN KEY(pedido_id) REFERENCES pedidos(id) ON DELETE RESTRICT,
 FOREIGN KEY(produto_id) REFERENCES produtos(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE movimentacoes (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, ingrediente_id INT UNSIGNED NOT NULL, pedido_id INT UNSIGNED NULL,
 tipo ENUM('Entrada','Saida','Estorno') NOT NULL, quantidade DECIMAL(12,3) NOT NULL CHECK (quantidade > 0),
 criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(ingrediente_id) REFERENCES ingredientes(id) ON DELETE RESTRICT,
 FOREIGN KEY(pedido_id) REFERENCES pedidos(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE freelancers (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL, funcao VARCHAR(80) NOT NULL,
 valor_diaria DECIMAL(10,2) NOT NULL CHECK(valor_diaria > 0)
) ENGINE=InnoDB;
CREATE TABLE diarias (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, freelancer_id INT UNSIGNED NOT NULL, data_trabalho DATE NOT NULL,
 valor DECIMAL(10,2) NOT NULL CHECK(valor > 0), pago BOOLEAN NOT NULL DEFAULT FALSE CHECK(pago IN (0,1)),
 FOREIGN KEY(freelancer_id) REFERENCES freelancers(id) ON DELETE RESTRICT,
 UNIQUE(freelancer_id,data_trabalho)
) ENGINE=InnoDB;
CREATE VIEW vw_pedidos AS
 SELECT p.id,p.cliente_id,c.nome AS cliente,p.canal,p.status,p.pagamento,p.criado_em,
 COALESCE(SUM(i.quantidade*i.preco_unitario),0) AS total
 FROM pedidos p JOIN clientes c ON c.id=p.cliente_id LEFT JOIN itens_pedido i ON i.pedido_id=p.id
 GROUP BY p.id,p.cliente_id,c.nome,p.canal,p.status,p.pagamento,p.criado_em;
CREATE VIEW vw_estoque_baixo AS SELECT id,nome,unidade,estoque,minimo FROM ingredientes WHERE estoque <= minimo;
