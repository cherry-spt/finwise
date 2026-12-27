-- ============================================================================
-- FinWise PostgreSQL Schema v1.0
-- Все денежные значения хранятся в ЦЕЛЫХ КОПЕЙКАХ (BIGINT, без float-ошибок).
-- Безопасность: без банковских паролей, номеров карт и SMS-кодов (Zero-Bank-Login).
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Пользователи (web / Telegram Mini App / Flutter)
CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email           TEXT UNIQUE,
    telegram_id     BIGINT UNIQUE,
    locale          TEXT NOT NULL DEFAULT 'ru' CHECK (locale IN ('ru', 'en')),
    theme           TEXT NOT NULL DEFAULT 'black-green-pink'
                        CHECK (theme IN ('black-green-pink', 'white-green-pink', 'orange-black-white-gray')),
    currency        TEXT NOT NULL DEFAULT 'RUB' CHECK (currency IN ('RUB', 'USD', 'EUR', 'MXN', 'BRL')),
    strictness_mode TEXT NOT NULL DEFAULT 'balanced' CHECK (strictness_mode IN ('gentle', 'balanced', 'strict')),
    rec_cadence     TEXT NOT NULL DEFAULT 'weekly' CHECK (rec_cadence IN ('daily', 'weekly')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Профиль дохода (базовый гарантированный минимум для нерегулярных доходов)
CREATE TABLE IF NOT EXISTS income_profiles (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    pay_frequency     TEXT NOT NULL CHECK (pay_frequency IN ('monthly', 'biweekly', 'semimonthly', 'weekly', 'irregular')),
    base_amount_minor BIGINT NOT NULL CHECK (base_amount_minor >= 0),
    is_active         BOOLEAN NOT NULL DEFAULT true,
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_income_active ON income_profiles (user_id) WHERE is_active = true;

-- 3. Категории бюджета (жильё и кредиты РАЗДЕЛЕНЫ для корректного расчёта ПДН!)
CREATE TABLE IF NOT EXISTS budget_categories (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    slug         TEXT NOT NULL CHECK (slug IN ('housing', 'debt', 'food', 'transport', 'health', 'goal', 'flexible')),
    title        TEXT NOT NULL,
    kind         TEXT NOT NULL CHECK (kind IN ('fixed', 'debt', 'essential', 'goal', 'flexible')),
    accent_token TEXT NOT NULL,
    limit_minor  BIGINT NOT NULL DEFAULT 0 CHECK (limit_minor >= 0),
    sort_order   INT NOT NULL DEFAULT 0,
    UNIQUE (user_id, slug)
);

-- 4. Журнал операций (траты и доп. поступления)
CREATE TABLE IF NOT EXISTS transactions (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id  UUID REFERENCES budget_categories(id) ON DELETE SET NULL,
    direction    TEXT NOT NULL DEFAULT 'expense' CHECK (direction IN ('expense', 'income')),
    amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
    note         TEXT,
    occurred_on  DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_tx_user_date ON transactions (user_id, occurred_on DESC);
CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions (category_id);

-- 5. Регулярные счета и даты списания (предотвращение кассовых разрывов)
CREATE TABLE IF NOT EXISTS bills (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id  UUID REFERENCES budget_categories(id) ON DELETE SET NULL,
    name         TEXT NOT NULL,
    amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
    due_day      INT NOT NULL CHECK (due_day BETWEEN 1 AND 31),
    is_paid      BOOLEAN NOT NULL DEFAULT false,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_bills_user_day ON bills (user_id, due_day);

-- 6. Финансовые цели
CREATE TABLE IF NOT EXISTS goals (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    goal_type    TEXT NOT NULL CHECK (goal_type IN ('purchase', 'reserve', 'reduce', 'target')),
    title        TEXT NOT NULL,
    target_minor BIGINT NOT NULL CHECK (target_minor >= 0),
    saved_minor  BIGINT NOT NULL DEFAULT 0 CHECK (saved_minor >= 0),
    months_left  INT NOT NULL CHECK (months_left BETWEEN 1 AND 120),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_goals_user ON goals (user_id);

-- ============================================================================
-- АНАЛИТИЧЕСКИЕ ПРЕДСТАВЛЕНИЯ (VIEWS) ДЛЯ БЭКЕНДА И ДАШБОРДА
-- ============================================================================

-- План vs факт по категориям за текущий месяц
CREATE OR REPLACE VIEW v_category_spend_current_month AS
SELECT
    c.user_id,
    c.id AS category_id,
    c.slug,
    c.kind,
    c.limit_minor,
    COALESCE(SUM(t.amount_minor) FILTER (
        WHERE t.direction = 'expense'
          AND date_trunc('month', t.occurred_on) = date_trunc('month', CURRENT_DATE)
    ), 0) AS spent_minor,
    c.limit_minor - COALESCE(SUM(t.amount_minor) FILTER (
        WHERE t.direction = 'expense'
          AND date_trunc('month', t.occurred_on) = date_trunc('month', CURRENT_DATE)
    ), 0) AS remaining_minor
FROM budget_categories c
LEFT JOIN transactions t ON t.category_id = c.id
GROUP BY c.user_id, c.id, c.slug, c.kind, c.limit_minor;

-- Сводка нагрузки (исходные доли для движка «Рационально / На грани / Нерационально»)
CREATE OR REPLACE VIEW v_monthly_health_inputs AS
WITH norm_income AS (
    SELECT
        user_id,
        CASE pay_frequency
            WHEN 'biweekly'    THEN ROUND((base_amount_minor * 26.0) / 12.0)::BIGINT
            WHEN 'semimonthly' THEN base_amount_minor * 2
            WHEN 'weekly'      THEN ROUND((base_amount_minor * 52.0) / 12.0)::BIGINT
            ELSE base_amount_minor
        END AS monthly_income_minor
    FROM income_profiles
    WHERE is_active = true
),
cat_totals AS (
    SELECT
        user_id,
        COALESCE(SUM(limit_minor) FILTER (WHERE slug = 'housing'), 0) AS housing_minor,
        COALESCE(SUM(limit_minor) FILTER (WHERE slug = 'debt'), 0)    AS debt_minor,
        COALESCE(SUM(limit_minor) FILTER (WHERE slug IN ('food', 'transport', 'health')), 0) AS essentials_minor,
        COALESCE(SUM(limit_minor) FILTER (WHERE slug = 'goal'), 0)    AS goal_minor,
        COALESCE(SUM(limit_minor) FILTER (WHERE slug = 'flexible'), 0) AS flexible_minor,
        COALESCE(SUM(limit_minor), 0) AS allocated_minor
    FROM budget_categories
    GROUP BY user_id
)
SELECT
    u.id AS user_id,
    u.strictness_mode,
    COALESCE(ni.monthly_income_minor, 0) AS monthly_income_minor,
    COALESCE(ct.housing_minor, 0) AS housing_minor,
    COALESCE(ct.debt_minor, 0) AS debt_minor,
    COALESCE(ct.essentials_minor, 0) AS essentials_minor,
    COALESCE(ct.goal_minor, 0) AS goal_minor,
    COALESCE(ct.flexible_minor, 0) AS flexible_minor,
    COALESCE(ct.allocated_minor, 0) AS allocated_minor,
    COALESCE(ni.monthly_income_minor, 0) - COALESCE(ct.allocated_minor, 0) AS unallocated_minor
FROM users u
LEFT JOIN norm_income ni ON ni.user_id = u.id
LEFT JOIN cat_totals ct ON ct.user_id = u.id;
