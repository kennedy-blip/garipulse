import 'dart:math' as math;
enum PassengerTier { light, normal, full, overloaded }
enum RoadCondition { clear, moderate, heavy, rough }
class FuelEstimate {
  const FuelEstimate({required this.litres,required this.cost,required this.fareGross,required this.fees,required this.netMargin,required this.status});
  final double litres,cost,fareGross,fees,netMargin;
  final String status;
}
class FuelEngine {
  static const baseLitresPer100Km={'14-Seater':12.5,'25-Seater Midi':17.0,'33-Seater Midi':20.0,'44-Seater Shuttle':25.0};
  static const loadFactors={PassengerTier.light:.90,PassengerTier.normal:1.0,PassengerTier.full:1.12,PassengerTier.overloaded:1.22};
  static const roadFactors={RoadCondition.clear:1.0,RoadCondition.moderate:1.12,RoadCondition.heavy:1.28,RoadCondition.rough:1.38};
  static FuelEstimate estimate({required String vehicle,required double distanceKm,required PassengerTier load,required RoadCondition road,required double fuelPrice,required int passengers,required double farePerPassenger,required double stageFees}) {
    final km=math.max(0.0,distanceKm).toDouble();
    final litres=(km*(baseLitresPer100Km[vehicle]??17)/100*loadFactors[load]!*roadFactors[road]!).toDouble();
    final cost=(litres*math.max(0.0,fuelPrice)).toDouble();
    final gross=(math.max(0,passengers)*math.max(0.0,farePerPassenger)).toDouble();
    final fees=math.max(0.0,stageFees).toDouble();
    return FuelEstimate(litres:litres,cost:cost,fareGross:gross,fees:fees,netMargin:gross-cost-fees,status:road==RoadCondition.heavy?'Delayed':(load==PassengerTier.overloaded?'Fuel Drift':'On Schedule'));
  }
}
