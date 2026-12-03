import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fleet_models.dart';
class LocalStore {
  static const _v='gp.vehicles',_t='gp.trips',_s='gp.settlements';
  Future<List<T>> _read<T>(String key,T Function(Map<String,dynamic>) parse) async {
    final raw=(await SharedPreferences.getInstance()).getString(key); if(raw==null)return [];
    try{return (jsonDecode(raw) as List).map((e)=>parse(Map<String,dynamic>.from(e))).toList();}catch(_){return [];}
  }
  Future<void> _write(String key,List<Map<String,dynamic>> values) async { await (await SharedPreferences.getInstance()).setString(key,jsonEncode(values)); }
  Future<List<FleetVehicle>> vehicles()=>_read(_v,FleetVehicle.fromJson);
  Future<List<TripRecord>> trips()=>_read(_t,TripRecord.fromJson);
  Future<List<Settlement>> settlements()=>_read(_s,Settlement.fromJson);
  Future<void> saveVehicles(List<FleetVehicle> x)=>_write(_v,x.map((e)=>e.toJson()).toList());
  Future<void> saveTrips(List<TripRecord> x)=>_write(_t,x.map((e)=>e.toJson()).toList());
  Future<void> saveSettlements(List<Settlement> x)=>_write(_s,x.map((e)=>e.toJson()).toList());
  Future<void> clearAll() async {final p=await SharedPreferences.getInstance();for(final k in [_v,_t,_s]){await p.remove(k);}}
}
