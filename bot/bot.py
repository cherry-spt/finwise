import asyncio
import logging
import os
import re
from pathlib import Path

import aiosqlite
from aiohttp import web
from aiogram import Bot, Dispatcher, F
from aiogram.filters import Command, CommandStart
from aiogram.types import InlineKeyboardButton, InlineKeyboardMarkup, Message, WebAppInfo
from aiogram.webhook.aiohttp_server import SimpleRequestHandler, setup_application
from dotenv import load_dotenv

from llm import FaqOnlyProvider, build_provider
from retriever import KnowledgeRetriever

BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s")
logger = logging.getLogger("finwise_bot")

BOT_TOKEN = os.environ["TELEGRAM_BOT_TOKEN"]
CHANNEL_URL = os.environ.get("TG_CHANNEL_URL", "https://t.me/your_finwise_channel")
WEB_DEMO_URL = os.environ.get("WEB_DEMO_URL", "https://your-finwise-demo.example")
MINIAPP_URL = os.environ.get("MINIAPP_URL", "").strip()
DAILY_LIMIT = int(os.environ.get("DAILY_MESSAGE_LIMIT", "15"))
DB_PATH = os.environ.get("BOT_DB_PATH", str(BASE_DIR / "bot_data.db"))

# Режим работы: polling (локально / Kerit / VPS) | webhook (Render Free и т.п.)
BOT_MODE = os.environ.get("BOT_MODE", "polling").strip().lower()
WEBHOOK_BASE_URL = os.environ.get("WEBHOOK_BASE_URL", os.environ.get("RENDER_EXTERNAL_URL", "")).rstrip("/")
WEBHOOK_PATH = os.environ.get("WEBHOOK_PATH", "/webhook")
WEBHOOK_SECRET = re.sub(r"[^A-Za-z0-9_-]", "", os.environ.get("WEBHOOK_SECRET", ""))[:256]
PORT = int(os.environ.get("PORT", "8080"))

retriever = KnowledgeRetriever(BASE_DIR / "knowledge_base.md")
llm_provider = build_provider(BASE_DIR / "system_prompt.md")
faq_fallback = FaqOnlyProvider()
dp = Dispatcher()


def build_keyboard() -> InlineKeyboardMarkup | None:
    rows: list[list[InlineKeyboardButton]] = []
    if MINIAPP_URL.startswith("https://"):
        rows.append([InlineKeyboardButton(text="📱 Открыть Mini App", web_app=WebAppInfo(url=MINIAPP_URL))])
    if CHANNEL_URL.startswith("https://") and "your_finwise_channel" not in CHANNEL_URL:
        rows.append([InlineKeyboardButton(text="📘 Краткий гайд (TG-канал)", url=CHANNEL_URL)])
    if WEB_DEMO_URL.startswith("https://") and ".example" not in WEB_DEMO_URL:
        rows.append([InlineKeyboardButton(text="🌐 Веб-демо FinWise", url=WEB_DEMO_URL)])
    return InlineKeyboardMarkup(inline_keyboard=rows) if rows else None


async def init_db() -> None:
    async with aiosqlite.connect(DB_PATH) as db:
        await db.execute(
            """
            CREATE TABLE IF NOT EXISTS bot_logs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                tg_user_id INTEGER NOT NULL,
                day TEXT NOT NULL,
                query TEXT NOT NULL,
                reply_len INTEGER NOT NULL,
                provider TEXT NOT NULL,
                created_at TEXT NOT NULL DEFAULT (datetime('now'))
            )
            """
        )
        await db.execute("CREATE INDEX IF NOT EXISTS idx_bot_logs_user_day ON bot_logs (tg_user_id, day)")
        await db.commit()


async def remaining_quota(user_id: int) -> int:
    async with aiosqlite.connect(DB_PATH) as db:
        cur = await db.execute(
            "SELECT COUNT(*) FROM bot_logs WHERE tg_user_id = ? AND day = DATE('now')",
            (user_id,),
        )
        (used,) = await cur.fetchone()
    return max(0, DAILY_LIMIT - used)


