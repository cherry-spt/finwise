-- Демо-данные для защиты FinWise (российский студент/молодой специалист, 55 000 ₽/мес)

INSERT INTO users (id, email, telegram_id, locale, theme, currency, strictness_mode, rec_cadence)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'demo@finwise.local',
    NULL,
    'ru',
    'black-green-pink',
    'RUB',
    'balanced',
    'weekly'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO income_profiles (user_id, pay_frequency, base_amount_minor, is_active)
VALUES ('11111111-1111-1111-1111-111111111111', 'monthly', 5500000, true);

INSERT INTO budget_categories (user_id, slug, title, kind, accent_token, limit_minor, sort_order) VALUES
('11111111-1111-1111-1111-111111111111', 'housing',   'Жильё и ЖКХ',         'fixed',     '--op-housing',   1500000, 1),
('11111111-1111-1111-1111-111111111111', 'debt',      'Кредиты и рассрочки', 'debt',      '--op-debt',       600000, 2),
('11111111-1111-1111-1111-111111111111', 'food',      'Еда и продукты',      'essential', '--op-food',      1200000, 3),
('11111111-1111-1111-1111-111111111111', 'transport', 'Транспорт',           'essential', '--op-transport',  400000, 4),
('11111111-1111-1111-1111-111111111111', 'health',    'Здоровье и лекарства','essential', '--op-health',     200000, 5),
('11111111-1111-1111-1111-111111111111', 'goal',      'Цель и резерв',       'goal',      '--op-goal',       833400, 6),
('11111111-1111-1111-1111-111111111111', 'flexible',  'Гибкие траты',        'flexible',  '--op-flexible',   750000, 7)
ON CONFLICT (user_id, slug) DO NOTHING;

INSERT INTO goals (user_id, goal_type, title, target_minor, saved_minor, months_left)
VALUES ('11111111-1111-1111-1111-111111111111', 'purchase', 'Новый ноутбук', 6000000, 1000000, 6);

INSERT INTO bills (user_id, name, amount_minor, due_day, is_paid) VALUES
('11111111-1111-1111-1111-111111111111', 'Аренда / жильё',    1500000,  5, false),
('11111111-1111-1111-1111-111111111111', 'Платёж по кредиту',  600000, 18, false),
('11111111-1111-1111-1111-111111111111', 'Интернет',            70000, 25, true);

INSERT INTO transactions (user_id, category_id, direction, amount_minor, note, occurred_on)
SELECT '11111111-1111-1111-1111-111111111111', id, 'expense', 340000, 'Продукты на неделю', CURRENT_DATE
FROM budget_categories WHERE user_id = '11111111-1111-1111-1111-111111111111' AND slug = 'food';

INSERT INTO transactions (user_id, category_id, direction, amount_minor, note, occurred_on)
SELECT '11111111-1111-1111-1111-111111111111', id, 'expense', 120000, 'Проездной / метро', CURRENT_DATE
FROM budget_categories WHERE user_id = '11111111-1111-1111-1111-111111111111' AND slug = 'transport';

INSERT INTO transactions (user_id, category_id, direction, amount_minor, note, occurred_on)
SELECT '11111111-1111-1111-1111-111111111111', id, 'expense', 250000, 'ЖКХ и интернет', CURRENT_DATE
FROM budget_categories WHERE user_id = '11111111-1111-1111-1111-111111111111' AND slug = 'housing';
