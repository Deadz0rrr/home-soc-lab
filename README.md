# home-soc-lab

Учебный стенд мониторинга ИБ на Wazuh и Docker Compose. Агент Wazuh собирает журналы OpenSSH и nginx из учебного контейнера. Менеджер обрабатывает события по правилам из [rules/local_rules.xml](rules/local_rules.xml).

| Правило | Событие | Результат проверки |
| --- | --- | --- |
| 100001 | Веб-сервер вернул HTTP 200 на запрос к `/.env` | [Wazuh Logtest](docs/screenshots/s5-env-rule-logtest.png) |
| 100002 | Успешный вход по SSH после неудачных попыток с того же IP | [Wazuh Logtest](docs/screenshots/s6-login-after-bruteforce-logtest.png) и [дашборд](docs/screenshots/s6-login-after-bruteforce-dashboard.png) |

На скриншотах сохранены результаты учебных прогонов. Для проверки HTTP-правила также использован контрольный запрос к `/`.

## Требования

- Docker и Docker Compose.
- Запущенный Wazuh single-node 4.14.10 с менеджером `wazuh.manager` в сети `single-node_default`. Конфигурация менеджера и генерация его сертификатов описаны в [wazuh-docker](https://github.com/wazuh/wazuh-docker).

Подключите группы из `rules/local_rules.xml` к локальным правилам менеджера и перезапустите менеджер. Если в менеджере уже есть свои правила, добавьте группы к существующей конфигурации.

Из корня этого репозитория запустите `docker compose up -d --build`. Порты SSH и HTTP доступны только через loopback хоста. Учётная запись контейнера намеренно использует слабый учебный пароль. Запускайте стенд в изолированной учебной среде.

## Следующий этап

Сравнение детекций Wazuh и [log-hunter](https://github.com/Deadz0rrr/log-hunter) на одинаковых синтетических журналах.
