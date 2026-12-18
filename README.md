# job4j_tracker
Консольное приложение (Package tracker).\
Работает как с памятью, так и с базой данных PostgreSQL через **Hibernate**.\
Есть покрытие тестами с применением JUnit, Liquibase.

Программа может:
1. Добавлять заявку в базу данных.
2. Заменять заявку на новую заявку по ID.
3. Удалять заявку по ID.
4. Отображать список всех заявок.
5. Производить поиск по имени заявки.
______________
Кроме проекта Tracker в репозитории расположены решения заданий курса job4j по коллекциям, лямбда и другим разделам Java Core.

[![Build Status](https://app.travis-ci.com/EliseevSergey/job4j_tracker.svg?branch=master)](https://app.travis-ci.com/EliseevSergey/job4j_tracker)

[![codecov](https://codecov.io/gh/EliseevSergey/job4j_tracker/branch/master/graph/badge.svg?token=97W5WF0CUR)](https://codecov.io/gh/EliseevSergey/job4j_tracker)

## Стек технологий

* **Java 17**
* **Maven**
* **Hibernate 5.6.11.Final**
* **PostgreSQL 42.5.4**
* **Liquibase 4.15.0**
* **JUnit 4/5**, **Mockito**, **AssertJ**
* **Checkstyle**
* **Docker**, **Docker Compose** (запуск)

## Запуск проекта через Docker Compose

Проект собирается по схеме **multi-stage build**: на первом этапе Maven собирает fat-jar, на втором этапе jar запускается на лёгком образе с JRE. Миграции Liquibase выполняются отдельным сервисом перед запуском приложения.

### Требования

Для запуска необходимы:
* **Docker**
* **Docker Compose**
* **Git**

### Шаги для запуска

1. Склонируйте репозиторий:

```bash
git clone git@github.com:EliseevSergey/job4j_tracker.git
cd job4j_tracker
```

2. Соберите образ приложения:

```bash
docker-compose build
```

3. Запустите базу данных, миграции и приложение. Для консольного приложения удобно сначала поднять `db` и `liquibase` в фоне, а затем запустить приложение в интерактивном режиме:

```bash
docker-compose up -d db liquibase
docker-compose run --rm job4j_tracker
```

Подождите, пока PostgreSQL инициализируется и Liquibase применит миграции. Проверить статус контейнеров можно командой:

```bash
docker-compose ps
```

4. После запуска откроется консольное меню приложения:

```text
Menu.
0. === Create item ===
1. === Edit item ====
2. === Delete item ====
3. === Show all items by names ===
4. === Find Item by id ===
5. === Find Items name ===
6. === Create many items ===
7. === Delete all items=== 
8. === Exit ===

Enter select:
```

5. Для остановки и удаления контейнеров выполните:

```bash
docker-compose down
```

Данные базы данных сохраняются в директории `./db_data` на диске и не удаляются при остановке контейнеров.

### Как работает

* Сервис `db` (PostgreSQL 16) хранит данные в томе `./db_data`.
* Сервис `liquibase` использует образ `maven:3.8.5-openjdk-17`, монтирует исходники проекта и выполняет `mvn liquibase:update -Pdocker`. Переменные окружения `JDBC_URL`, `JDBC_USERNAME`, `JDBC_PASSWORD` передаются в контейнер и используются Maven-профилем `docker`.
* Сервис `job4j_tracker` собирается по **multi-stage** `Dockerfile`:
    * этап 1 (`maven:3.8.5-openjdk-17`) — `mvn clean package`, на выходе `target/tracker.jar`;
    * этап 2 (`eclipse-temurin:17-jre`) — копируется только `tracker.jar`, запуск через `java -jar app.jar`.
* Работа с базой данных осуществляется через **Hibernate** (`SessionFactory`). Конфигурация загружается из `hibernate.cfg.xml` (или `hibernate.cfg.test.xml` для тестов на H2).
* Класс `HbmTracker` при инициализации читает переменные окружения `JDBC_URL`, `JDBC_USERNAME`, `JDBC_PASSWORD` и применяет их через `StandardServiceRegistryBuilder.applySetting(...)`, что позволяет подключаться к базе `db:5432` внутри Docker-сети.
* Миграции Liquibase применяются сервисом `liquibase` до старта приложения (за счёт `depends_on`).