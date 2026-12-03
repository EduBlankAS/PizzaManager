<?php
declare(strict_types=1);
final class Database {
    public static function connect(): PDO {
        $host = getenv('DB_HOST') ?: 'db';
        $name = getenv('DB_NAME') ?: 'pizzamanager';
        $pdo = new PDO("mysql:host=$host;dbname=$name;charset=utf8mb4", getenv('DB_USER') ?: 'pizza', getenv('DB_PASSWORD') ?: 'pizza_demo_local', [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,PDO::ATTR_EMULATE_PREPARES=>false]);
        $pdo->exec("SET time_zone = '-03:00'");
        return $pdo;
    }
}
