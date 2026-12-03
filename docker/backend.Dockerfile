# Image API Laravel.
# Dipakai docker-compose.dev.yml (pengembangan) dan docker-compose.prod.yml (server).
# vendor/ TIDAK disalin dari host (lihat backend.Dockerfile.dockerignore); dependensi
# dipasang dengan `composer install` saat build supaya image bisa dibuat dari git bersih
# (mis. di CI/CD). Paket dev ikut dipasang karena seeder demo memakai Faker.
FROM php:8.4-cli

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git unzip \
        libfreetype6-dev libjpeg62-turbo-dev libpng-dev libwebp-dev libzip-dev libicu-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" bcmath gd intl opcache pcntl pdo_mysql zip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# 5 lampiran x 5 MB per pengajuan surat.
RUN printf 'upload_max_filesize=10M\npost_max_size=30M\nmemory_limit=512M\n' > /usr/local/etc/php/conf.d/rukana.ini

WORKDIR /app
COPY . .
RUN mkdir -p storage/app/private storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && composer install --no-interaction --prefer-dist --optimize-autoloader --no-progress

COPY --from=docker backend-start.sh /usr/local/bin/rukana-api-start
RUN chmod +x /usr/local/bin/rukana-api-start

EXPOSE 8000
