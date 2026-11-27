FROM php:8.3-apache AS composer

RUN curl -s https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

WORKDIR /var/www/html

COPY ./ /var/www/html

# zip is only needed here, for composer to unpack packages
RUN apt-get update && apt-get install -y \
    libzip-dev

RUN docker-php-ext-install zip

RUN composer install --no-interaction --no-dev --optimize-autoloader

FROM php:8.3-apache

# install dependencies
WORKDIR /var/www/html

RUN a2enmod rewrite actions

# configure PHP
#COPY php.ini /usr/local/etc/php/php.ini
# The app only needs the MySQL drivers at runtime (no system packages needed).
RUN docker-php-ext-install pdo_mysql mysqli

COPY --from=composer /var/www/html /var/www/html

# RUN chown -R www-data:www-data /var/www/html

# set open ports
#EXPOSE 9000

# set environment variables
#ENV COMPOSER_HOME=/app/vendor/composer
#ENV COMPOSER_CACHE_DIR=/app/vendor/composer/cache

# prod
CMD ["bash", "-c", "apache2-foreground" ]

# dev
#CMD ["bash", "-c", "composer install && apache2-foreground" ]
