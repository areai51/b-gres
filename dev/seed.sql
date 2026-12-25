-- Seed data for the b-gres dev database (shop). Safe to run repeatedly:
-- it drops and recreates the public and analytics schemas first.

DROP SCHEMA IF EXISTS analytics CASCADE;
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
CREATE SCHEMA analytics;

CREATE TABLE public.customers (
    id bigserial PRIMARY KEY,
    name text NOT NULL,
    email text NOT NULL UNIQUE,
    phone text,
    city text,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.products (
    id bigserial PRIMARY KEY,
    sku text NOT NULL UNIQUE,
    name text NOT NULL,
    category text NOT NULL,
    price_cents integer NOT NULL CHECK (price_cents >= 0),
    in_stock boolean NOT NULL DEFAULT true,
    attributes jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.orders (
    id bigserial PRIMARY KEY,
    customer_id bigint NOT NULL REFERENCES public.customers(id),
    status text NOT NULL CHECK (status IN ('pending', 'paid', 'shipped', 'cancelled', 'refunded')),
    total_cents integer NOT NULL DEFAULT 0,
    note text,
    placed_at timestamptz NOT NULL,
    shipped_at timestamptz
);

CREATE TABLE public.order_items (
    order_id bigint NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    product_id bigint NOT NULL REFERENCES public.products(id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price_cents integer NOT NULL CHECK (unit_price_cents >= 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE public."Weird ""Name" (
    id bigserial PRIMARY KEY,
    "Odd Column" text,
    value integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.customers (name, email, phone, city, metadata, created_at)
SELECT
    CASE (i % 10)
        WHEN 0 THEN 'Ada Lovelace'
        WHEN 1 THEN 'Alan Turing'
        WHEN 2 THEN 'Grace Hopper'
        WHEN 3 THEN 'Edsger Dijkstra'
        WHEN 4 THEN 'Barbara Liskov'
        WHEN 5 THEN 'Donald Knuth'
        WHEN 6 THEN 'Margaret Hamilton'
        WHEN 7 THEN 'Ken Thompson'
        WHEN 8 THEN 'Frances Allen'
        ELSE 'Leslie Lamport'
    END || ' ' || i::text,
    'customer' || i || '@example.com',
    CASE WHEN i % 3 = 0 THEN NULL
         ELSE '+1-555-' || lpad((1000 + i * 7)::text, 4, '0') END,
    CASE (i % 8)
        WHEN 0 THEN 'London'
        WHEN 1 THEN 'Berlin'
        WHEN 2 THEN 'Lisbon'
        WHEN 3 THEN 'Toronto'
        WHEN 4 THEN 'Tokyo'
        WHEN 5 THEN 'Austin'
        WHEN 6 THEN 'Oslo'
        ELSE 'Dublin'
    END,
    jsonb_build_object(
        'tier', CASE (i % 3) WHEN 0 THEN 'free' WHEN 1 THEN 'pro' ELSE 'team' END,
        'marketing', i % 2 = 0,
        'signup_source', CASE (i % 3) WHEN 0 THEN 'web' WHEN 1 THEN 'referral' ELSE 'event' END
    ),
    timestamptz '2025-01-01 09:00:00+00' + (i * interval '4 days')
FROM generate_series(1, 40) AS g(i);

INSERT INTO public.products (sku, name, category, price_cents, in_stock, attributes, created_at) VALUES
    ('KB-001', 'Mechanical Keyboard', 'peripherals', 12900, true, '{"switch": "brown", "wireless": false}', '2025-01-02 10:00:00+00'),
    ('MS-002', 'Wireless Mouse', 'peripherals', 5900, true, '{"dpi": 1600, "color": "graphite"}', '2025-01-02 10:05:00+00'),
    ('MN-003', '27 Inch Monitor', 'displays', 34900, true, '{"panel": "IPS", "hz": 75}', '2025-01-03 10:00:00+00'),
    ('DK-004', 'USB-C Dock', 'accessories', 18900, false, '{"ports": ["hdmi", "usb-a", "ethernet"]}', '2025-01-03 10:10:00+00'),
    ('HD-005', 'Noise Cancelling Headphones', 'audio', 24900, true, '{"battery_hours": 30, "color": "black"}', '2025-01-04 10:00:00+00'),
    ('SP-006', 'Desk Speaker', 'audio', 8900, true, NULL, '2025-01-04 10:15:00+00'),
    ('CB-007', 'Braided USB-C Cable 2m', 'accessories', 1900, true, '{"length_cm": 200}', '2025-01-05 10:00:00+00'),
    ('LS-008', 'Laptop Stand', 'accessories', 4900, true, '{"material": "aluminum"}', '2025-01-05 10:20:00+00'),
    ('WC-009', 'HD Webcam', 'peripherals', 7900, false, '{"resolution": "1080p"}', '2025-01-06 10:00:00+00'),
    ('CH-010', 'Ergonomic Chair', 'furniture', 49900, true, '{"adjustable": true}', '2025-01-06 10:30:00+00'),
    ('DS-011', 'Standing Desk', 'furniture', 59900, false, NULL, '2025-01-07 10:00:00+00'),
    ('BP-012', 'Laptop Backpack', 'bags', 9900, true, '{"liters": 24, "water_resistant": true}', '2025-01-07 10:45:00+00'),
    ('MK-013', 'Streaming Microphone', 'audio', 13900, true, '{"pattern": "cardioid"}', '2025-01-08 10:00:00+00'),
    ('NB-014', 'Laptop Sleeve 14 Inch', 'bags', 3900, true, '{"color": "navy"}', '2025-01-08 10:20:00+00'),
    ('HB-015', 'Powered USB Hub', 'accessories', 4500, true, '{"ports": 7}', '2025-01-09 10:00:00+00');

INSERT INTO public.orders (customer_id, status, total_cents, note, placed_at, shipped_at)
SELECT
    1 + (i % 40),
    CASE (i % 10)
        WHEN 0 THEN 'pending'
        WHEN 1 THEN 'paid'
        WHEN 2 THEN 'shipped'
        WHEN 3 THEN 'shipped'
        WHEN 4 THEN 'paid'
        WHEN 5 THEN 'shipped'
        WHEN 6 THEN 'cancelled'
        WHEN 7 THEN 'refunded'
        WHEN 8 THEN 'paid'
        ELSE 'shipped'
    END,
    0,
    CASE WHEN i % 7 = 0 THEN 'Leave at the front desk' ELSE NULL END,
    timestamptz '2025-06-01 08:00:00+00' + (i * interval '4 hours'),
    CASE WHEN (i % 10) IN (2, 3, 5, 7, 9)
         THEN timestamptz '2025-06-01 08:00:00+00' + (i * interval '4 hours') + interval '1 day'
         ELSE NULL END
FROM generate_series(1, 600) AS g(i);

INSERT INTO public.order_items (order_id, product_id, quantity, unit_price_cents)
SELECT
    o.id,
    p.id,
    1 + (((o.id + n) % 4)::integer),
    p.price_cents
FROM public.orders o
CROSS JOIN LATERAL generate_series(0, (o.id % 3)::integer) AS g(n)
JOIN public.products p ON p.id = 1 + ((o.id * 7 + n * 5) % 15);

UPDATE public.orders o
SET total_cents = t.total
FROM (
    SELECT order_id, sum(quantity * unit_price_cents)::integer AS total
    FROM public.order_items
    GROUP BY order_id
) t
WHERE t.order_id = o.id;

INSERT INTO public."Weird ""Name" ("Odd Column", value, created_at) VALUES
    ('alpha', 10, '2025-01-02 10:00:00+00'),
    (NULL, 20, '2025-01-03 10:00:00+00'),
    ('with "quotes"', 30, '2025-01-04 10:00:00+00'),
    ('gamma', 40, '2025-01-05 10:00:00+00'),
    (NULL, 50, '2025-01-06 10:00:00+00');

CREATE VIEW public.order_totals AS
SELECT
    o.id AS order_id,
    c.name AS customer_name,
    o.status,
    o.total_cents,
    COALESCE(sum(oi.quantity), 0)::bigint AS item_count,
    o.placed_at,
    o.shipped_at
FROM public.orders o
JOIN public.customers c ON c.id = o.customer_id
LEFT JOIN public.order_items oi ON oi.order_id = o.id
GROUP BY o.id, c.name, o.status, o.total_cents, o.placed_at, o.shipped_at;

CREATE TABLE analytics.daily_sales AS
SELECT
    o.placed_at::date AS day,
    count(*)::bigint AS order_count,
    sum(o.total_cents)::bigint AS revenue_cents
FROM public.orders o
GROUP BY o.placed_at::date;

ANALYZE;
