-- Location: supabase/migrations/20250916104517_fleettracker_auth_and_fleet_management.sql
-- Schema Analysis: Fresh project - no existing schema
-- Integration Type: Complete new schema for fleet management with authentication
-- Dependencies: None - creating complete schema from scratch

-- 1. Types and Core Tables
CREATE TYPE public.user_role AS ENUM ('admin', 'dispatcher', 'driver', 'passenger');
CREATE TYPE public.driver_status AS ENUM ('offline', 'available', 'busy', 'break');
CREATE TYPE public.trip_status AS ENUM ('requested', 'accepted', 'in_progress', 'completed', 'cancelled');
CREATE TYPE public.vehicle_status AS ENUM ('active', 'maintenance', 'inactive');

-- Critical intermediary table for auth integration
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    phone TEXT,
    role public.user_role DEFAULT 'driver'::public.user_role,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Driver specific information
CREATE TABLE public.drivers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    license_number TEXT NOT NULL UNIQUE,
    license_expiry DATE,
    driver_status public.driver_status DEFAULT 'offline'::public.driver_status,
    current_latitude DECIMAL(10,8),
    current_longitude DECIMAL(11,8),
    last_location_update TIMESTAMPTZ,
    rating DECIMAL(3,2) DEFAULT 5.00,
    total_trips INTEGER DEFAULT 0,
    total_earnings DECIMAL(10,2) DEFAULT 0.00,
    vehicle_id UUID,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Vehicle management
CREATE TABLE public.vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    make TEXT NOT NULL,
    model TEXT NOT NULL,
    year INTEGER,
    license_plate TEXT NOT NULL UNIQUE,
    color TEXT,
    vehicle_status public.vehicle_status DEFAULT 'active'::public.vehicle_status,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Passenger specific information  
CREATE TABLE public.passengers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    emergency_contact TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Trip management
CREATE TABLE public.trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passenger_id UUID REFERENCES public.passengers(id) ON DELETE CASCADE,
    driver_id UUID REFERENCES public.drivers(id) ON DELETE SET NULL,
    pickup_address TEXT NOT NULL,
    pickup_latitude DECIMAL(10,8) NOT NULL,
    pickup_longitude DECIMAL(11,8) NOT NULL,
    destination_address TEXT NOT NULL,
    destination_latitude DECIMAL(10,8) NOT NULL,
    destination_longitude DECIMAL(11,8) NOT NULL,
    trip_status public.trip_status DEFAULT 'requested'::public.trip_status,
    fare DECIMAL(8,2),
    distance_km DECIMAL(8,2),
    duration_minutes INTEGER,
    requested_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    accepted_at TIMESTAMPTZ,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Location tracking history
CREATE TABLE public.location_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID REFERENCES public.drivers(id) ON DELETE CASCADE,
    trip_id UUID REFERENCES public.trips(id) ON DELETE SET NULL,
    latitude DECIMAL(10,8) NOT NULL,
    longitude DECIMAL(11,8) NOT NULL,
    accuracy DECIMAL(6,2),
    speed DECIMAL(6,2),
    timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Emergency alerts
CREATE TABLE public.emergency_alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID REFERENCES public.drivers(id) ON DELETE CASCADE,
    trip_id UUID REFERENCES public.trips(id) ON DELETE SET NULL,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    alert_message TEXT,
    is_resolved BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMPTZ
);

-- 2. Essential Indexes
CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_drivers_user_id ON public.drivers(user_id);
CREATE INDEX idx_drivers_status ON public.drivers(driver_status);
CREATE INDEX idx_drivers_location ON public.drivers(current_latitude, current_longitude);
CREATE INDEX idx_vehicles_license_plate ON public.vehicles(license_plate);
CREATE INDEX idx_passengers_user_id ON public.passengers(user_id);
CREATE INDEX idx_trips_passenger_id ON public.trips(passenger_id);
CREATE INDEX idx_trips_driver_id ON public.trips(driver_id);
CREATE INDEX idx_trips_status ON public.trips(trip_status);
CREATE INDEX idx_trips_requested_at ON public.trips(requested_at);
CREATE INDEX idx_location_history_driver_id ON public.location_history(driver_id);
CREATE INDEX idx_location_history_trip_id ON public.location_history(trip_id);
CREATE INDEX idx_location_history_timestamp ON public.location_history(timestamp);
CREATE INDEX idx_emergency_alerts_driver_id ON public.emergency_alerts(driver_id);
CREATE INDEX idx_emergency_alerts_resolved ON public.emergency_alerts(is_resolved);

-- Add foreign key constraint for vehicle
ALTER TABLE public.drivers ADD CONSTRAINT fk_drivers_vehicle_id 
FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;

-- 3. RLS Setup
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.drivers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passengers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.location_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emergency_alerts ENABLE ROW LEVEL SECURITY;

-- 4. RLS Policies - Using Schema-Aware Patterns

