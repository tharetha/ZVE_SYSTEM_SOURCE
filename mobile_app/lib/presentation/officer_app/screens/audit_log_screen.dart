import 'package:flutter/material.dart';

class OfficerAuditHistoryScreen extends StatelessWidget {
  final String officerMan;

  const OfficerAuditHistoryScreen({super.key, required this.officerMan});

  @override
  Widget build(BuildContext context) {
    // Mock citation logs issued by this officer
    final List<Map<String, dynamic>> logs = [
      {
        'id': '1',
        'citizen_nrc': '112233/11/1',
        'offense_id': 'TS001',
        'amount': 300.0,
        'plate': 'ALR 2948',
        'timestamp': '2026-06-04 13:05:44',
      },
      {
        'id': '2',
        'citizen_nrc': '112233/11/1',
        'offense_id': 'TS002',
        'amount': 150.0,
        'plate': 'ALR 2948',
        'timestamp': '2026-05-24 10:11:04',
      }
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Citation History', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CITATIONS ISSUED BY $officerMan',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final item = logs[index];
                  return Container(
                    margin: const EdgeInsets.bottom: 12,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151D30),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF1E2C4C)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.between,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NRC: ${item['citizen_nrc']}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Plate: ${item['plate']} • Code: ${item['offense_id']}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['timestamp'],
                              style: TextStyle(fontSize: 9, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                        Text(
                          'ZMW ${item['amount']}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0EA5E9), fontSize: 14),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
