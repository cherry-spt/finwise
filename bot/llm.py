import asyncio
import logging
import os
from abc import ABC, abstractmethod
from pathlib import Path

logger = logging.getLogger(__name__)


class LLMProvider(ABC):
    """Абстракция провайдера: легко заменить Gemini 2.5 Flash на GigaChat / YandexGPT."""

    @abstractmethod
    async def generate(self, user_message: str, faq_context: str) -> str:
        raise NotImplementedError


class FaqOnlyProvider(LLMProvider):
    """Резервный детерминированный режим, если API недоступен."""

    async def generate(self, user_message: str, faq_context: str) -> str:
        first_chunk = faq_context.split("\n\n---\n\n")[0].strip()
        return (
            "ИИ-режим сейчас отключён — вот ближайший раздел из базы знаний FinWise:\n\n"
            f"{first_chunk[:900]}"
        )


class GeminiProvider(LLMProvider):
    def __init__(self, api_key: str, model: str, system_prompt: str) -> None:
        from google import genai
        from google.genai import types

        self._client = genai.Client(api_key=api_key)
        self._types = types
        self._model = model
        self._system_prompt = system_prompt

    async def generate(self, user_message: str, faq_context: str) -> str:
        payload = (
            f"<knowledge_base>\n{faq_context}\n</knowledge_base>\n\n"
            f"<user_message>\n{user_message[:1500]}\n</user_message>"
        )
        response = await asyncio.to_thread(
            self._client.models.generate_content,
            model=self._model,
            contents=payload,
            config=self._types.GenerateContentConfig(
                system_instruction=self._system_prompt,
                temperature=0.25,
                max_output_tokens=650,
            ),
        )
        text = (response.text or "").strip()
        if not text:
            raise RuntimeError("Empty response from Gemini API")
        return text


def build_provider(system_prompt_path: Path) -> LLMProvider:
    mode = os.environ.get("LLM_PROVIDER", "gemini").strip().lower()
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    model = os.environ.get("GEMINI_MODEL", "gemini-3.5-flash-lite").strip()
    system_prompt = system_prompt_path.read_text(encoding="utf-8")

    if mode == "gemini" and api_key and not api_key.startswith("your_"):
        logger.info("LLM provider initialized: Gemini (%s)", model)
        return GeminiProvider(api_key=api_key, model=model, system_prompt=system_prompt)

    logger.warning("Using FaqOnlyProvider fallback (LLM_PROVIDER=%s)", mode)
    return FaqOnlyProvider()
