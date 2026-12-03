<?php
declare(strict_types=1);
interface Repository { public function all(): array; public function save(array $data, int $id=0): void; public function delete(int $id): void; }
final class SqlRepository implements Repository {
    public function __construct(private PDO $db, private string $table, private array $fields) {}
    public function all(): array { return $this->db->query("SELECT * FROM {$this->table} ORDER BY id DESC")->fetchAll(); }
    public function save(array $data,int $id=0): void {
        // Identificadores vêm apenas da configuração interna, nunca da requisição.
        $values = array_map(fn($f)=>$data[$f],$this->fields);
        if ($id) { $set=implode(',',array_map(fn($f)=>"$f=?",$this->fields)); $this->db->prepare("UPDATE {$this->table} SET $set WHERE id=?")->execute([...$values,$id]); }
        else { $cols=implode(',',$this->fields); $marks=implode(',',array_fill(0,count($values),'?')); $this->db->prepare("INSERT INTO {$this->table} ($cols) VALUES ($marks)")->execute($values); }
    }
    public function delete(int $id): void { $this->db->prepare("DELETE FROM {$this->table} WHERE id=?")->execute([$id]); }
}
