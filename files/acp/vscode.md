# VS Code + Cursor Agent

В VS Code пока нет встроенного ACP-клиента для внешних агентов. В репозитории VS Code уже открыт [PR с экспериментальной реализацией](https://github.com/microsoft/vscode/pull/340863), но срок выпуска не объявлен.

## Подключение

Пример для macOS и Linux: нужен Cursor CLI с командой `cursor-agent` в `PATH`. Шаги для стороннего ACP Client сверены с документацией, но не проверены запуском.

1. Установи [ACP Client](https://marketplace.visualstudio.com/items?itemName=formulahendry.acp-client).
2. В настройках пользователя отключи журнал ACP (`acp.logTraffic`: `false`) и оставь подтверждение действий (`acp.autoApprovePermissions`: `ask`).
3. Запусти `ACP: Add Agent Configuration` из палитры команд. Задай имя `Cursor`, команду `cursor-agent` и аргумент `acp`.
4. Запусти `ACP: Connect to Agent` и выбери **Cursor**. Если агент запросит вход в аккаунт, следуй его инструкциям.
5. Открой чат командой `ACP: Open Chat Panel`.

## Проверка

Убедись, что в чате подключён Cursor. Отправь запрос «Ответь одним словом: готов. Файлы не открывай и не изменяй» и дождись ответа.

## Дополнительно: VS Code + Codex

Для этой связки ACP-клиент не нужен.

1. Установи [официальное расширение Codex от OpenAI](https://marketplace.visualstudio.com/items?itemName=openai.chatgpt).
2. Открой панель **Codex** на боковой панели или запусти `Codex: Open Codex Sidebar` из палитры команд.
3. Войди в аккаунт OpenAI по инструкции в панели Codex.

## Документация

- [Настройки и команды ACP Client](https://github.com/formulahendry/vscode-acp#extension-settings)
- [Команда запуска Cursor в реестре ACP](https://github.com/agentclientprotocol/registry/blob/main/cursor/agent.json)
- [Официальное расширение Codex](https://developers.openai.com/codex/ide)
