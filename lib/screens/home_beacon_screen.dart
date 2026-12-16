import 'dart:async';
import 'package:flutter/material.dart';
import '../services/home_beacon_service.dart';

class HomeBeaconScreen extends StatefulWidget {
  const HomeBeaconScreen({super.key});
  @override
  State<HomeBeaconScreen> createState() => _HomeBeaconScreenState();
}

class _HomeBeaconScreenState extends State<HomeBeaconScreen> {
  HomeBeaconConfig? config;
  List<HomeBeaconAnnouncement> announcements = [];
  bool loading = true, sending = false;
  String? error;
  final name = TextEditingController();
  final message = TextEditingController();
  String category = 'idea';
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    _refresh();
    refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) { if (mounted) _refresh(); });
  }
  @override
  void dispose() { refreshTimer?.cancel(); name.dispose(); message.dispose(); super.dispose(); }

  Future<void> _refresh() async {
    setState(() { loading = true; error = null; });
    try {
      final values = await Future.wait([HomeBeaconService.config(), HomeBeaconService.feed()]);
      if (!mounted) return;
      setState(() { config = values[0] as HomeBeaconConfig; announcements = values[1] as List<HomeBeaconAnnouncement>; loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = e.toString().replaceFirst('Exception: ', ''); loading = false; });
    }
  }

  Future<void> _send() async {
    if (name.text.trim().isEmpty || message.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name and feedback message.')));
      return;
    }
    if (name.text.trim().length > 80 || message.text.trim().length > 1200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name limit: 80 characters. Message limit: 1,200 characters.')));
      return;
    }
    setState(() => sending = true);
    try {
      final accepted = await HomeBeaconService.submitFeedback(category: category, message: message.text.trim(), senderName: name.text.trim());
      if (!mounted) return;
      setState(() => sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(accepted ? 'Feedback sent. Thank you.' : 'Feedback was not accepted. Please try again later.')));
      if (accepted) message.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not send feedback: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = config;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(padding: const EdgeInsets.all(18), children: [
        Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('HOME BEACON', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          Text('Announcements, service notices and feedback'),
        ])), IconButton(onPressed: loading ? null : _refresh, icon: const Icon(Icons.refresh))]),
        const SizedBox(height: 12),
        if (loading) const LinearProgressIndicator(),
        if (error != null) Card(child: ListTile(leading: const Icon(Icons.cloud_off), title: const Text('Home Beacon unavailable'), subtitle: Text(error!), trailing: TextButton(onPressed: _refresh, child: const Text('Retry')))),
        if (!loading && error == null && c != null && c.maintenanceMode)
          Card(color: Colors.orange.withValues(alpha: .12), child: ListTile(leading: const Icon(Icons.build_circle_outlined, color: Colors.orange), title: const Text('Maintenance notice'), subtitle: Text(c.maintenanceMessage.isEmpty ? 'This service is currently under maintenance.' : c.maintenanceMessage))),
        const SizedBox(height: 8),
        const Text('ANNOUNCEMENTS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 8),
        if (!loading && error == null && announcements.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('No active announcements right now.'))),
        ...announcements.map((a) => Card(child: ListTile(
          leading: Icon(a.kind.toLowerCase().contains('warning') ? Icons.warning_amber : a.kind.toLowerCase().contains('success') ? Icons.check_circle_outline : Icons.campaign_outlined),
          title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(a.message)),
        ))),
        if (c?.feedbackEnabled == true) ...[
          const SizedBox(height: 18),
          const Text('SEND FEEDBACK', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            TextField(controller: name, maxLength: 80, decoration: const InputDecoration(labelText: 'Your name / team')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(initialValue: category, decoration: const InputDecoration(labelText: 'Category'), items: const [
              DropdownMenuItem(value: 'idea', child: Text('Idea')),
              DropdownMenuItem(value: 'issue', child: Text('Issue')),
              DropdownMenuItem(value: 'other', child: Text('Other')),
            ], onChanged: (v) => setState(() => category = v ?? 'idea')),
            const SizedBox(height: 8),
            TextField(controller: message, minLines: 3, maxLines: 6, maxLength: 1200, decoration: const InputDecoration(labelText: 'Feedback message', alignLabelWithHint: true)),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: sending ? null : _send, icon: sending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send), label: Text(sending ? 'Sending…' : 'Send feedback'))),
          ]))),
        ] else if (c != null) const Card(child: ListTile(leading: Icon(Icons.feedback_outlined), title: Text('Feedback is currently disabled by the workspace owner.'))),
        const SizedBox(height: 28),
        Text('Project: ${HomeBeaconService.projectId}', style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
