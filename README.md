# FinWise

MVP сервиса умного распределения личного бюджета и Telegram Mini App (Акселератор РТУ МИРЭА).

## Ссылки (GitHub Pages)
- **Веб-версия:** https://cherry-spt.github.io/finwise/
- **Telegram Mini App:** https://cherry-spt.github.io/finwise/miniapp/

## Структура
- `index.html` — веб-приложение (RU/EN, темы `02`/`01`/`03`, 6 критериев рациональности, 60-круговая диаграмма)
- `miniapp/index.html` — адаптивное Telegram Mini App в том же дизайне и логике
- `bot/` — Telegram ИИ-бот (`aiogram 3` + `gemini-3.5-flash-lite`, локальный retriever базы знаний)
- `db/` — PostgreSQL DDL (`schema.sql`) и демо-данные (`seed.sql`)
- `docs/` — архитектура и REST API контракты
- `render.yaml` — бесплатный деплой бота на Render (webhook)

## Безопасность
Файл `bot/.env` с ключами в репозиторий не добавляется (см. `.gitignore` и `bot/.env.example`).
