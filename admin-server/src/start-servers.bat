@echo off
cd /d C:\Users\Administrator\tourist-admin\admin-server\src
start "UserAPI" node app-user.js
start "AdminAPI" node app.js
exit
