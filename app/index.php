<?php
/**
 * Demo PHP app for the HA 3-tier platform.
 * Replace this with your real app later — the infrastructure stays the same.
 */
declare(strict_types=1);

require __DIR__ . '/config.php';

$instanceId = 'unknown';
$az = 'unknown';
$token = @file_get_contents(
    'http://169.254.169.254/latest/api/token',
    false,
    stream_context_create([
        'http' => [
            'method' => 'PUT',
            'header' => "X-aws-ec2-metadata-token-ttl-seconds: 60\r\n",
            'timeout' => 1,
        ],
    ])
);
if ($token !== false) {
    $ctx = stream_context_create([
        'http' => [
            'header' => "X-aws-ec2-metadata-token: {$token}\r\n",
            'timeout' => 1,
        ],
    ]);
    $instanceId = trim((string) @file_get_contents('http://169.254.169.254/latest/meta-data/instance-id', false, $ctx)) ?: 'unknown';
    $az = trim((string) @file_get_contents('http://169.254.169.254/latest/meta-data/placement/availability-zone', false, $ctx)) ?: 'unknown';
}

$dbStatus = 'not configured';
$dbError = null;
if (DB_HOST !== '') {
    try {
        $pdo = new PDO(
            sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME),
            DB_USER,
            DB_PASS,
            [PDO::ATTR_TIMEOUT => 3, PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
        );
        $dbStatus = (string) $pdo->query('SELECT VERSION()')->fetchColumn();
    } catch (Throwable $e) {
        $dbStatus = 'error';
        $dbError = $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>HA 3-Tier Platform</title>
  <link rel="stylesheet" href="/static/style.css">
</head>
<body>
  <main>
    <p class="eyebrow">Project 2 · AWS HA 3-Tier</p>
    <h1>PHP app behind ALB + Auto Scaling + RDS</h1>
    <p class="lede">
      This page is served from a private-subnet EC2 instance. You reached it through
      the load balancer (and optionally CloudFront). There is no SSH and no public IP on the app tier.
    </p>
    <dl>
      <dt>Instance</dt><dd><?= htmlspecialchars($instanceId, ENT_QUOTES) ?></dd>
      <dt>Availability Zone</dt><dd><?= htmlspecialchars($az, ENT_QUOTES) ?></dd>
      <dt>Database</dt>
      <dd>
        <?= htmlspecialchars($dbStatus, ENT_QUOTES) ?>
        <?php if ($dbError): ?>
          <br><small><?= htmlspecialchars($dbError, ENT_QUOTES) ?></small>
        <?php endif; ?>
      </dd>
    </dl>
    <p class="hint">Terminate this instance in the console — the ASG should replace it and the ALB should keep serving.</p>
  </main>
</body>
</html>
