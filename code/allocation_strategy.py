from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import List, Optional

@dataclass
class ScheduleSlot:
    building_code: str
    start_time: str
    end_time: str

@dataclass
class StaffMember:
    user_id: str
    full_name: str
    priority_score: float
    is_ev: bool

@dataclass
class ParkingSpot:
    spot_id: str
    zone_building: str
    spot_number: str
    spot_type: str
    is_available: bool = True

# --- STRATEGY ЖОБАЛАУ ҮЛГІСІ (Тұрақ орнын интеллектуалды бөлу) ---
class AllocationStrategy(ABC):
    @abstractmethod
    def allocate(self, staff: StaffMember, schedule: ScheduleSlot, spots: List[ParkingSpot]) -> Optional[ParkingSpot]:
        pass

class ScheduleProximityStrategy(AllocationStrategy):
    """Қызметкердің сабақ өтетін корпусына ең жақын орынды таңдау стратегиясы"""
    def allocate(self, staff: StaffMember, schedule: ScheduleSlot, spots: List[ParkingSpot]) -> Optional[ParkingSpot]:
        # 1. Егер электромобиль болса, алдымен EV орын іздеу
        if staff.is_ev:
            for spot in spots:
                if spot.is_available and spot.zone_building == schedule.building_code and spot.spot_type == 'EV_CHARGER':
                    return spot
        # 2. Сабақ өтетін корпус жанындағы бос орынды іздеу
        for spot in spots:
            if spot.is_available and spot.zone_building == schedule.building_code:
                return spot
        # 3. Балама кез келген бос орынды ұсыну
        for spot in spots:
            if spot.is_available:
                return spot
        return None

class SmartParkingAllocator:
    def __init__(self, strategy: AllocationStrategy):
        self._strategy = strategy

    def set_strategy(self, strategy: AllocationStrategy):
        self._strategy = strategy

    def assign_spot(self, staff: StaffMember, schedule: ScheduleSlot, spots: List[ParkingSpot]) -> Optional[ParkingSpot]:
        chosen = self._strategy.allocate(staff, schedule, spots)
        if chosen:
            chosen.is_available = False
        return chosen

# Тестілеу мысалы
if __name__ == "__main__":
    spots = [
        ParkingSpot("1", "Б-корпус", "B-01", "STANDARD"),
        ParkingSpot("2", "А-корпус", "A-05", "STANDARD"),
        ParkingSpot("3", "А-корпус", "EV-01", "EV_CHARGER"),
    ]
    teacher = StaffMember("u-101", "Ахметов Е.Б.", 4.8, is_ev=True)
    lesson = ScheduleSlot("А-корпус", "09:00", "12:00")

    allocator = SmartParkingAllocator(ScheduleProximityStrategy())
    spot = allocator.assign_spot(teacher, lesson, spots)
    print(f"Тағайындалған орын: {spot.spot_number} ({spot.zone_building})")
