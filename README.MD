# Spring Microservices Music Platform

Учебное веб-приложение потокового воспроизведения музыки на Java, Spring Boot и PostgreSQL.

## Состав проекта

- `api-gateway` — единая точка входа, веб-интерфейс и маршрутизация запросов.
- `user-service` — пользователи и авторизация.
- `catalog-service` — исполнители, альбомы и треки.
- `playlist-service` — плейлисты.
- `streaming-service` — история прослушивания и лайки.
- `config-server` и `eureka-server` сохранены в проекте для исходной микросервисной структуры; в облачном профиле Render сервисы обращаются друг к другу по HTTPS URL, которые задаются через переменные окружения.
- `database` — SQL-скрипты инициализации PostgreSQL.

## Локальный запуск

Для локального запуска требуются Java 17 или новее и PostgreSQL. Создайте базы по инструкции `database/00_create_databases.sql`, затем выполните соответствующие скрипты `01_users.sql`–`04_streaming.sql` в базах согласно их назначению. Запустите `start-all.bat` в Windows.

Сайт: `http://localhost:8090`  
Swagger: `http://localhost:8090/swagger-ui.html`

## Развёртывание на Render

В проект добавлены пять Dockerfile в `deploy/` и Blueprint `render.yaml`. Он создаёт отдельные Web Services для Gateway и четырёх прикладных микросервисов, а также PostgreSQL. Вызовы между бесплатными сервисами идут по их HTTPS публичным URL: бесплатные Web Services Render не принимают входящий трафик через private network.

Подробная инструкция: [RENDER-DEPLOY.md](RENDER-DEPLOY.md). Перед запуском облачных сервисов необходимо один раз выполнить `database/render-init.sql` в базе Render; подробности — [database/RENDER-DB-SETUP.md](database/RENDER-DB-SETUP.md).