async def log_interaction(user_id: int, query: str, reply_len: int, provider_name: str) -> None:
    async with aiosqlite.connect(DB_PATH) as db:
        await db.execute(
            "INSERT INTO bot_logs (tg_user_id, day, query, reply_len, provider) VALUES (?, DATE('now'), ?, ?, ?)",
            (user_id, query[:500], reply_len, provider_name),
        )
        await db.commit()


@dp.message(CommandStart())
async def cmd_start(message: Message) -> None:
    await message.answer(
        "Привет! Я ИИ-помощник FinWise.\n\n"
        "Что я умею:\n"
        "• Объяснить, как работают плашки «Рационально / На грани / Нерационально».\n"
        "• Ответить на вопросы по веб-приложению и безопасности (Zero-Bank-Login).\n"
        "• Быстро прикинуть твой бюджет по цифрам прямо в чате.\n\n"
        "Пример: «доход 55000, жильё 15000, кредит 6000, цель 60000 за 6 мес.»\n\n"
        "Сейчас бот работает отдельно от веб-приложения и не сохраняет твой баланс.",
        reply_markup=build_keyboard(),
    )


@dp.message(Command("help"))
async def cmd_help(message: Message) -> None:
    left = await remaining_quota(message.from_user.id)
    await message.answer(
        f"Напиши любой вопрос про FinWise или пришли суммы дохода, жилья, кредитов и цели.\n"
        f"Осталось запросов на сегодня: {left} из {DAILY_LIMIT}.",
        reply_markup=build_keyboard(),
    )


@dp.message(F.text)
async def handle_message(message: Message) -> None:
    text = (message.text or "").strip()
    if not text:
        return
    user_id = message.from_user.id
    if await remaining_quota(user_id) <= 0:
        await message.answer(
            f"На сегодня лимит ({DAILY_LIMIT} сообщений) исчерпан. Загляни в гайд в канале или возвращайся завтра.",
            reply_markup=build_keyboard(),
        )
        return

    context = retriever.retrieve(text)
    provider_name = type(llm_provider).__name__
    try:
        answer = await llm_provider.generate(text, context)
    except Exception:
        logger.exception("Primary LLM failed, falling back to FAQ snippet")
        provider_name = "FaqOnlyFallback"
        answer = await faq_fallback.generate(text, context)

    await log_interaction(user_id, text, len(answer), provider_name)
    await message.answer(answer, reply_markup=build_keyboard())


async def on_webhook_startup(bot: Bot) -> None:
    await init_db()
    if not WEBHOOK_BASE_URL:
        raise RuntimeError("Set WEBHOOK_BASE_URL (or deploy on Render where RENDER_EXTERNAL_URL is set)")
    url = f"{WEBHOOK_BASE_URL}{WEBHOOK_PATH}"
    await bot.set_webhook(url=url, secret_token=WEBHOOK_SECRET or None, drop_pending_updates=True)
    logger.info("Webhook registered at %s", url)


async def run_webhook() -> None:
    bot = Bot(token=BOT_TOKEN)
    dp.startup.register(on_webhook_startup)
    app = web.Application()
    app.router.add_get("/health", lambda _: web.json_response({"status": "ok", "mode": "webhook"}))
    SimpleRequestHandler(dispatcher=dp, bot=bot, secret_token=WEBHOOK_SECRET or None).register(app, path=WEBHOOK_PATH)
    setup_application(app, dp, bot=bot)
    runner = web.AppRunner(app)
    await runner.setup()
    site = web.TCPSite(runner, "0.0.0.0", PORT)
    await site.start()
    logger.info("FinWise webhook server listening on 0.0.0.0:%s", PORT)
    await asyncio.Event().wait()


async def run_polling() -> None:
    await init_db()
    bot = Bot(token=BOT_TOKEN)
    await bot.delete_webhook(drop_pending_updates=False)
    logger.info("FinWise bot started polling")
    await dp.start_polling(bot)


if __name__ == "__main__":
    if BOT_MODE == "webhook":
        asyncio.run(run_webhook())
    else:
        asyncio.run(run_polling())
