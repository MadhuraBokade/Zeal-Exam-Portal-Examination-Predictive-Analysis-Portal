
FROM php:8.2-apache

# Install required system libraries
RUN apt-get update && apt-get install -y \
    libonig-dev \
    libcurl4-openssl-dev \
    && docker-php-ext-install \
    pdo_mysql \
    mbstring \
    curl \
    && a2enmod rewrite headers \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Set application directory
WORKDIR /var/www/html

# Install PHP dependencies
COPY composer.json ./
RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader

# Copy EPAP application files
COPY . .

# Enable Apache .htaccess configuration
RUN sed -ri \
    's/AllowOverride None/AllowOverride All/g' \
    /etc/apache2/apache2.conf

# Create required storage directories
RUN mkdir -p \
    storage/uploads \
    storage/logs \
    storage/mail \
    storage/backups \
    && chown -R www-data:www-data storage \
    && chmod -R 775 storage

# Configure PHP
RUN echo "upload_max_filesize=10M" \
    > /usr/local/etc/php/conf.d/epap.ini \
    && echo "post_max_size=12M" \
    >> /usr/local/etc/php/conf.d/epap.ini

EXPOSE 80

CMD ["apache2-foreground"]
