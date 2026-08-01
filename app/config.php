<?php
/**
 * Runtime config.
 * On EC2, user-data writes /var/www/config.local.php from Secrets Manager.
 */
declare(strict_types=1);

$db_host = '';
$db_port = 3306;
$db_name = 'appdb';
$db_user = '';
$db_pass = '';

$local = '/var/www/config.local.php';
if (is_readable($local)) {
    /** @var array{host?:string,port?:int,name?:string,user?:string,pass?:string} $cfg */
    $cfg = require $local;
    $db_host = $cfg['host'] ?? $db_host;
    $db_port = (int) ($cfg['port'] ?? $db_port);
    $db_name = $cfg['name'] ?? $db_name;
    $db_user = $cfg['user'] ?? $db_user;
    $db_pass = $cfg['pass'] ?? $db_pass;
}

define('DB_HOST', $db_host);
define('DB_PORT', $db_port);
define('DB_NAME', $db_name);
define('DB_USER', $db_user);
define('DB_PASS', $db_pass);
