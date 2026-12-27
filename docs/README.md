# FinWise — Документация проекта

Цифровой финансовый инструмент для предварительного планирования личного бюджета с гибкими правилами и прозрачной оценкой **`Рационально / На грани / Нерационально`**.  
Текущая цель: **Акселератор РТУ МИРЭА** и грант **300 000 ₽** (спринт до конца января 2027).

## Структура репозитория

```text
vibee/
├── index.html          # Готовый веб-MVP (RU/EN, тема 02 + 01/03, 7 вкладок, 60 кругов, CSV/JSON)
├── miniapp/
│   └── index.html      # Стартовый Telegram Mini App (mobile-first, 02 Black/Green/Pink, Telegram SDK)
├── bot/
│   ├── bot.py          # Автономный Telegram-бот (aiogram 3 + rate limit + SQLite логи + inline-кнопки)
│   ├── llm.py          # Адаптер LLMProvider (Gemini 2.5 Flash + резервный FaqOnlyProvider)
│   ├── retriever.py    # Локальный поиск по knowledge_base.md без векторной БД
│   ├── system_prompt.md# Защищённый системный промпт (anti-hallucination + prompt-injection defense)
│   ├── knowledge_base.md# База знаний (FAQ)
│   ├── Dockerfile      # Образ для деплоя бота
│   ├── requirements.txt
│   ├── .env.example
│   └── README.md
├── db/
│   ├── schema.sql      # Нормализованная PostgreSQL-схема (копейки BIGINT, Views, индексы)
│   └── seed.sql        # Демо-данные для студента/специалиста (55 000 ₽/мес)
└── docs/
    ├── README.md       # Этот файл + чек-лист, что требуется от команды
    ├── ARCHITECTURE.md # Архитектура, математика, безопасность (152-ФЗ)
    └── API_CONTRACTS.md# Контракты REST API для связки Backend (Лиза) ↔ SQL/MiniApp (Вы)
```

---

## Что требуется ОТ ТЕБЯ и ЛИЗЫ для живого запуска

Ниже точный список аккаунтов, ключей и действий, которые нельзя сгенерировать локально:

### 1. Для запуска Telegram-бота (`bot/`)
- [ ] **Токен бота** от `@BotFather` (`/newbot` → скопировать `TELEGRAM_BOT_TOKEN`).
- [ ] **Имя и юзернейм бота** (например, `@finwise_ai_bot`), плюс аватар в стиле `02 · Black / Green / Pink` и краткое описание `/setdescription`.
- [ ] **API-ключ Gemini 2.5 Flash** (`GEMINI_API_KEY`) из [Google AI Studio](https://aistudio.google.com/).
- [ ] **Сервер (VPS) для 24/7 работы бота**:
  - Для прямых запросов к Gemini API нужен IP **за пределами РФ** (1 vCPU / 512–1024 MB RAM достаточно, Docker-образ уже готов в `bot/Dockerfile`).
  - *Запасной вариант на время защиты без VPS за рубежом:* выставить `LLM_PROVIDER=faq_only` в `.env`, и бот продолжит отвечать из `knowledge_base.md` без сбоев.
- [ ] **Ссылка на Telegram-канал** (`TG_CHANNEL_URL`) с закреплённым постом-гайдом.

### 2. Для публикации Web-MVP и Telegram Mini App (`index.html` + `miniapp/index.html`)
- [ ] **HTTPS-хостинг (бесплатно, 5 минут):** GitHub Pages, Cloudflare Pages, Netlify или Vercel — Telegram требует строго `https://` для Mini App.
  - Основной сайт: `https://<ваш-домен>/` (`index.html`).
  - Mini App: `https://<ваш-домен>/miniapp/` (`miniapp/index.html`).
- [ ] **Привязка Mini App в `@BotFather`:** `/mybots` → выбрать бота → `Bot Settings` → `Menu Button` / `Configure Mini App` → вставить `https://<ваш-домен>/miniapp/`.
- [ ] Заполнить `WEB_DEMO_URL` и `MINIAPP_URL` в `bot/.env` и перезапустить бот.

### 3. Для базы данных и бэкенда (этап после защиты или параллельно)
- [ ] **PostgreSQL 15+** (локально в Docker или управляемый кластер в РФ для соблюдения 152-ФЗ).
- [ ] Применить миграции:
  ```bash
  psql "$DATABASE_URL" -f db/schema.sql
  psql "$DATABASE_URL" -f db/seed.sql
  ```
- [ ] **Валидация Telegram `initData`** на стороне бэкенда Лизы (HMAC-SHA256 с `BOT_TOKEN`), чтобы нельзя было подделать `telegram_id`.

### 4. Для защиты в Акселераторе РТУ МИРЭА
- [ ] Перенести экранные макеты из [index.html](file:///c:/Users/PC/OneDrive/Рабочий%20стол/vibee/index.html) в Figma через плагин `html.to.design` (тема `02 · Black / Green / Pink` как основная).
- [ ] Провести **15–20 CustDev-интервью** и запустить **1–2 опроса в TG-канале**, чтобы заменить гипотезы на слайде трекшена реальными цифрами.
- [ ] Проверить актуальные макроцифры (численность студентов и 18–29 лет) по Росстату / Банку России перед финальным экспортом презентации.

---

## Быстрый старт (проверка локально за 1 минуту)
- **Веб-MVP:** открыть `index.html` в любом браузере (все данные сохраняются в `localStorage`).
- **Mini App (превью):** открыть `miniapp/index.html` (или через DevTools в режиме iPhone `390×844`).
- **Бот:** см. [bot/README.md](../bot/README.md).
