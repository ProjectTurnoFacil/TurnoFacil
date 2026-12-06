CREATE TABLE IF NOT EXISTS businesses (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  category TEXT NOT NULL,
  slogan TEXT,
  description TEXT,
  address TEXT NOT NULL,
  phone TEXT,
  city TEXT DEFAULT 'Mocoa, Putumayo',
  rating DOUBLE PRECISION DEFAULT 4.9,
  review_count INTEGER DEFAULT 35,
  delivery_or_wait TEXT DEFAULT '15-30 min',
  image_url TEXT,
  cover_gradient TEXT DEFAULT 'from-emerald-900 to-slate-900',
  open_time TEXT DEFAULT '08:00',
  close_time TEXT DEFAULT '20:00',
  working_days TEXT DEFAULT '["lunes","martes","miercoles","jueves","viernes","sabado"]',
  slot_duration_default INTEGER DEFAULT 30,
  status TEXT DEFAULT 'activo',
  subscription_plan TEXT DEFAULT 'Plan Pro Empresarial',
  monthly_fee DOUBLE PRECISION DEFAULT 65000,
  commission_per_turn DOUBLE PRECISION DEFAULT 1000,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS services (
  id TEXT PRIMARY KEY,
  business_id TEXT NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  duration INTEGER NOT NULL,
  price DOUBLE PRECISION NOT NULL,
  description TEXT,
  badge TEXT,
  active INTEGER DEFAULT 1
);

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  role TEXT NOT NULL,
  business_id TEXT REFERENCES businesses(id) ON DELETE SET NULL,
  password TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tickets (
  id TEXT PRIMARY KEY,
  ticket_code TEXT NOT NULL,
  ticket_seq INTEGER NOT NULL,
  business_id TEXT NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  service_id TEXT NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  client_name TEXT NOT NULL,
  client_phone TEXT,
  client_email TEXT,
  user_id TEXT,
  party_size INTEGER DEFAULT 1,
  notes TEXT,
  date TEXT NOT NULL,
  time_slot TEXT NOT NULL,
  estimated_duration INTEGER NOT NULL,
  status TEXT DEFAULT 'espera',
  platform_fee_collected DOUBLE PRECISION DEFAULT 1000,
  assigned_employee_id TEXT,
  called_at TEXT,
  completed_at TEXT,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS inventory (
  id TEXT PRIMARY KEY,
  business_id TEXT NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  price DOUBLE PRECISION NOT NULL,
  stock INTEGER NOT NULL,
  unit TEXT DEFAULT 'porción',
  min_stock INTEGER DEFAULT 5,
  description TEXT,
  popular INTEGER DEFAULT 0,
  image_tag TEXT
);

CREATE TABLE IF NOT EXISTS platform_transactions (
  id TEXT PRIMARY KEY,
  business_id TEXT NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  business_name TEXT NOT NULL,
  type TEXT NOT NULL,
  concept TEXT NOT NULL,
  amount DOUBLE PRECISION NOT NULL,
  status TEXT DEFAULT 'completado',
  date TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ticket_history (
  id TEXT PRIMARY KEY,
  ticket_id TEXT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
  status TEXT NOT NULL,
  changed_by TEXT,
  timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  note TEXT
);

CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_idx ON users (LOWER(email));
CREATE INDEX IF NOT EXISTS services_business_id_idx ON services (business_id);
CREATE INDEX IF NOT EXISTS tickets_business_date_status_idx ON tickets (business_id, date, status);
CREATE INDEX IF NOT EXISTS tickets_code_upper_idx ON tickets (UPPER(ticket_code));
CREATE UNIQUE INDEX IF NOT EXISTS tickets_business_date_code_idx ON tickets (business_id, date, ticket_code);
CREATE UNIQUE INDEX IF NOT EXISTS tickets_business_date_slot_active_idx
  ON tickets (business_id, date, time_slot)
  WHERE status <> 'cancelado';
CREATE INDEX IF NOT EXISTS inventory_business_id_idx ON inventory (business_id);
CREATE INDEX IF NOT EXISTS transactions_date_idx ON platform_transactions (date DESC, created_at DESC);

ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_history ENABLE ROW LEVEL SECURITY;
