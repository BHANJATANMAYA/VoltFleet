-- Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Create Vehicles Table
CREATE TABLE IF NOT EXISTS public.vehicles (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  vehicle_id TEXT NOT NULL UNIQUE,
  model TEXT NOT NULL,
  battery_pct INTEGER NOT NULL CHECK (battery_pct >= 0 AND battery_pct <= 100),
  status TEXT NOT NULL CHECK (status IN ('available', 'in_use', 'charging', 'offline')),
  latitude FLOAT NOT NULL,
  longitude FLOAT NOT NULL,
  last_updated TIMESTAMPTZ DEFAULT now()
);

-- 2. Create Trips Table
CREATE TABLE IF NOT EXISTS public.trips (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  start_time TIMESTAMPTZ NOT NULL DEFAULT now(),
  end_time TIMESTAMPTZ,
  distance_km FLOAT,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled'))
);

-- 3. Create Feedback Table
CREATE TABLE IF NOT EXISTS public.feedback (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  stars INTEGER NOT NULL CHECK (stars >= 1 AND stars <= 5),
  comment TEXT DEFAULT '',
  categories TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 4. Enable Realtime Publications
-- Enable realtime updates specifically for the vehicles table stream
-- 4. Enable Supabase Realtime for vehicles table idempotently
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_rel pr
    JOIN pg_publication p ON p.oid = pr.prpubid
    JOIN pg_class c ON c.oid = pr.prrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE p.pubname = 'supabase_realtime'
      AND n.nspname = 'public'
      AND c.relname = 'vehicles'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.vehicles;
  END IF;
END $$;
-- 5. Row Level Security (RLS) Policies
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;

-- Vehicles Policies
DROP POLICY IF EXISTS "Allow public read access to vehicles" ON public.vehicles;
CREATE POLICY "Allow public read access to vehicles" ON public.vehicles
  FOR SELECT TO authenticated, anon USING (true);

DROP POLICY IF EXISTS "Allow authenticated users to update vehicles status" ON public.vehicles;
CREATE POLICY "Allow authenticated users to update vehicles status" ON public.vehicles
  FOR UPDATE TO authenticated USING (true);

-- Trips Policies
DROP POLICY IF EXISTS "Allow authenticated users to read trips" ON public.trips;
CREATE POLICY "Allow authenticated users to read trips" ON public.trips
  FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Allow authenticated users to insert trips" ON public.trips;
CREATE POLICY "Allow authenticated users to insert trips" ON public.trips
  FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow authenticated users to update own trips" ON public.trips;
CREATE POLICY "Allow authenticated users to update own trips" ON public.trips
  FOR UPDATE TO authenticated USING (auth.uid() = user_id);

-- Feedback Policies
DROP POLICY IF EXISTS "Allow authenticated users to read feedback" ON public.feedback;
CREATE POLICY "Allow authenticated users to read feedback" ON public.feedback
  FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Allow authenticated users to insert feedback" ON public.feedback;
CREATE POLICY "Allow authenticated users to insert feedback" ON public.feedback
  FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);

-- 6. Seed Data (20 Vehicles with Parul University coordinates)
INSERT INTO public.vehicles (vehicle_id, model, battery_pct, status, latitude, longitude, last_updated)
VALUES
  ('EV-001', 'Tata Nexon EV', 84, 'available', 22.2858, 73.3612, now() - INTERVAL '5 minutes'),
  ('EV-002', 'Tata Nexon EV', 92, 'available', 22.2905, 73.3590, now() - INTERVAL '12 minutes'),
  ('EV-003', 'Tata Tigor EV', 45, 'available', 22.2871, 73.3670, now() - INTERVAL '8 minutes'),
  ('EV-004', 'MG ZS EV', 78, 'in_use', 22.2915, 73.3642, now() - INTERVAL '1 minute'),
  ('EV-005', 'Hyundai Kona Electric', 12, 'charging', 22.2830, 73.3620, now() - INTERVAL '30 minutes'),
  ('EV-006', 'Ather 450X', 65, 'available', 22.2892, 73.3695, now() - INTERVAL '15 minutes'),
  ('EV-007', 'Tata Nexon EV', 98, 'available', 22.2865, 73.3570, now() - INTERVAL '22 minutes'),
  ('EV-008', 'Tata Tigor EV', 55, 'in_use', 22.2930, 73.3610, now() - INTERVAL '3 minutes'),
  ('EV-009', 'MG ZS EV', 34, 'available', 22.2815, 73.3650, now() - INTERVAL '19 minutes'),
  ('EV-010', 'Hyundai Kona Electric', 88, 'charging', 22.2878, 73.3638, now() - INTERVAL '45 minutes'),
  ('EV-011', 'Ather 450X', 23, 'offline', 22.2900, 73.3665, now() - INTERVAL '2 hours'),
  ('EV-012', 'Tata Nexon EV', 73, 'available', 22.2842, 73.3601, now() - INTERVAL '6 minutes'),
  ('EV-013', 'Tata Tigor EV', 61, 'available', 22.2921, 73.3585, now() - INTERVAL '25 minutes'),
  ('EV-014', 'MG ZS EV', 16, 'charging', 22.2860, 73.3648, now() - INTERVAL '50 minutes'),
  ('EV-015', 'Hyundai Kona Electric', 91, 'in_use', 22.2895, 73.3618, now() - INTERVAL '4 minutes'),
  ('EV-016', 'Ather 450X', 50, 'available', 22.2825, 73.3680, now() - INTERVAL '18 minutes'),
  ('EV-017', 'Tata Nexon EV', 29, 'in_use', 22.2908, 73.3630, now() - INTERVAL '2 minutes'),
  ('EV-018', 'Tata Tigor EV', 95, 'available', 22.2850, 73.3660, now() - INTERVAL '11 minutes'),
  ('EV-019', 'MG ZS EV', 82, 'available', 22.2875, 73.3595, now() - INTERVAL '14 minutes'),
  ('EV-020', 'Ather 450X', 42, 'offline', 22.2912, 73.3688, now() - INTERVAL '4 hours')
ON CONFLICT (vehicle_id) DO NOTHING;
