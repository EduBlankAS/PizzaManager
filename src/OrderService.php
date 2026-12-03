<?php
declare(strict_types=1);
final class OrderService {
    public function __construct(private PDO $db) {}
    public function create(int $client,string $channel,string $payment,array $items): int {
        if (!$client || !$items || !in_array($channel,['Local','Retirada','Delivery'],true) || !in_array($payment,['Dinheiro','Pix','Cartao'],true)) throw new DomainException('Informe cliente, produtos, canal e pagamento.');
        $this->db->beginTransaction();
        try {
            $this->db->prepare('INSERT INTO pedidos(cliente_id,canal,pagamento) VALUES (?,?,?)')->execute([$client,$channel,$payment]);
            $id=(int)$this->db->lastInsertId();
            ksort($items);
            foreach($items as $product=>$qty) {
                if ($qty<1 || $qty>999) throw new DomainException('Quantidade inválida.');
                $s=$this->db->prepare('SELECT preco FROM produtos WHERE id=? FOR UPDATE'); $s->execute([$product]); $price=$s->fetchColumn();
                if ($price===false) throw new DomainException('Produto não encontrado.');
                $r=$this->db->prepare('SELECT ingrediente_id,quantidade FROM receitas WHERE produto_id=? ORDER BY ingrediente_id FOR UPDATE'); $r->execute([$product]); $recipe=$r->fetchAll();
                if (!$recipe) throw new DomainException('O produto precisa de uma ficha técnica de ingredientes.');
                $this->db->prepare('INSERT INTO itens_pedido(pedido_id,produto_id,quantidade,preco_unitario) VALUES (?,?,?,?)')->execute([$id,$product,$qty,$price]);
                foreach($recipe as $row) {
                    $amount=number_format((float)$row['quantidade']*$qty,3,'.','');
                    $u=$this->db->prepare('UPDATE ingredientes SET estoque=estoque-? WHERE id=? AND estoque>=?'); $u->execute([$amount,$row['ingrediente_id'],$amount]);
                    if ($u->rowCount()!==1) throw new DomainException('Estoque insuficiente. Nenhuma alteração do pedido foi gravada.');
                    $this->db->prepare("INSERT INTO movimentacoes(ingrediente_id,pedido_id,tipo,quantidade) VALUES (?,?,'Saida',?)")->execute([$row['ingrediente_id'],$id,$amount]);
                }
            }
            $this->db->commit(); return $id;
        } catch(Throwable $e) { if($this->db->inTransaction()) $this->db->rollBack(); throw $e; }
    }
    public function changeStatus(int $id,string $next): void {
        $allowed=['Recebido'=>['Em preparo','Cancelado'],'Em preparo'=>['No forno','Finalizado','Cancelado'],'No forno'=>['Finalizado','Cancelado'],'Finalizado'=>[],'Cancelado'=>[]];
        $this->db->beginTransaction();
        try {
            $q=$this->db->prepare('SELECT status FROM pedidos WHERE id=? FOR UPDATE');$q->execute([$id]);$old=$q->fetchColumn();
            if (!$old || !in_array($next,$allowed[$old],true)) throw new DomainException('Mudança de status inválida.');
            if ($next==='Cancelado') {
                $q=$this->db->prepare("SELECT ingrediente_id,SUM(quantidade) AS qtd FROM movimentacoes WHERE pedido_id=? AND tipo='Saida' GROUP BY ingrediente_id ORDER BY ingrediente_id");$q->execute([$id]);
                foreach($q->fetchAll() as $row) {
                    $this->db->prepare('UPDATE ingredientes SET estoque=estoque+? WHERE id=?')->execute([$row['qtd'],$row['ingrediente_id']]);
                    $this->db->prepare("INSERT INTO movimentacoes(ingrediente_id,pedido_id,tipo,quantidade) VALUES (?,?,'Estorno',?)")->execute([$row['ingrediente_id'],$id,$row['qtd']]);
                }
            }
            $this->db->prepare('UPDATE pedidos SET status=? WHERE id=?')->execute([$next,$id]);$this->db->commit();
        } catch(Throwable $e) { if($this->db->inTransaction()) $this->db->rollBack(); throw $e; }
    }
    public function stock(int $id,string $type,string $amount): void {
        if (!in_array($type,['Entrada','Saida'],true) || !is_numeric($amount) || (float)$amount<=0) throw new DomainException('Movimentação inválida.');
        $this->db->beginTransaction();
        try {
            $sql=$type==='Entrada'?'UPDATE ingredientes SET estoque=estoque+? WHERE id=?':'UPDATE ingredientes SET estoque=estoque-? WHERE id=? AND estoque>=?';
            $s=$this->db->prepare($sql); $s->execute($type==='Entrada'?[$amount,$id]:[$amount,$id,$amount]);
            if($s->rowCount()!==1) throw new DomainException('Ingrediente inexistente ou estoque insuficiente.');
            $this->db->prepare('INSERT INTO movimentacoes(ingrediente_id,tipo,quantidade) VALUES (?,?,?)')->execute([$id,$type,$amount]); $this->db->commit();
        } catch(Throwable $e) { if($this->db->inTransaction()) $this->db->rollBack(); throw $e; }
    }
}
