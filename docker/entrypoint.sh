#!/bin/sh
set -e

echo "==> [Invenio] Starting entrypoint..."

# Bersihkan cache bootstrap lama jika ada
rm -f /var/www/html/bootstrap/cache/*.php

# Pastikan file .env minimal ada agar artisan tidak komplain
if [ ! -f /var/www/html/.env ]; then
    touch /var/www/html/.env
fi

# Tunggu database PostgreSQL siap
echo "==> [Invenio] Waiting for database..."
MAX_TRIES=30
COUNT=0
until php -r "
try {
    \$host = getenv('DB_HOST') ?: 'db';
    \$port = getenv('DB_PORT') ?: 5432;
    \$db   = getenv('DB_DATABASE') ?: 'invenio_db';
    \$user = getenv('DB_USERNAME') ?: 'invenio';
    \$pass = getenv('DB_PASSWORD') ?: 'invenio_pass';
    \$pdo  = new PDO(\"pgsql:host=\$host;port=\$port;dbname=\$db\", \$user, \$pass);
    echo 'ok';
} catch (Exception \$e) {
    exit(1);
}
" 2>/dev/null | grep -q ok; do
    COUNT=$((COUNT + 1))
    if [ $COUNT -ge $MAX_TRIES ]; then
        echo "❌ [Invenio] Database connection timed out after 60s!"
        exit 1
    fi
    echo "   ...waiting for postgres at db:5432 ($COUNT/$MAX_TRIES)"
    sleep 2
done
echo "==> [Invenio] Database ready!"

# Jalankan migrasi database
echo "==> [Invenio] Running migrations..."
php artisan migrate --force

# Seed database jika tabel users masih kosong
USER_COUNT=$(php -r "
require_once '/var/www/html/vendor/autoload.php';
\$app = require_once '/var/www/html/bootstrap/app.php';
\$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();
echo \App\Models\User::count();
" 2>/dev/null || echo "0")

if [ "$USER_COUNT" = "0" ] || [ -z "$USER_COUNT" ]; then
    echo "==> [Invenio] Seeding database with initial data..."
    php artisan db:seed --force
else
    echo "==> [Invenio] Database already seeded ($USER_COUNT users found), skipping seed."
fi

# Optimasi cache untuk performa tinggi
echo "==> [Invenio] Caching config, routes, views..."
php artisan optimize:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache

echo ""
echo "=========================================================="
echo "  🚀 INVENIO BERHASIL BERJALAN DI DOCKER!"
echo "  🌐 URL: http://localhost:8080"
echo "=========================================================="
echo ""

exec php-fpm
