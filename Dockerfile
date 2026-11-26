
FROM php:8.2-apache

# Install required PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libonig-dev \
    libcurl4-openssl-dev \
    && docker-php-ext-install \
       pdo_mysql \
       mbstring \
       curl \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod rewrite headers

# Enable .htaccess support
RUN sed -ri \
    's/AllowOverride None/AllowOverride All/g' \
    /etc/apache2/apache2.conf

# Configure Apache for Render port 10000
RUN sed -i 's/^Listen 80$/Listen 10000/' \
    /etc/apache2/ports.conf \
    && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:10000>/' \
    /etc/apache2/sites-available/000-default.conf

# Set application directory
WORKDIR /var/www/html

# Copy the complete EPAP application
COPY . .

# Create required storage directories
RUN mkdir -p \
    storage/uploads \
    storage/logs \
    storage/mail \
    storage/backups

# Set storage permissions
RUN chown -R www-data:www-data /var/www/html/storage \
    && chmod -R 775 /var/www/html/storage

# Configure PHP upload limits
RUN echo "upload_max_filesize=10M" \
    > /usr/local/etc/php/conf.d/epap.ini \
    && echo "post_max_size=12M" \
    >> /usr/local/etc/php/conf.d/epap.ini

# Render web service port
EXPOSE 10000

# Start Apache
CMD ["apache2-foreground"]
RUN printf '<Directory /var/www/html>\n\
    AllowOverride All\n\
    Require all granted\n\
</Directory>\n' \
    > /etc/apache2/conf-available/epap.conf \
    && a2enconf epap
