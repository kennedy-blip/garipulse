import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeBeaconConfig {
  const HomeBeaconConfig({required this.maintenanceMode, required this.maintenanceMessage, required this.feedbackEnabled, required this.discoverableCount});
  final bool maintenanceMode;
  final String maintenanceMessage;
  final bool feedbackEnabled;
  final int discoverableCount;
  factory HomeBeaconConfig.fromJson(Map<String, dynamic> json) => HomeBeaconConfig(
    maintenanceMode: json['maintenance_mode'] == true,
    maintenanceMessage: (json['maintenance_message'] ?? '').toString(),
    feedbackEnabled: json['feedback_enabled'] == true,
    discoverableCount: (json['discoverable_count'] as num?)?.toInt() ?? 0,
  );
}

class HomeBeaconAnnouncement {
  const HomeBeaconAnnouncement({required this.id, required this.title, required this.message, required this.kind, this.startsAt, this.endsAt});
  final String id, title, message, kind;
  final String? startsAt, endsAt;
  factory HomeBeaconAnnouncement.fromJson(Map<String, dynamic> json) => HomeBeaconAnnouncement(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? 'Announcement').toString(),
    message: (json['message'] ?? '').toString(),
    kind: (json['kind'] ?? 'info').toString(),
    startsAt: json['starts_at']?.toString(),
    endsAt: json['ends_at']?.toString(),
  );
}

class HomeBeaconService {
  static const projectId = '0551a68a-6441-4b75-9ac6-5e77c12504f7';
  static const supabaseUrl = 'https://suaukmetnxjciwmejofj.supabase.co';
  static const publishableKey = 'sb_publishable_nHxMdQ3LWqSOVOjxZHDWhQ_T8f0uZO-';

  static Future<dynamic> _rpc(String name, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/$name'),
      headers: {'apikey': publishableKey, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 18));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Home Beacon request failed (${response.statusCode}).');
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }

  static Future<List<HomeBeaconAnnouncement>> feed() async {
    final result = await _rpc('home_beacon_public_feed', {'p_project_id': projectId});
    if (result is! List) return [];
    return result.whereType<Map>().map((x) => HomeBeaconAnnouncement.fromJson(Map<String, dynamic>.from(x))).toList();
  }

  static Future<HomeBeaconConfig> config() async {
    final result = await _rpc('home_beacon_public_config', {'p_project_id': projectId});
    if (result is List && result.isNotEmpty && result.first is Map) {
      return HomeBeaconConfig.fromJson(Map<String, dynamic>.from(result.first as Map));
    }
    if (result is Map) return HomeBeaconConfig.fromJson(Map<String, dynamic>.from(result));
    throw Exception('Home Beacon returned an unexpected settings response.');
  }

  static Future<bool> submitFeedback({required String category, required String message, required String senderName}) async {
    final result = await _rpc('home_beacon_submit_feedback', {
      'p_project_id': projectId,
      'p_category': category,
      'p_message': message,
      'p_sender_name': senderName,
      'p_website': '',
    });
    return result == true;
  }
}
