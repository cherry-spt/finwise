# FinWise — Контракты REST API v1 (Backend ↔ SQL / Mini App / Flutter)

> Черновик контрактов для этапа 2 (связка бэкенда Лизы с PostgreSQL-схемой `db/schema.sql`, Mini App и Flutter).  
> Все денежные суммы передаются **целыми числами в копейках** (`*_minor`).

## Авторизация
- **Telegram Mini App:** заголовок `Authorization: tma <window.Telegram.WebApp.initData>` (сервер проверяет подпись HMAC-SHA256 с `BOT_TOKEN`).
- **Web / Flutter:** `Authorization: Bearer <jwt>`.

## 1. Загрузка состояния
`GET /api/v1/bootstrap`

```json
{
  "user": {
    "locale": "ru",
    "theme": "black-green-pink",
    "currency": "RUB",
    "strictness_mode": "balanced",
    "rec_cadence": "weekly"
  },
  "income": { "pay_frequency": "monthly", "base_amount_minor": 5500000 },
  "categories": [
    { "slug": "housing", "title": "Жильё и ЖКХ", "kind": "fixed", "limit_minor": 1500000, "spent_minor": 250000 },
    { "slug": "debt", "title": "Кредиты и рассрочки", "kind": "debt", "limit_minor": 600000, "spent_minor": 0 }
  ],
  "goal": { "goal_type": "purchase", "title": "Новый ноутбук", "target_minor": 6000000, "saved_minor": 1000000, "months_left": 6 },
  "bills": [{ "id": "uuid", "name": "Интернет", "amount_minor": 70000, "due_day": 25, "is_paid": true }],
  "health": {
    "overall": "warn",
    "ok_count": 5,
    "total_checks": 6,
    "checks": [
      { "key": "debt", "status": "ok", "badge": "Рационально", "reason": "Кредиты: 11% дохода (норма до 25%)." }
    ]
  }
}
```

## 2. Обновление бюджета и дохода
`PUT /api/v1/budget`

```json
{
  "pay_frequency": "monthly",
  "base_amount_minor": 5500000,
  "limits": {
    "housing": 1500000,
    "debt": 600000,
    "food": 1200000,
    "transport": 400000,
    "health": 200000,
    "goal": 833400,
    "flexible": 750000
  }
}
```
*Ответ:* `200 OK` с пересчитанным объектом `health`.

## 3. Операции (траты)
- `GET /api/v1/expenses?month=2026-12&category=food` — список трат.
- `POST /api/v1/expenses`
  ```json
  { "category_slug": "food", "amount_minor": 340000, "note": "Продукты", "occurred_on": "2026-12-26" }
  ```
- `DELETE /api/v1/expenses/{id}` — удаление траты (204 No Content).

## 4. Счета и платежи
- `POST /api/v1/bills` — создать регулярный счёт (`name`, `amount_minor`, `due_day`).
- `PATCH /api/v1/bills/{id}` — переключить `is_paid`.
- `DELETE /api/v1/bills/{id}` — удалить счёт.

## 5. Цели
- `PUT /api/v1/goals/primary` — обновить `goal_type`, `title`, `target_minor`, `saved_minor`, `months_left`.
- `POST /api/v1/goals/primary/topup` — `{ "amount_minor": 200000 }`.

## 6. Настройки пользователя
- `PATCH /api/v1/settings` — `{ "locale": "ru", "theme": "black-green-pink", "currency": "RUB", "strictness_mode": "balanced", "rec_cadence": "weekly" }`.
