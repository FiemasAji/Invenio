#!/bin/sh
set -e

echo "==> [Invenio] Starting entrypoint..."

# Generate APP_KEY jika kosong
if [ -z "$APP_KEY" ]; then
    echo "==> [Invenio] Generating APP_KEY..."
    php artisan key:generate --force
fi

# Tunggu database siap
echo "==> [Invenio] Waiting for database..."
until php artisan migrate:status > /dev/null 2>&1; do
    echo "   ...database not ready, retrying in 3s"
    sleep 3
done
echo "==> [Invenio] Database ready!"

# Jalankan migrasi
echo "==> [Invenio] Running migrations..."
php artisan migrate --force

# Seed jika tabel users kosong
USER_COUNT=$(php -r "
require_once '/var/www/html/vendor/autoload.php';
\$app = require_once '/var/www/html/bootstrap/app.php';
\$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();
echo \App\Models\User::count();
" 2>/dev/null || echo "0")

if [ "$USER_COUNT" = "0" ]; then
    echo "==> [Invenio] Seeding database..."
    php artisan db:seed --force
else
    echo "==> [Invenio] Database sudah terisi ($USER_COUNT users), skip seeding."
fi

# Cache untuk performa
echo "==> [Invenio] Caching config, routes, views..."
php artisan config:cache
php artisan route:cache
php artisan view:cache

echo ""
echo "======================================"
echo "  Invenio siap di http://localhost:8080"
echo "======================================"
exec php-fpm
