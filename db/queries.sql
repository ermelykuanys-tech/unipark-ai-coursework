-- ============================================================================
-- НЕГІЗГІ SQL СҰРАУЛАР (queries.sql)
-- ============================================================================

-- 1. Нақты уақыт аралығында белгілі бір корпус жанындағы бос тұрақ орындарын табу
SELECT pz.zone_name, pz.near_building, ps.spot_number, ps.spot_type
FROM parking_spots ps
JOIN parking_zones pz ON ps.zone_id = pz.zone_id
WHERE pz.near_building = 'А-корпус'
  AND ps.is_operational = TRUE
  AND ps.spot_id NOT IN (
      SELECT spot_id FROM bookings
      WHERE booking_date = '2026-12-07'
        AND status IN ('CONFIRMED', 'ACTIVE')
        AND (start_time < '12:00' AND end_time > '09:00')
  );

-- 2. Қызметкердің ертеңгі сабақ кестесі бойынша оңтайлы тұрақ аймағын ұсыну
SELECT u.full_name, s.building_code, s.start_time, s.end_time, pz.zone_name
FROM users u
JOIN schedule_slots s ON u.user_id = s.user_id
JOIN parking_zones pz ON s.building_code = pz.near_building
WHERE u.user_id = '11111111-1111-1111-1111-111111111101'
  AND s.day_of_week = 1;

-- 3. КПП күзетшісіне арналған: Көлік нөмірі бойынша белсенді рұқсатты тексеру
SELECT u.full_name, v.plate_number, v.car_model, pz.zone_name, ps.spot_number, b.start_time, b.end_time, b.status
FROM bookings b
JOIN users u ON b.user_id = u.user_id
JOIN vehicles v ON b.vehicle_id = v.vehicle_id
JOIN parking_spots ps ON b.spot_id = ps.spot_id
JOIN parking_zones pz ON ps.zone_id = pz.zone_id
WHERE v.plate_number = '123ABC02'
  AND b.booking_date = CURRENT_DATE
  AND b.status IN ('CONFIRMED', 'ACTIVE');

-- 4. "Қиын жер": Сабағы болмай қалған қызметкердің бронын тауып, күту тізіміндегі ең жоғары басымдықты үміткерді анықтау
SELECT w.waitlist_id, u.full_name, u.priority_score, w.preferred_building, w.start_time, w.end_time
FROM waitlist_entries w
JOIN users u ON w.user_id = u.user_id
WHERE w.preferred_building = 'А-корпус'
  AND w.requested_date = '2026-12-08'
  AND w.status = 'WAITING'
ORDER BY u.priority_score DESC, w.calculated_rank ASC
LIMIT 1;

-- 5. Әкімшіге арналған аналитика: Тұрақ аймақтары бойынша жүктеме статистикасы
SELECT pz.zone_name,
       pz.near_building,
       COUNT(b.booking_id) AS total_bookings,
       ROUND(AVG(EXTRACT(EPOCH FROM (b.end_time - b.start_time))/3600), 2) AS avg_hours
FROM parking_zones pz
LEFT JOIN parking_spots ps ON pz.zone_id = ps.zone_id
LEFT JOIN bookings b ON ps.spot_id = b.spot_id
GROUP BY pz.zone_id, pz.zone_name, pz.near_building
ORDER BY total_bookings DESC;
