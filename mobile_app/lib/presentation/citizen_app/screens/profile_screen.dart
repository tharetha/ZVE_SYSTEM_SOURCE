import 'package:flutter/material.dart';

class CitizenProfileScreen extends StatelessWidget {
  const CitizenProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Privacy Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF1E2C4C),
                    child: Icon(Icons.person, size: 48, color: Color(0xFF0EA5E9)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Mwansa Chansa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'NRC: 112233/11/1',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'DATA CONTROLLER COMPLIANCE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            _ComplianceInfoRow(
              title: 'Data Controller',
              value: 'Smart Zambia Institute',
            ),
            _ComplianceInfoRow(
              title: 'Breach Alerts',
              value: 'Enabled (24h Commissioner notification)',
            ),
            _ComplianceInfoRow(
              title: 'Consent Scope',
              value: 'Traffic enforcement checks only',
            ),
            _ComplianceInfoRow(
              title: 'Local Storage Encryption',
              value: 'AES-256-GCM Secure Enclave',
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF151D30),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E2C4C)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield, color: Color(0xFF10B981), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Your Legal Rights',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pursuant to the Zambia Data Protection Act No. 3 of 2021, you retain rights of access, correction, and processing restriction. Biometric scans occur exclusively on local edge networks to preserve sovereignty.',
                    style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplianceInfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _ComplianceInfoRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFF1E2C4C), height: 1),
        ],
      ),
    );
  }
}
