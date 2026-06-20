import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../sync_manager.dart';
import 'scanner_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final SyncManager _syncManager = SyncManager();
  
  int _pendingCitations = 0;
  int _pendingVoterLogs = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final citations = await _dbHelper.getUnsyncedCitations();
    final logs = await _dbHelper.getUnsyncedVoterLogs();
    setState(() {
      _pendingCitations = citations.length;
      _pendingVoterLogs = logs.length;
    });
  }

  Future<void> _triggerSync() async {
    setState(() => _isSyncing = true);
    await _syncManager.syncAll();
    await _loadStats();
    setState(() => _isSyncing = false);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offline data synced to ZVE Core!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        title: const Text('ZVE Edge Node - Offline Dashboard'),
        backgroundColor: const Color(0xFF151D30),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'System Status: OFFLINE MODE READY',
              style: TextStyle(color: Color(0xFF10B981), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                _buildStatCard('Pending Citations', _pendingCitations.toString(), Icons.gavel, Colors.orange),
                const SizedBox(width: 24),
                _buildStatCard('Pending Voter Logs', _pendingVoterLogs.toString(), Icons.how_to_vote, Colors.blue),
              ],
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('SCAN CITIZEN VAULT QR', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ScannerScreen()),
                    ).then((_) => _loadStats());
                  },
                ),
                const SizedBox(width: 24),
                ElevatedButton.icon(
                  icon: _isSyncing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.sync),
                  label: const Text('FORCE SYNC TO CORE', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  ),
                  onPressed: _isSyncing ? null : _triggerSync,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF151D30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
