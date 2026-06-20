import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';

class IdVaultScreen extends StatefulWidget {
  const IdVaultScreen({super.key});

  @override
  State<IdVaultScreen> createState() => _IdVaultScreenState();
}

class _IdVaultScreenState extends State<IdVaultScreen> {
  final _storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> _vaultIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVault();
  }

  Future<void> _loadVault() async {
    // In a real scenario, we load encrypted Verifiable Credentials from Keystore
    // Here we simulate loaded credentials
    setState(() {
      _vaultIds = [
        {
          'type': 'NRC',
          'title': 'National Registration Card',
          'number': '112233/11/1',
          'issuer': 'DNR',
          'color': const Color(0xFF0EA5E9),
          'icon': Icons.portrait,
          'status': 'Verified',
        },
        {
          'type': 'DL',
          'title': 'RTSA Driver License',
          'number': 'DL-8849-XYZ',
          'issuer': 'RTSA',
          'color': const Color(0xFFF59E0B),
          'icon': Icons.drive_eta,
          'status': 'Active',
        },
        {
          'type': 'VOTER',
          'title': 'ECZ Voter Card',
          'number': 'VOT-999-123',
          'issuer': 'ECZ',
          'color': const Color(0xFF10B981),
          'icon': Icons.how_to_vote,
          'status': 'Ready',
        }
      ];
      _isLoading = false;
    });
  }

  void _showZkpOptions(Map<String, dynamic> id) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151D30),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Generate Zero-Knowledge Proof',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Select what you want to prove without revealing your full ${id['type']}.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.cake, color: Color(0xFF0EA5E9)),
                title: const Text('Prove Age > 18', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Does not reveal your birthdate or NRC number', style: TextStyle(color: Colors.grey)),
                onTap: () => _showZkpQr(context, 'AGE_OVER_18', id),
              ),
              const Divider(color: Color(0xFF1E2C4C)),
              if (id['type'] == 'VOTER')
                ListTile(
                  leading: const Icon(Icons.how_to_vote, color: Color(0xFF10B981)),
                  title: const Text('Prove Voter Eligibility', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Verifies your status at polling station', style: TextStyle(color: Colors.grey)),
                  onTap: () => _showZkpQr(context, 'ELIGIBLE_VOTER', id),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showZkpQr(BuildContext context, String proofType, Map<String, dynamic> id) {
    Navigator.pop(context); // Close bottom sheet
    
    // Simulate a cryptographic ZKP payload
    final zkpPayload = jsonEncode({
      'proof_type': proofType,
      'issuer': id['issuer'],
      'timestamp': DateTime.now().toIso8601String(),
      'zkp_signature': '3a55e1b21b92a40e1f6e0b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b' // Hash representation
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151D30),
          title: Text(proofType == 'AGE_OVER_18' ? 'Age Proof' : 'Voter Proof', style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: QrImageView(
                  data: zkpPayload,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'This QR contains zero Personally Identifiable Information (PII). It only contains mathematical proof of your claim.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My ID Vault', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF0EA5E9)),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Capturing Selfie for Liveness...')),
              );
              // Simulating API call to C++ Gateway -> Python AI
              await Future.delayed(const Duration(seconds: 2));
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('AI Verified: Liveness Score 0.94. Issuing Verifiable Credential...'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
              
              await Future.delayed(const Duration(seconds: 1));
              
              if (mounted) {
                setState(() {
                  _vaultIds.add({
                    'type': 'PASSPORT',
                    'title': 'Zambian e-Passport',
                    'number': 'ZP-987654',
                    'issuer': 'DPI',
                    'color': const Color(0xFF8B5CF6), // Purple
                    'icon': Icons.book,
                    'status': 'Verified',
                  });
                });
              }
            },
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _vaultIds.length,
            itemBuilder: (context, index) {
              final id = _vaultIds[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      id['color'].withOpacity(0.8),
                      id['color'].withOpacity(0.4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: id['color'].withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showZkpOptions(id),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(id['icon'], color: Colors.white, size: 32),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  id['status'],
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            id['number'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            id['title'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }
}
