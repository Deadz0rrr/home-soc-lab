# home-soc-lab

Учебный SOC-стенд на Wazuh и Docker Compose. Он показывает путь от строки в журнале OpenSSH или nginx до алерта в Wazuh Dashboard. В репозитории есть конфигурация контейнеров, два собственных правила обнаружения и результаты их проверки.

## Архитектура

```mermaid
flowchart LR
    A["OpenSSH и nginx"] --> B["Журналы SSH и HTTP"]
    B --> C["Wazuh Agent"]
    C --> D["Wazuh Manager: декодеры и правила"]
    D --> E["Wazuh Indexer"]
    E --> F["Wazuh Dashboard"]
```

- [`victims/`](victims/) содержит образ учебного Linux-хоста с OpenSSH, nginx и Wazuh Agent. Агент читает `/var/log/auth.log` и `/var/log/nginx/access.log`.
- [`attacker/`](attacker/) содержит образ отдельного контейнера, который использовался как источник тестового трафика.
- [`docker-compose.yml`](docker-compose.yml) подключает оба контейнера к сети `single-node_default`. По этой сети агент отправляет события менеджеру `wazuh.manager`.
- [`rules/local_rules.xml`](rules/local_rules.xml) содержит правила, которые менеджер применяет к журналам.

## Правила обнаружения

| ID | Уровень | Что выявляет | Сохранённая проверка |
| --- | --- | --- | --- |
| `100001` | 12 | Ответ HTTP 200 на запрос к `/.env`. Такое событие может указывать на доступ к файлу конфигурации. | [Logtest](docs/screenshots/s5-env-rule-logtest.png), [дашборд](docs/screenshots/s5-env-leak-dashboard.png) |
| `100002` | 12 | Успешный вход по SSH после неудачных попыток с того же IP в окне 300 секунд. | [Logtest](docs/screenshots/s6-login-after-bruteforce-logtest.png), [дашборд](docs/screenshots/s6-login-after-bruteforce-dashboard.png) |

Для HTTP-правила проверен контрольный запрос к `/` с кодом 200. Правило `100001` на него не сработало. SSH-правило связывает штатные события Wazuh `5760` (неудачная аутентификация) и `5715` (успешная аутентификация) по IP источника.

Подробные результаты, контрольный HTTP-запрос и скриншоты описаны в [разборе проверок](docs/detection-checks.md).

## Запуск стенда

Понадобятся Docker, Docker Compose и запущенный [Wazuh single-node](https://github.com/wazuh/wazuh-docker/tree/v4.14.10/single-node) версии 4.14.10. Перед запуском учебных контейнеров проверьте, что менеджер Wazuh работает и доступна сеть `single-node_default`.

В каталоге `wazuh-docker/single-node` скопируйте правила в отдельный файл менеджера. Замените `/path/to/home-soc-lab` на путь к клону. Если правила `100001` и `100002` уже заведены вручную, оставьте по одной копии каждого ID.

```bash
docker compose cp /path/to/home-soc-lab/rules/local_rules.xml wazuh.manager:/var/ossec/etc/rules/home-soc-lab.xml
docker compose restart wazuh.manager
```

В каталоге `home-soc-lab` соберите и запустите учебные контейнеры.

```bash
docker compose up -d --build
docker compose ps
```

На хосте учебные SSH и HTTP доступны через `127.0.0.1:2222` и `127.0.0.1:8080`. У учебной учётной записи намеренно слабый пароль. Стенд рассчитан на изолированное окружение.

## Как проверить детекции

1. В каталоге Wazuh single-node откройте Logtest командой `docker compose exec -it wazuh.manager /var/ossec/bin/wazuh-logtest`.
2. Вставьте тестовую строку access log с запросом `/.env` и статусом 200. В выводе Phase 3 ожидается правило `100001`. Повторите проверку с путём `/` и тем же статусом как контроль.
3. Для SSH в одной сессии Logtest подайте сначала строки неудачной аутентификации, затем строку успешного входа с того же IP. На последней строке ожидается правило `100002`. В дашборде результаты учебного прогона можно найти по `rule.id:100001` и `rule.id:100002`.

## Сравнение с log-hunter

Wazuh Logtest 4.14.10 и [log-hunter](https://github.com/Deadz0rrr/log-hunter) получили одинаковые синтетические записи SSH. В каждом сценарии было три отказа и один успешный вход.

| Сценарий | Wazuh Logtest на успешном входе | log-hunter |
| --- | --- | --- |
| Вход с того же IP сразу после отказов | `100002`, уровень 12 | Одна находка `HIGH` |
| Вход с другого IP | Корреляция не сработала | 0 находок |
| Вход с того же IP после паузы 360 секунд | `5715`, уровень 3 | Одна находка `HIGH` |

В третьем сценарии Logtest получил успешный вход через 360 секунд после подачи отказов. К этому моменту окно правила `100002` (300 секунд) истекло. Детектор успешного входа в log-hunter считает отказы по IP до следующего успешного входа с этого IP без ограничения по времени.