-- Pattern 1: Core user table (user_profiles) - Simple only, no functions
CREATE POLICY "users_manage_own_user_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Pattern 2: Simple user ownership for drivers
CREATE POLICY "users_manage_own_drivers"
ON public.drivers
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 4: Public read, private write for vehicles (admins manage, all can view)
CREATE POLICY "public_can_read_vehicles"
ON public.vehicles
FOR SELECT
TO public
USING (true);

CREATE POLICY "admins_manage_vehicles"
ON public.vehicles
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.user_profiles up
        WHERE up.id = auth.uid() AND up.role = 'admin'
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.user_profiles up
        WHERE up.id = auth.uid() AND up.role = 'admin'
    )
);

-- Pattern 2: Simple user ownership for passengers
CREATE POLICY "users_manage_own_passengers"
ON public.passengers
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Complex policy for trips - drivers and passengers can see their trips
CREATE POLICY "users_access_own_trips"
ON public.trips
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.passengers p
        WHERE p.id = trips.passenger_id AND p.user_id = auth.uid()
    )
    OR
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = trips.driver_id AND d.user_id = auth.uid()
    )
);

CREATE POLICY "passengers_create_trips"
ON public.trips
FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.passengers p
        WHERE p.id = trips.passenger_id AND p.user_id = auth.uid()
    )
);

CREATE POLICY "drivers_update_trips"
ON public.trips
FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = trips.driver_id AND d.user_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = trips.driver_id AND d.user_id = auth.uid()
    )
);

-- Pattern 2: Location history - drivers can manage their own
CREATE POLICY "drivers_manage_own_location_history"
ON public.location_history
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = location_history.driver_id AND d.user_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = location_history.driver_id AND d.user_id = auth.uid()
    )
);

-- Pattern 2: Emergency alerts - drivers can manage their own
CREATE POLICY "drivers_manage_own_emergency_alerts"
ON public.emergency_alerts
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = emergency_alerts.driver_id AND d.user_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.drivers d
        WHERE d.id = emergency_alerts.driver_id AND d.user_id = auth.uid()
    )
);

-- 5. Functions for automatic profile creation and updates
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_profiles (id, email, full_name, role)
    VALUES (
        NEW.id, 
        NEW.email, 
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        COALESCE(NEW.raw_user_meta_data->>'role', 'driver')::public.user_role
    );
    RETURN NEW;
END;
$$;

-- Updated timestamp trigger function
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- 6. Triggers for new user creation and timestamp updates
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE TRIGGER update_user_profiles_updated_at
  BEFORE UPDATE ON public.user_profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_drivers_updated_at
  BEFORE UPDATE ON public.drivers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_vehicles_updated_at
  BEFORE UPDATE ON public.vehicles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_passengers_updated_at
  BEFORE UPDATE ON public.passengers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_trips_updated_at
  BEFORE UPDATE ON public.trips
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

-- 7. Complete Mock Data with proper relationships
DO $$
DECLARE
    admin_user_id UUID := gen_random_uuid();
    driver_user_id UUID := gen_random_uuid();
    passenger_user_id UUID := gen_random_uuid();
    vehicle1_id UUID := gen_random_uuid();
    vehicle2_id UUID := gen_random_uuid();
    driver1_id UUID;
    driver2_id UUID;
    passenger1_id UUID;
    trip1_id UUID := gen_random_uuid();
    trip2_id UUID := gen_random_uuid();
