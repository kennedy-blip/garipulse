import 'package:flutter_test/flutter_test.dart';
import 'package:garipulse/fleet/fuel_engine.dart';

void main() {
  test('fuel estimate includes road and passenger load factors', () {
    final estimate = FuelEngine.estimate(
      vehicle: '14-Seater',
      distanceKm: 100,
      load: PassengerTier.full,
      road: RoadCondition.moderate,
      fuelPrice: 190,
      passengers: 14,
      farePerPassenger: 100,
      stageFees: 250,
    );
    expect(estimate.litres, closeTo(15.68, 0.001));
    expect(estimate.fareGross, 1400);
    expect(estimate.cost, closeTo(2979.2, 0.01));
    expect(estimate.netMargin, closeTo(-1829.2, 0.01));
  });

  test('zero distance produces zero fuel consumption', () {
    final estimate = FuelEngine.estimate(
      vehicle: '44-Seater Shuttle',
      distanceKm: 0,
      load: PassengerTier.normal,
      road: RoadCondition.clear,
      fuelPrice: 190,
      passengers: 0,
      farePerPassenger: 100,
      stageFees: 0,
    );
    expect(estimate.litres, 0);
    expect(estimate.cost, 0);
  });
}
