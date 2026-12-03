class FleetVehicle {
  FleetVehicle({required this.id,required this.number,required this.route,required this.odometer,this.status='Active'});
  final String id,number,route,status; final int odometer;
  Map<String,dynamic> toJson()=>{'id':id,'number':number,'route':route,'odometer':odometer,'status':status};
  factory FleetVehicle.fromJson(Map<String,dynamic> j)=>FleetVehicle(id:j['id'],number:j['number'],route:j['route'],odometer:j['odometer'],status:j['status']??'Active');
}
class TripRecord {
  TripRecord({required this.id,required this.vehicle,required this.route,required this.distance,required this.fares,required this.fuelLitres,required this.fuelCost,required this.fees,required this.margin,required this.payment,required this.status,required this.createdAt});
  final String id,vehicle,route,payment,status,createdAt; final double distance,fares,fuelLitres,fuelCost,fees,margin;
  Map<String,dynamic> toJson()=>{'id':id,'vehicle':vehicle,'route':route,'distance':distance,'fares':fares,'fuelLitres':fuelLitres,'fuelCost':fuelCost,'fees':fees,'margin':margin,'payment':payment,'status':status,'createdAt':createdAt};
  factory TripRecord.fromJson(Map<String,dynamic> j)=>TripRecord(id:j['id'],vehicle:j['vehicle'],route:j['route'],distance:(j['distance'] as num).toDouble(),fares:(j['fares'] as num).toDouble(),fuelLitres:(j['fuelLitres'] as num).toDouble(),fuelCost:(j['fuelCost'] as num).toDouble(),fees:(j['fees'] as num).toDouble(),margin:(j['margin'] as num).toDouble(),payment:j['payment'],status:j['status'],createdAt:j['createdAt']);
}
class Settlement {
  Settlement({required this.id,required this.crew,required this.role,required this.target,required this.remitted,required this.date});
  final String id,crew,role,date; final double target,remitted;
  double get balance=>(target-remitted).clamp(0.0,double.infinity).toDouble();
  String get status=>remitted>=target?'Settled':remitted>0?'Partial':'Pending';
  Map<String,dynamic> toJson()=>{'id':id,'crew':crew,'role':role,'target':target,'remitted':remitted,'date':date};
  factory Settlement.fromJson(Map<String,dynamic> j)=>Settlement(id:j['id'],crew:j['crew'],role:j['role'],target:(j['target'] as num).toDouble(),remitted:(j['remitted'] as num).toDouble(),date:j['date']);
}
