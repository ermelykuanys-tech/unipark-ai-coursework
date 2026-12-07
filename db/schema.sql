-- ============================================================================
-- Деректер қорының құрылымы (PostgreSQL) - 3NF
-- Тақырып: Қызметкерлердің кестесін ескере отырып, университеттің тұрақ
--          орындарын жоспарлаудың интеллектуалды жүйесі (UniPark AI)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Пайдаланушылар кестесі
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role VARCHAR(30) NOT NULL CHECK (role IN ('STAFF', 'GUARD', 'ADMIN')),
    department VARCHAR(100),
    priority_score DECIMAL(4,2) DEFAULT 1.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Көлік құралдары кестесі
CREATE TABLE vehicles (
    vehicle_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    plate_number VARCHAR(15) UNIQUE NOT NULL,
    car_model VARCHAR(80) NOT NULL,
    is_electric BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE
);

-- 3. Қызметкерлердің сабақ/жұмыс кестесі
CREATE TABLE schedule_slots (
    slot_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    day_of_week INT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    building_code VARCHAR(20) NOT NULL,
    semester VARCHAR(20) NOT NULL,
    CHECK (end_time > start_time)
);

-- 4. Тұрақ аймақтары
CREATE TABLE parking_zones (
    zone_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    zone_name VARCHAR(50) NOT NULL,
    near_building VARCHAR(20) NOT NULL,
    total_capacity INT NOT NULL CHECK (total_capacity > 0),
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6)
);

-- 5. Нақты тұрақ орындары
CREATE TABLE parking_spots (
    spot_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    zone_id UUID NOT NULL REFERENCES parking_zones(zone_id) ON DELETE CASCADE,
    spot_number VARCHAR(10) NOT NULL,
    spot_type VARCHAR(20) NOT NULL CHECK (spot_type IN ('STANDARD', 'EV_CHARGER', 'DISABLED', 'VIP')),
    is_operational BOOLEAN DEFAULT TRUE,
    UNIQUE(zone_id, spot_number)
);

-- 6. Тұрақ брондау кестесі
CREATE TABLE bookings (
    booking_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id),
    spot_id UUID NOT NULL REFERENCES parking_spots(spot_id),
    vehicle_id UUID NOT NULL REFERENCES vehicles(vehicle_id),
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    qr_token VARCHAR(255) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('PENDING', 'CONFIRMED', 'ACTIVE', 'COMPLETED', 'CANCELLED', 'AUTO_REASSIGNED')),
    CHECK (end_time > start_time)
);

-- 7. Күту тізімі (Waitlist)
CREATE TABLE waitlist_entries (
    waitlist_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id),
    preferred_building VARCHAR(20) NOT NULL,
    requested_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    calculated_rank INT NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('WAITING', 'ASSIGNED', 'EXPIRED'))
);

-- 8. КПП кіру/шығу журналдары
CREATE TABLE access_logs (
    log_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES bookings(booking_id),
    guard_id UUID REFERENCES users(user_id),
    entry_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    exit_time TIMESTAMP,
    gate_name VARCHAR(30) NOT NULL
);

-- ============================================================================
-- ТЕСТТІК ДЕРЕКТЕР (Әр кестеге 5-6 жазба)
-- ============================================================================

INSERT INTO users (user_id, full_name, email, phone, role, department, priority_score) VALUES
('11111111-1111-1111-1111-111111111101', 'Ахметов Ерлан Болатұлы', 'e.akhmetov@aues.kz', '+77011112233', 'STAFF', 'Ақпараттық технологиялар', 4.80),
('11111111-1111-1111-1111-111111111102', 'Сүлейменова Айгүл Нұрланқызы', 'a.suleimenova@aues.kz', '+77022223344', 'STAFF', 'Энергетика', 3.50),
('11111111-1111-1111-1111-111111111103', 'Қасымов Дәурен Маратұлы', 'd.kasymov@aues.kz', '+77053334455', 'STAFF', 'Телекоммуникация', 4.20),
('11111111-1111-1111-1111-111111111104', 'Нұрғалиева Мәдина Серікқызы', 'm.nurgalieva@aues.kz', '+77074445566', 'STAFF', 'Математика', 3.90),
('11111111-1111-1111-1111-111111111105', 'Омаров Серік Талғатұлы', 's.omarov@aues.kz', '+77085556677', 'GUARD', 'Күзет қызметі', 1.00),
('11111111-1111-1111-1111-111111111106', 'Төлегенов Арман Берікұлы', 'a.tolegenov@aues.kz', '+77006667788', 'ADMIN', 'Әкімшілік', 5.00);

INSERT INTO vehicles (vehicle_id, user_id, plate_number, car_model, is_electric, is_active) VALUES
('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111101', '123ABC02', 'Toyota Camry 70', FALSE, TRUE),
('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111102', '456XYZ02', 'Hyundai Tucson', FALSE, TRUE),
('22222222-2222-2222-2222-222222222203', '11111111-1111-1111-1111-111111111103', '789EVV02', 'Zeekr 001', TRUE, TRUE),
('22222222-2222-2222-2222-222222222204', '11111111-1111-1111-1111-111111111104', '321KZT02', 'Kia K5', FALSE, TRUE),
('22222222-2222-2222-2222-222222222205', '11111111-1111-1111-1111-111111111106', '001ADM02', 'Lexus RX350', FALSE, TRUE);

INSERT INTO schedule_slots (user_id, day_of_week, start_time, end_time, building_code, semester) VALUES
('11111111-1111-1111-1111-111111111101', 1, '08:30', '12:30', 'A-корпус', '2026-FALL'),
('11111111-1111-1111-1111-111111111102', 1, '09:00', '14:00', 'Б-корпус', '2026-FALL'),
('11111111-1111-1111-1111-111111111103', 1, '10:00', '15:00', 'А-корпус', '2026-FALL'),
('11111111-1111-1111-1111-111111111104', 1, '08:30', '11:30', 'В-корпус', '2026-FALL'),
('11111111-1111-1111-1111-111111111101', 2, '11:00', '16:00', 'Б-корпус', '2026-FALL');

