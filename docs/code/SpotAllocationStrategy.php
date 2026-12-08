<?php

interface SpotAllocationStrategy
{
    public function choose(array $freeSpots): ?array;
}

class NearestSpotStrategy implements SpotAllocationStrategy
{
    public function choose(array $freeSpots): ?array
    {
        usort($freeSpots, fn($a, $b) => $a['distance'] <=> $b['distance']);
        return $freeSpots[0] ?? null;
    }
}

class ElectricCarStrategy implements SpotAllocationStrategy
{
    public function choose(array $freeSpots): ?array
    {
        $ev = array_values(array_filter($freeSpots, fn($s) => $s['is_ev']));
        return $ev[0] ?? null;
    }
}

class BookingService
{
    public function __construct(private SpotAllocationStrategy $strategy) {}

    public function recommend(array $freeSpots): ?array
    {
        return $this->strategy->choose($freeSpots);
    }
}
