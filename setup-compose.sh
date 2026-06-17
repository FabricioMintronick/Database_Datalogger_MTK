#!/bin/bash



# Funcion para validar que una variable no esta vacia ni llena de espacios

validate_input() {

  local value="$1"

  local name="$2"

  if [[ -z "${value// /}" ]]; then

    echo "Error: La variable $name no puede estar vacía o contener solo espacios."

    exit 1

  fi

}



echo "Generando configuración de MongoDB..."



# Solicitar valores

read -p "Nombre de la base de datos (MONGO_INITDB_DATABASE): " MONGO_INITDB_DATABASE

read -p "Usuario root (MONGO_INITDB_ROOT_USERNAME): " MONGO_INITDB_ROOT_USERNAME

read -s -p "Contraseña root (MONGO_INITDB_ROOT_PASSWORD): " MONGO_INITDB_ROOT_PASSWORD

echo

read -p "Usuario de la base de datos (MONGO_INITDB_USER): " MONGO_INITDB_USER

read -s -p "Contraseña del usuario (MONGO_INITDB_PWD): " MONGO_INITDB_PWD

echo

read -p "Puerto de MongoDB (MONGO_PORT): " MONGO_PORT



# Validar entradas

validate_input "$MONGO_INITDB_DATABASE" "MONGO_INITDB_DATABASE"

validate_input "$MONGO_INITDB_ROOT_USERNAME" "MONGO_INITDB_ROOT_USERNAME"

validate_input "$MONGO_INITDB_ROOT_PASSWORD" "MONGO_INITDB_ROOT_PASSWORD"

validate_input "$MONGO_INITDB_USER" "MONGO_INITDB_USER"

validate_input "$MONGO_INITDB_PWD" "MONGO_INITDB_PWD"

validate_input "$MONGO_PORT" "MONGO_PORT"



# Crear archivo mongodb.env

cat > mongodb.env <<EOF

MONGO_INITDB_DATABASE=$MONGO_INITDB_DATABASE

MONGO_INITDB_ROOT_USERNAME=$MONGO_INITDB_ROOT_USERNAME

MONGO_INITDB_ROOT_PASSWORD=$MONGO_INITDB_ROOT_PASSWORD

MONGO_INITDB_USER=$MONGO_INITDB_USER

MONGO_INITDB_PWD=$MONGO_INITDB_PWD

MONGO_PORT=$MONGO_PORT

EOF



echo "Archivo mongodb.env generado con éxito."



# Crear archivo docker-compose.yml

cat > docker-compose.yml <<EOF

services:

  redis:

    image: redis:8.0.2

    container_name: "redis"

    command: redis-server /usr/local/etc/redis/redis.conf

    ports:

      - "127.0.0.1:6379:6379"

    volumes:

      - ./redis-data:/data

      - ./redis.conf:/usr/local/etc/redis/redis.conf

  database:

    image: mongo:4.4.6

    container_name: "mongodb"

    env_file: "./mongodb.env"

    volumes:

      - ./init-mongo.sh:/docker-entrypoint-initdb.d/init-mongo.sh:ro

      - ./mongo-volume:/data/db

    ports:

      - "$MONGO_PORT:27017"

EOF



echo "Archivo docker-compose.yml generado con éxito."
