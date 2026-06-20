import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_helper.dart';

class SyncManager {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  // IP of the C++ Core API Gateway. 
  // For MVP, simulating localhost or an Edge Node IP (192.168.x.x)
  final String _coreGatewayUrl = 'http://127.0.0.1:8080/api/v1';

  Future<void> syncAll() async {
    await syncVoterLogs();
    await syncCitations();
    // Additional sync tasks could include pulling CRLs and Public Keys.
  }

  Future<void> syncVoterLogs() async {
    try {
      final logs = await _dbHelper.getUnsyncedVoterLogs();
      if (logs.isEmpty) return;

      final response = await http.post(
        Uri.parse('$_coreGatewayUrl/ecz/sync_votes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'votes': logs}),
      );

      if (response.statusCode == 200) {
        for (var log in logs) {
          await _dbHelper.markAsSynced('voter_logs', log['id']);
        }
        print('Successfully synced ${logs.length} voter logs.');
      } else {
        print('Failed to sync voter logs: ${response.body}');
      }
    } catch (e) {
      print('Network offline. Voter sync deferred. Error: $e');
    }
  }

  Future<void> syncCitations() async {
    try {
      final citations = await _dbHelper.getUnsyncedCitations();
      if (citations.isEmpty) return;

      // Assuming there's a citation sync endpoint on the C++ Core
      final response = await http.post(
        Uri.parse('$_coreGatewayUrl/enforcement/sync_citations'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'citations': citations}),
      );

      if (response.statusCode == 200) {
        for (var citation in citations) {
          await _dbHelper.markAsSynced('citations', citation['id']);
        }
        print('Successfully synced ${citations.length} citations.');
      } else {
        print('Failed to sync citations: ${response.body}');
      }
    } catch (e) {
      print('Network offline. Citation sync deferred. Error: $e');
    }
  }
}
