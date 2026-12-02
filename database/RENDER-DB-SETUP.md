# Подготовка PostgreSQL на Render

Render Blueprint создаёт одну базу `music_platform`. В исходном локальном варианте проекта используются четыре базы, но их таблицы имеют разные имена, поэтому для облачного варианта они размещаются в одной базе без изменения структуры таблиц.

1. Откройте Render Dashboard и выберите базу `music-platform-db`.
2. Откройте раздел Connect и скопируйте **External Database URL**.
3. Подключитесь к базе через pgAdmin или `psql` (для внешнего подключения Render требует TLS; используйте URL с `sslmode=require`).
4. Выберите базу `music_platform` и выполните содержимое файла `database/render-init.sql` один раз.
5. Убедитесь, что созданы таблицы `users`, `artists`, `albums`, `tracks`, `playlists`, `playlist_tracks`, `listening_history`, `likes`.
6. После инициализации базы запустите/перезапустите веб-сервис `music-platform`.

Не выполняйте `database/00_create_databases.sql` на Render: он удаляет и создаёт базы данных, а облачному варианту нужна уже созданная Render база.

Тестовые учётные записи из исходного SQL: `user / user`, `artist / artist`, `admin / admin`. Смените их пароли после проверки; это демонстрационные учётные данные.
