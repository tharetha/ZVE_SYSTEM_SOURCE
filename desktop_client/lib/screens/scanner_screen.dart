import 'package:flutter/material.dart';
import 'dart:convert';
import '../database_helper.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isProcessing = false;
  Map<String, dynamic>? _scannedResult;

  void _simulateScan() async {
    setState(() => _isProcessing = true);
    // Simulate reading a ZKP QR Code from a laptop webcam
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulated decrypted Verifiable Credential payload
    final simulatedQrData = {
      'type': 'VOTER_CARD',
      'citizen_id': 'VOT-999-123',
      'zkp_proof': 'ELIGIBLE_VOTER',
      'signature_valid': true // Cryptographically checked locally using prefetched keys
    };

    setState(() {
      _isProcessing = false;
      _scannedResult = simulatedQrData;
    });
  }

  void _recordAction() async {
    if (_scannedResult == null) return;
    
    if (_scannedResult!['type'] == 'VOTER_CARD') {
      await _dbHelper.insertVoterLog({
        'voter_id': _scannedResult!['citizen_id'],
        'timestamp': DateTime.now().toIso8601String(),
        'polling_station_id': 'PS-LUSAKA-01',
        'voter_signature': 'offline_sig_xyz',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voter Logged Successfully!')));
        Navigator.pop(context);
      }
    } else {
      await _dbHelper.insertCitation({
        'nrc_number': _scannedResult!['citizen_id'],
        'offense_id': 'TS001',
        'amount': 300.0,
        'timestamp': DateTime.now().toIso8601String(),
        'officer_id': 'MAN1001',
        'signature': 'offline_officer_sig_xyz',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Citation Issued Successfully!')));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(title: const Text('Edge Scanner'), backgroundColor: const Color(0xFF151D30)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_scannedResult == null) ...[
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF0EA5E9), width: 4),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: _isProcessing 
                  ? const Center(child: CircularProgressIndicator())
                  : const Center(child: Text('CAMERA FEED HERE', style: TextStyle(color: Colors.grey))),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.qr_code),
                label: const Text('SIMULATE QR SCAN'),
                onPressed: _isProcessing ? null : _simulateScan,
              ),
            ] else ...[
              const Icon(Icons.verified_user, color: Colors.green, size: 80),
              const SizedBox(height: 16),
              const Text('CRYPTOGRAPHIC SIGNATURE VALID', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                color: const Color(0xFF151D30),
                child: Text(
                  const JsonEncoder.withIndent('  ').convert(_scannedResult),
                  style: const TextStyle(color: Colors.white, fontFamily: 'Courier'),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16)),
                onPressed: _recordAction,
                child: Text(_scannedResult!['type'] == 'VOTER_CARD' ? 'MARK AS VOTED' : 'ISSUE CITATION'),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