/*
BEGIN
    -- Create auth users with required fields for FleetTracker demo
    INSERT INTO auth.users (
        id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
        created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
        is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
        recovery_token, recovery_sent_at, email_change_token_new, email_change,
        email_change_sent_at, email_change_token_current, email_change_confirm_status,
        reauthentication_token, reauthentication_sent_at, phone, phone_change,
        phone_change_token, phone_change_sent_at
    ) VALUES
        (admin_user_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'admin@fleettracker.com', crypt('admin123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Fleet Administrator", "role": "admin"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, '+15551234567', '', '', null),
        (driver_user_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'driver@fleettracker.com', crypt('driver123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Michael Rodriguez", "role": "driver"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, '+15551234567', '', '', null),
        (passenger_user_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'passenger@fleettracker.com', crypt('passenger123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Sarah Johnson", "role": "passenger"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, '+15559876543', '', '', null);
*/BEGIN
    -- Create vehicles
    INSERT INTO public.vehicles (id, make, model, year, license_plate, color, vehicle_status)
    VALUES
        (vehicle1_id, 'Toyota', 'Camry', 2022, 'FT-2024', 'Silver', 'active'::public.vehicle_status),
        (vehicle2_id, 'Honda', 'Civic', 2023, 'FT-2025', 'Blue', 'active'::public.vehicle_status);

    -- Get driver and passenger IDs after user_profiles are created by trigger
    SELECT d.id INTO driver1_id FROM public.drivers d 
    JOIN public.user_profiles up ON d.user_id = up.id 
    WHERE up.email = 'driver@fleettracker.com' LIMIT 1;

    -- If driver doesn't exist yet, create it
    IF driver1_id IS NULL THEN
        INSERT INTO public.drivers (user_id, license_number, license_expiry, driver_status, 
                                  current_latitude, current_longitude, last_location_update,
                                  rating, total_trips, total_earnings, vehicle_id)
        VALUES (driver_user_id, 'DL123456789', '2025-12-31', 'available'::public.driver_status,
                40.7128, -74.0060, now(), 4.8, 125, 2847.50, vehicle1_id)
        RETURNING id INTO driver1_id;
    END IF;

    SELECT p.id INTO passenger1_id FROM public.passengers p
    JOIN public.user_profiles up ON p.user_id = up.id
    WHERE up.email = 'passenger@fleettracker.com' LIMIT 1;

    -- If passenger doesn't exist yet, create it
    IF passenger1_id IS NULL THEN
        INSERT INTO public.passengers (user_id, emergency_contact)
        VALUES (passenger_user_id, '+15559876544')
        RETURNING id INTO passenger1_id;
    END IF;

    -- Create sample trips
    INSERT INTO public.trips (id, passenger_id, driver_id, pickup_address, pickup_latitude, pickup_longitude,
                             destination_address, destination_latitude, destination_longitude, trip_status,
                             fare, distance_km, duration_minutes, requested_at, accepted_at, started_at, completed_at)
    VALUES
        (trip1_id, passenger1_id, driver1_id, 
         'Downtown Mall, Metro City', 40.7589, -73.9851,
         'Airport Terminal 2, Metro City', 40.6892, -74.1745,
         'completed'::public.trip_status, 24.50, 18.5, 35,
         now() - interval '2 hours', now() - interval '1 hour 50 minutes',
         now() - interval '1 hour 45 minutes', now() - interval '1 hour 10 minutes'),
        (trip2_id, passenger1_id, driver1_id,
         'Central Station, Metro City', 40.7505, -73.9934,
         'Business District, Metro City', 40.7614, -73.9776,
         'completed'::public.trip_status, 18.75, 12.3, 22,
         now() - interval '4 hours', now() - interval '3 hours 50 minutes',
         now() - interval '3 hours 45 minutes', now() - interval '3 hours 23 minutes');

    -- Create location history for completed trips
    INSERT INTO public.location_history (driver_id, trip_id, latitude, longitude, accuracy, speed, timestamp)
    VALUES
        (driver1_id, trip1_id, 40.7589, -73.9851, 5.0, 0.0, now() - interval '1 hour 45 minutes'),
        (driver1_id, trip1_id, 40.7456, -74.0123, 4.8, 25.5, now() - interval '1 hour 35 minutes'),
        (driver1_id, trip1_id, 40.7123, -74.0956, 5.2, 45.2, now() - interval '1 hour 25 minutes'),
        (driver1_id, trip1_id, 40.6892, -74.1745, 4.9, 0.0, now() - interval '1 hour 10 minutes');

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error in mock data creation: %', SQLERRM;
END $$;

-- 8. Cleanup function for development
CREATE OR REPLACE FUNCTION public.cleanup_test_data()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    auth_user_ids_to_delete UUID[];
BEGIN
    -- Get auth user IDs to delete
    SELECT ARRAY_AGG(id) INTO auth_user_ids_to_delete
    FROM auth.users
    WHERE email LIKE '%@fleettracker.com';

    -- Delete in dependency order (children first)
    DELETE FROM public.location_history 
    WHERE driver_id IN (
        SELECT d.id FROM public.drivers d 
        WHERE d.user_id = ANY(auth_user_ids_to_delete)
    );
    
    DELETE FROM public.emergency_alerts 
    WHERE driver_id IN (
        SELECT d.id FROM public.drivers d 
        WHERE d.user_id = ANY(auth_user_ids_to_delete)
    );
    
    DELETE FROM public.trips 
    WHERE passenger_id IN (
        SELECT p.id FROM public.passengers p 
        WHERE p.user_id = ANY(auth_user_ids_to_delete)
    )
    OR driver_id IN (
        SELECT d.id FROM public.drivers d 
        WHERE d.user_id = ANY(auth_user_ids_to_delete)
    );
    
    DELETE FROM public.drivers WHERE user_id = ANY(auth_user_ids_to_delete);
    DELETE FROM public.passengers WHERE user_id = ANY(auth_user_ids_to_delete);
    DELETE FROM public.vehicles WHERE id IN (
        SELECT vehicle_id FROM public.drivers WHERE user_id = ANY(auth_user_ids_to_delete)
    );
    DELETE FROM public.user_profiles WHERE id = ANY(auth_user_ids_to_delete);

    -- Delete auth.users last (after all references are removed)
    DELETE FROM auth.users WHERE id = ANY(auth_user_ids_to_delete);

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key constraint prevents deletion: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Cleanup failed: %', SQLERRM;
END;
$$;