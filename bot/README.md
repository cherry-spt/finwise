# FinWise Telegram AI Bot (`Gemini 2.5 Flash`)

Автономный Telegram-бот: отвечает по базе знаний `knowledge_base.md`, объясняет плашки **`Рационально / На грани / Нерационально`**, делает быстрые прикидки бюджета в переписке и ведёт в Telegram-канал / веб-демо / Mini App. **Без синхронизации с веб-приложением.**

## Локальный запуск (Python 3.12+)

```bash
cd bot
python -m venv .venv
# Windows PowerShell:
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env
# Заполните TELEGRAM_BOT_TOKEN и GEMINI_API_KEY в .env
python bot.py
```

## Деплой через Docker

```bash
docker build -t finwise-bot ./bot
docker run -d --name finwise-bot --restart unless-stopped --env-file ./bot/.env finwise-bot
```

> **Важно для РФ:** прямой доступ к Gemini API с российских IP может быть ограничен. Размещайте контейнер на зарубежном VPS (или укажите `LLM_PROVIDER=faq_only` для мгновенного резервного режима на защите без LLM).

## Файлы
- `bot.py` — команды `/start`, `/help`, rate limit (`15 msg/day`), логи в SQLite, inline-кнопки.
- `llm.py` — интерфейс `LLMProvider` (`GeminiProvider` + `FaqOnlyProvider`).
- `retriever.py` — локальный keyword/prefix-поиск по `knowledge_base.md` без векторной БД.
- `system_prompt.md` — защищённый системный промпт (anti-hallucination + prompt-injection defense).
- `knowledge_base.md` — структурированный FAQ по FinWise.
