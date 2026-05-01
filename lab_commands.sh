#!/bin/bash
# Lab 5 - Contenedores y Oracle NoSQL

# === REDES ===
docker network create --subnet=192.168.0.0/24 onsnet
docker network create wp-net

# === EJERCICIO 2: Alpine con curl ===
docker run -it --name alpine-lab alpine /bin/sh
# (dentro del contenedor): apk add curl

# === EJERCICIO 2: Nginx con volumen ===
mkdir -p datos-nginx
echo '<h1>Hola Ingenieria!</h1>' > datos-nginx/index.html

docker run -d --name nginx-vol -p 8081:80 \
  -v ./datos-nginx:/usr/share/nginx/html:ro nginx

# === EJERCICIO 4: WordPress + MariaDB ===
docker run -d --name mariadb-wp --network wp-net \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=wordpress \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=wppass \
  -v mariadb-datos:/var/lib/mysql \
  mariadb:10.11

docker run -d --name wordpress-app --network wp-net \
  -e WORDPRESS_DB_HOST=mariadb-wp \
  -e WORDPRESS_DB_NAME=wordpress \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=wppass \
  -v wp-contenido:/var/www/html \
  -p 8083:80 \
  wordpress:latest

# === ORACLE NOSQL ===
docker pull ghcr.io/oracle/nosql:latest-ce

docker run -d --name oracle-nosql --network onsnet \
  -p 5000:5000 -p 5999:5999 -p 8985:8080 \
  ghcr.io/oracle/nosql:latest-ce

# Verificar cluster
docker exec oracle-nosql bash -c \
  "java -jar /app/kv-25.3.21/lib/kvstore.jar ping -host \$(hostname) -port 5000"

# SQL: crear tabla, insertar y consultar
# (Se ejecuta via API Java del kvclient o admin console)
# CREATE TABLE sequence (seqId INTEGER GENERATED ALWAYS AS IDENTITY
#   (START WITH 1 INCREMENT BY 1), host STRING, numTest INTEGER, PRIMARY KEY (seqId));
# INSERT INTO sequence (host, numTest) values('localhost', 0);
# SELECT * FROM sequence;
