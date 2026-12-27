<p align="center">
  <img src="docs/finwise_logo_mark.svg" alt="FinWise Logo" width="96" height="96" />
</p>

<h1 align="center">FinWise</h1>

<p align="center">
  <strong>Умное распределение личного бюджета с честной оценкой нагрузки · Telegram Mini App · ИИ-бот</strong><br/>
  <em>MVP проекта для защиты в Акселераторе РТУ МИРЭА · Принцип Zero-Bank-Login</em>
</p>

<p align="center">
  <a href="https://cherry-spt.github.io/finwise/"><strong>🌐 Открыть веб-версию</strong></a>
  &nbsp;·&nbsp;
  <a href="https://cherry-spt.github.io/finwise/miniapp/"><strong>📱 Telegram Mini App</strong></a>
  &nbsp;·&nbsp;
  <a href="https://t.me/finwise_agent"><strong>🤖 Бот @finwise_agent</strong></a>
  &nbsp;·&nbsp;
  <a href="https://www.figma.com/make/gzpX52o9wpDpNsYgueRTYq"><strong>🎨 Figma Make</strong></a>
</p>

---

## О проекте

**FinWise** — инструмент личного финансового планирования, который **никогда не блокирует ввод пользователя**, а честно подсвечивает сильные и рискованные места плана прозрачными плашками **«Рационально» / «На грани» / «Нерационально»**.

- **Рынок и языки:** РФ по умолчанию, полная поддержка **RU / EN** и 5 валют (`RUB`, `USD`, `EUR`, `MXN`, `BRL`) с явным выбором пересчёта по ориентировочному курсу или смены символа.
- **Приватность (Zero-Bank-Login):** не требует логинов от банков и не запрашивает выписки. В текущем MVP все суммы хранятся локально в браузере / Telegram WebView (`localStorage`).
- **Точность расчётов:** все денежные величины хранятся в целых минимальных единицах (копейках), доли округляются **методом Гамильтона** (строго `100%` и `60` кругов диаграммы).

---

## Дизайн-гайд и айдентика

![FinWise — бренд-лист, логотип, палитра и чертёж](docs/finwise_logo_brand_sheet.png)

Векторные исходники:
- Логотип-знак (`03 · Balance Star`): [`docs/finwise_logo_mark.svg`](docs/finwise_logo_mark.svg)
- Полный бренд-лист: [`docs/finwise_logo_brand_sheet.svg`](docs/finwise_logo_brand_sheet.svg)

### Концепция знака (`03 · Balance Star`)
- **Центр — 4-конечная гиперболическая звезда вокруг `(0, 0)`:** грани построены по точному уравнению сопряжённых гипербол `(|x| + d)(|y| + d) = d(r + d)` (`r = 19.8`, `d = 4.9`), проходящему ровно через `(0, ±r)` и `(±r, 0)`.
- **3 дуги баланса:** округлые дуги радиуса `33.5` с равными зазорами **`28°`** — `144°` **Plan** (план / OK), `76°` **Debt** (обязательства / риск) и `56°` **Reserve** (резерв / цель).
- **Адаптация под темы:** знак автоматически перекрашивается под активную тему (`02`, `01`, `03`) через CSS-переменные (`--logo-bg`, `--logo-border`, `--logo-arc-1`, `--logo-arc-2`, `--logo-arc-3`, `--logo-star`).

### Цветовые темы (единый UI-кит для веба, Mini App и Figma)

| Тема | Фон / Карточка | Акцент 1 (OK / Primary) | Акцент 2 (Secondary / Alert) | Текст | Использование |
| --- | --- | --- | --- | --- | --- |
| **`02 · Black / Green / Pink`** *(основная)* | `#0A0B0A` / `#141715` | `#5CE085` (Mint Green) | `#FF6CA8` (Hot Pink) | `#F7F6F0` | Дефолтная тема MVP |
| **`01 · White / Green / Pink`** *(светлая)* | `#F7F6F0` / `#FFFFFF` | `#68C182` (Fresh Green) | `#F472A8` (Pink) | `#0E1310` | Быстрый переключатель светлой темы |
| **`03 · Orange / Black / White / Gray`** | `#F7F6F0` / `#FFFFFF` | `#F15A22` (Orange) | `#0A0A0A` (Ink Black) | `#0A0A0A` | Дополнительная тема в настройках |

### Типографика и приёмы
- **Шрифт:** `Inter` (`400 / 500 / 600 / 700 / 800`), везде включён `font-variant-numeric: tabular-nums` для ровных столбцов цифр.
- **Статусные плашки:**
  - `Рационально` — основной зелёный (`#5CE085` / `#68C182`)
  - `На грани` — тёплый жёлтый (`#F4D66D`)
  - `Нерационально` — розовый / оранжевый (`#FF6CA8` / `#F472A8` / `#F15A22`)
