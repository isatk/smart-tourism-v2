<?php
$password = 'f3696aa51a757aa1de9241d9de3a135fa3833e0d';
$salt = 'ce688349';
echo "md5(password . salt) = " . md5($password . $salt) . "\n";
echo "Expected hash: 19c30aeaec33f735967c09da27d0b54e\n";
