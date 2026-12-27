import re
from pathlib import Path


class KnowledgeRetriever:
    """Лёгкий локальный поиск по разделам `## ` в Markdown без векторной БД."""

    def __init__(self, path: Path) -> None:
        raw = path.read_text(encoding="utf-8")
        self.sections = [
            sec.strip()
            for sec in re.split(r"(?=^## )", raw, flags=re.MULTILINE)
            if sec.strip()
        ]

    @staticmethod
    def _tokenize(text: str) -> set[str]:
        return {w for w in re.findall(r"[a-zа-яё0-9]{3,}", text.lower())}

    def retrieve(self, query: str, top_k: int = 4) -> str:
        q_tokens = self._tokenize(query)
        if not q_tokens:
            return "\n\n---\n\n".join(self.sections[:3])

        scored: list[tuple[int, str]] = []
        for sec in self.sections:
            sec_tokens = self._tokenize(sec)
            # Учитываем точные совпадения и простые префиксы (для русских падежей)
            score = sum(
                2 if tok in sec_tokens else (1 if any(s.startswith(tok[:4]) for s in sec_tokens) else 0)
                for tok in q_tokens
                if len(tok) >= 4
            )
            scored.append((score, sec))

        scored.sort(key=lambda item: item[0], reverse=True)
        picked = [sec for sc, sec in scored[:top_k] if sc > 0]
        if not picked:
            picked = self.sections[:3]
        return "\n\n---\n\n".join(picked)