- **Атмосфера:** Bento-сетка со стеклянными карточками (`backdrop-filter: blur(14px)`), радиальные halftone-точки и плавающие градиентные орбы, которые плавно смещаются при переходе между шагами и вкладками (`prefers-reduced-motion` соблюдается).

---

## Возможности MVP

### 3 шага онбординга
1. **Ваши финансы:** частота дохода (`monthly`, `biweekly`, `semimonthly`, `weekly`, **`irregular`** с подсказкой указывать гарантированный минимум), **раздельный учёт жилья (`housing`) и кредитов (`debt`)** для честного ПДН, мгновенные плашки нагрузки.
2. **Ваша цель:** 4 типа целей (`Покупка`, `Резерв`, `Сократить траты`, `Сумма к сроку`), живой расчёт ежемесячного темпа и кнопка авто-подбора реалистичного срока (`safeMonths`).
3. **Ваш подход:** чувствительность правил (`Мягко` / `Баланс` / `Строго`), частота сводок (`Ежедневно` / `Еженедельно`), старт плана (`С подсказкой` / `Свободно вручную`).

### 7 разделов рабочего пространства
- **Обзор:** итоговый вердикт, 4 KPI, **6 критериев рациональности** (`Баланс плана`, `ПДН`, `Жильё и ЖКХ`, `Накопления`, `Обязательный блок`, `Темп цели`), кнопка **«Исправить в 1 клик»** и аналитика **«План vs факт»**.
- **Бюджет:** интерактивная **круговая диаграмма из 60 кругов** (метод Гамильтона — строго `100%`, видна каждая ненулевая категория, дефицит отмечен пунктиром), переключаемый режим ручной правки (**«Править вручную»** → **«✓ Готово» / «Отмена»**, выход также по `Enter` / `Esc`), чистые числовые поля без ведущего нуля (`06400` → `6400`), прогресс-бары с плашкой `Перерасход`.
- **Траты:** журнал операций, фильтр по категориям, удаление с кнопкой **«Отменить» (Undo)**, экспорт в **CSV (UTF-8 BOM)** для корректного открытия в Excel.
- **Счета:** календарь регулярных списаний, бейджи общей суммы и остатка к оплате, отметка оплаты, удаление с Undo.
- **Цели:** прогресс-бар, пополнение копилки, пересчёт срока (`safeMonths`).
- **Ассистент:** детерминированный разбор текущего бюджета (считает код — **0 галлюцинаций в суммах**) и интерактивный FAQ.
- **Настройки:** 3 темы (`02 / 01 / 03`), строгость, частота сводок, **экспорт/импорт JSON-бэкапа**, загрузка демо-данных и сброс в `0`.

### Telegram Mini App (`miniapp/index.html`)
Повторяет дизайн и логику финального сайта в мобильной обёртке для Telegram WebView:
- адаптация высоты и вырезов (`--tg-viewport-stable-height`, `env(safe-area-inset-top/bottom)`);
- защита от случайного сворачивания (`disableVerticalSwipes()`), тактильная отдача (`HapticFeedback`), синхронизация цветов шапки Telegram;
- плавающая нижняя панель (`Обзор`, `Бюджет`, `Траты`, `Ещё` → `Цели | Счета | Советы | Опции`).

---

## Архитектура и стек

| Слой | Технологии | Где лежит |
| --- | --- | --- |
| **Веб-приложение (MVP)** | Single-file HTML + Tailwind CDN + Vanilla JS (`localStorage`, целые копейки) | [`index.html`](index.html) |
| **Telegram Mini App** | Mobile-first HTML/CSS/JS + Telegram WebApp SDK (`localStorage`) | [`miniapp/index.html`](miniapp/index.html) |
| **ИИ-бот (`@finwise_agent`)** | Python 3.14 + `aiogram 3` + `google-genai` (`gemini-3.5-flash-lite`) + `aiosqlite` + `aiohttp` webhook | [`bot/`](bot/) |
| **База данных (для v2)** | PostgreSQL DDL (`BIGINT` копейки, раздельные `housing`/`debt`, view-аналитика) | [`db/schema.sql`](db/schema.sql), [`db/seed.sql`](db/seed.sql) |
| **Документация** | Архитектура, формулы, REST API контракты для бэкенда | [`docs/`](docs/) |
| **Хостинг** | GitHub Pages (статика) + Render Free (webhook через `render.yaml`) | [`render.yaml`](render.yaml) |

*(В текущем MVP Telegram-бот работает **автономно** от веб-приложения — отвечает по базе знаний `bot/knowledge_base.md` и делает быстрые прикидки бюджета в чате; синхронизация запланирована на следующий этап.)*