INSERT INTO parking_zones (zone_id, zone_name, near_building, total_capacity, latitude, longitude) VALUES
('33333333-3333-3333-3333-333333333301', 'P1 - Бас ғимарат', 'А-корпус', 40, 43.238949, 76.889709),
('33333333-3333-3333-3333-333333333302', 'P2 - Оқу корпусы Б', 'Б-корпус', 35, 43.239200, 76.890500),
('33333333-3333-3333-3333-333333333303', 'P3 - Зертханалық аймақ', 'В-корпус', 25, 43.238500, 76.891200),
('33333333-3333-3333-3333-333333333304', 'P4 - Эко/EV аймағы', 'А-корпус', 10, 43.238800, 76.889900),
('33333333-3333-3333-3333-333333333305', 'P5 - Қонақтар тұрағы', 'КПП-1', 15, 43.238100, 76.889100);

INSERT INTO parking_spots (spot_id, zone_id, spot_number, spot_type, is_operational) VALUES
('44444444-4444-4444-4444-444444444401', '33333333-3333-3333-3333-333333333301', 'A-01', 'STANDARD', TRUE),
('44444444-4444-4444-4444-444444444402', '33333333-3333-3333-3333-333333333301', 'A-02', 'DISABLED', TRUE),
('44444444-4444-4444-4444-444444444403', '33333333-3333-3333-3333-333333333302', 'B-01', 'STANDARD', TRUE),
('44444444-4444-4444-4444-444444444404', '33333333-3333-3333-3333-333333333304', 'EV-01', 'EV_CHARGER', TRUE),
('44444444-4444-4444-4444-444444444405', '33333333-3333-3333-3333-333333333303', 'V-01', 'STANDARD', TRUE);

INSERT INTO bookings (booking_id, user_id, spot_id, vehicle_id, booking_date, start_time, end_time, qr_token, status) VALUES
('55555555-5555-5555-5555-555555555501', '11111111-1111-1111-1111-111111111101', '44444444-4444-4444-4444-444444444401', '22222222-2222-2222-2222-222222222201', '2026-12-07', '08:15', '12:45', 'QR-UNIPARK-2026-001', 'ACTIVE'),
('55555555-5555-5555-5555-555555555502', '11111111-1111-1111-1111-111111111102', '44444444-4444-4444-4444-444444444403', '22222222-2222-2222-2222-222222222202', '2026-12-07', '08:45', '14:15', 'QR-UNIPARK-2026-002', 'CONFIRMED'),
('55555555-5555-5555-5555-555555555503', '11111111-1111-1111-1111-111111111103', '44444444-4444-4444-4444-444444444404', '22222222-2222-2222-2222-222222222203', '2026-12-07', '09:45', '15:15', 'QR-UNIPARK-2026-003', 'CONFIRMED'),
('55555555-5555-5555-5555-555555555504', '11111111-1111-1111-1111-111111111104', '44444444-4444-4444-4444-444444444405', '22222222-2222-2222-2222-222222222204', '2026-12-07', '08:15', '11:45', 'QR-UNIPARK-2026-004', 'COMPLETED'),
('55555555-5555-5555-5555-555555555505', '11111111-1111-1111-1111-111111111101', '44444444-4444-4444-4444-444444444403', '22222222-2222-2222-2222-222222222201', '2026-12-08', '10:45', '16:15', 'QR-UNIPARK-2026-005', 'PENDING');

INSERT INTO waitlist_entries (user_id, preferred_building, requested_date, start_time, end_time, calculated_rank, status) VALUES
('11111111-1111-1111-1111-111111111104', 'А-корпус', '2026-12-08', '08:30', '12:30', 1, 'WAITING'),
('11111111-1111-1111-1111-111111111102', 'А-корпус', '2026-12-08', '09:00', '13:00', 2, 'WAITING'),
('11111111-1111-1111-1111-111111111103', 'Б-корпус', '2026-12-08', '10:00', '14:00', 1, 'ASSIGNED'),
('11111111-1111-1111-1111-111111111101', 'В-корпус', '2026-12-09', '08:30', '11:30', 1, 'WAITING'),
('11111111-1111-1111-1111-111111111104', 'Б-корпус', '2026-12-09', '12:00', '16:00', 3, 'EXPIRED');

INSERT INTO access_logs (booking_id, guard_id, entry_time, exit_time, gate_name) VALUES
('55555555-5555-5555-5555-555555555501', '11111111-1111-1111-1111-111111111105', '2026-12-07 08:12:00', NULL, 'КПП-1 (Байтұрсынов)'),
('55555555-5555-5555-5555-555555555504', '11111111-1111-1111-1111-111111111105', '2026-12-07 08:10:00', '2026-12-07 11:50:00', 'КПП-2 (Шевченко)'),
('55555555-5555-5555-5555-555555555502', '11111111-1111-1111-1111-111111111105', '2026-12-06 08:40:00', '2026-12-06 14:20:00', 'КПП-1 (Байтұрсынов)'),
('55555555-5555-5555-5555-555555555503', '11111111-1111-1111-1111-111111111105', '2026-12-06 09:42:00', '2026-12-06 15:18:00', 'КПП-1 (Байтұрсынов)'),
('55555555-5555-5555-5555-555555555501', '11111111-1111-1111-1111-111111111105', '2026-12-05 08:14:00', '2026-12-05 12:40:00', 'КПП-1 (Байтұрсынов)');
