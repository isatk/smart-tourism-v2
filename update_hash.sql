UPDATE ims_users SET hash = MD5(CONCAT(password, salt)) WHERE uid = 1;