---

## Структура репозитория

```text
finwise/
├── index.html                        # Веб-приложение FinWise (GitHub Pages root)
├── miniapp/
│   └── index.html                    # Telegram Mini App
├── bot/
│   ├── bot.py                        # aiogram 3 (polling + webhook, /health, санитайзер WEBHOOK_SECRET)
│   ├── llm.py                        # Провайдеры Gemini (gemini-3.5-flash-lite) и FaqOnlyFallback
│   ├── retriever.py                  # Локальный поиск релевантных секций по Markdown
│   ├── system_prompt.md              # Защищённый от галлюцинаций и prompt-injection системный промпт
│   ├── knowledge_base.md             # 12 разделов базы знаний / FAQ
│   ├── requirements.txt              # Python-зависимости
│   ├── Dockerfile                    # Контейнерный запуск бота
│   ├── start_bot.bat                 # Быстрый локальный запуск на Windows
│   ├── .env.example                  # Шаблон переменных окружения (без секретов)
│   └── README.md                     # Инструкция по запуску бота
├── db/
│   ├── schema.sql                    # PostgreSQL DDL
│   └── seed.sql                      # Демо-данные (55 000 ₽)
├── docs/
│   ├── ARCHITECTURE.md               # Архитектура, формулы, пороги, 152-ФЗ
│   ├── API_CONTRACTS.md              # Контракты REST API
│   ├── README.md                     # Общее описание и чек-лист запуска
│   ├── finwise_logo_mark.svg         # Векторный логотип FinWise
│   ├── finwise_logo_brand_sheet.svg  # Векторный бренд-лист + чертёж гипербол
│   └── finwise_logo_brand_sheet.png  # Растровый бренд-лист для GitHub README
├── render.yaml                       # Blueprint-конфиг бесплатного деплоя бота на Render
├── .nojekyll                         # Прямая отдача статики на GitHub Pages
└── .gitignore                        # Исключает bot/.env, *.db, .venv/, __pycache__/
```

---

## Быстрый запуск

### Локально (сайт и Mini App)
Просто открой [`index.html`](index.html) в браузере (сборщик не требуется).

### Локально (Telegram-бот в режиме polling)
```powershell
cd bot
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
Copy-Item .env.example .env
# Заполни TELEGRAM_BOT_TOKEN и GEMINI_API_KEY в bot/.env
.\.venv\Scripts\python bot.py
```
Или запусти `bot/start_bot.bat`.

### Продакшен-деплой (GitHub Pages + Render Free)
- **Веб-версия:** `https://cherry-spt.github.io/finwise/`
- **Mini App (для `@BotFather` → Menu Button):** `https://cherry-spt.github.io/finwise/miniapp/`
- **Бот на Render:** `New + → Blueprint` → репозиторий `cherry-spt/finwise` (использует [`render.yaml`](render.yaml)):
  - Задать секреты `TELEGRAM_BOT_TOKEN` и `GEMINI_API_KEY`, плюс `MINIAPP_URL`, `WEB_DEMO_URL` и (опционально) `TG_CHANNEL_URL`.
  - `BOT_MODE=webhook`, `GEMINI_MODEL=gemini-3.5-flash-lite`, `WEBHOOK_SECRET` генерируется Render автоматически и санитайзится в `bot/bot.py` под формат `[A-Za-z0-9_-]` для Telegram API.
  - Проверка здоровья: `https://finwise-tg-bot.onrender.com/health` → `{"status": "ok", "mode": "webhook"}`.
  - Чтобы бесплатный Render не засыпал после 15 мин без трафика — настройте GET-пинг `/health` раз в 10 минут на `cron-job.org`.

---

## Безопасность
- Файл `bot/.env` с реальными ключами **никогда не коммитится** (защищён в `.gitignore`).
- В клиентских версиях действует принцип **Zero-Bank-Login** и экранирование пользовательского ввода (`escapeHtml`).
- В системном промпте бота используется защита от prompt-injection и галлюцинаций, плюс суточный лимит запросов (`DAILY_MESSAGE_LIMIT=15`).

---

## Команда и дорожная карта
Проект разрабатывается командой из 2 студентов к защите в **Акселераторе РТУ МИРЭА** (цель — грант 300 000 ₽):
- **Лиза** — Figma, дизайн-система, бэкенд.
- **Автор репозитория** — SQL, Telegram Mini App, фронтенд.

**Следующие шаги после MVP:**
1. Подключение PostgreSQL + REST API (по [`db/schema.sql`](db/schema.sql) и [`docs/API_CONTRACTS.md`](docs/API_CONTRACTS.md)).
2. Единая синхронизация между вебом, Telegram Mini App и ботом.
3. Мобильное приложение на Flutter (iOS / Android).
