<?php
/**
 * ALB / ASG health check target.
 * Keep this cheap — no DB call — so a DB blip does not mark every instance unhealthy.
 */
header('Content-Type: text/plain; charset=utf-8');
http_response_code(200);
echo "ok\n";
