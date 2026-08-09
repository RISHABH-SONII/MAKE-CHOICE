<?php
/**
 * Example — copy to config/email.php (loads from common/config/brand_smtp.php).
 */
require_once '/var/www/common/lib/php/brand_smtp_config.php';

return brand_smtp_load('makechoice.org');
