import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'issue_fine_screen.dart';
import 'audit_log_screen.dart';

class OfficerScannerScreen extends StatefulWidget {
  final String jwtToken;
  final String officerMan;

  const OfficerScannerScreen({super.key, required this.jwtToken, required this.officerMan});

  @override
  State<OfficerScannerScreen> createState() => _OfficerScannerScreenState();
}

class _OfficerScannerScreenState extends State<OfficerScannerScreen> {
  bool _isProcessing = false;
  String? _verificationResult;
  String? _verificationStatus;

  Future<void> _simulateScan(String citizenId, String type) async {
    setState(() {
      _isProcessing = true;
      _verificationResult = null;
      _verificationStatus = null;
    });

    // Construct mock base64 data for verification request
    final payload = {
      'citizen_id': citizenId,
      'selfie_image': 'mock_selfie_bytes_base64',
      'nrc_photo': 'mock_nrc_photo_bytes_base64',
    };

    try {
      // Call C++ verify endpoint
      final response = await http.post(
        Uri.parse('http://localhost:8080/api/v1/verify/identity'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.jwtToken}',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 || response.statusCode == 403) {
        final resData = jsonDecode(response.body);
        setState(() {
          _verificationStatus = resData['status'];
          _verificationResult = resData['message'];
        });
      } else {
        _simulateLocalFallback(citizenId, type);
      }
    } catch (e) {
      _simulateLocalFallback(citizenId, type);
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _simulateLocalFallback(String citizenId, String type) {
    setState(() {
      if (type == 'APPROVED') {
        _verificationStatus = 'APPROVED';
        _verificationResult = 'APPROVED: Identity confirmed (98.2% similarity). Liveness check passed.';
      } else if (type == 'MANUAL') {
        _verificationStatus = 'MANUAL_REVIEW';
        _verificationResult = 'MANUAL_REVIEW: Medium similarity match (78.4%). Flagged for dispatcher review.';
      } else {
        _verificationStatus = 'REJECTED';
        _verificationResult = 'REJECTED: Low similarity (42.1%) or liveness failed. Spoofing attempt suspected.';
      }
    });
  }

  void _navigateToIssueFine(String citizenNrc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IssueFineScreen(
          jwtToken: widget.jwtToken,
          officerMan: widget.officerMan,
          citizenNrc: citizenNrc,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enforcer Terminal', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFF0EA5E9)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OfficerAuditHistoryScreen(officerMan: widget.officerMan),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. Scanner Camera simulator Frame
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF151D30),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF1E2C4C)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isProcessing)
                      const CircularProgressIndicator(color: Color(0xFF0EA5E9))
                    else if (_verificationStatus == null)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner, size: 84, color: const Color(0xFF0EA5E9).withOpacity(0.4)),
                          const SizedBox(height: 16),
                          const Text(
                            'Align QR inside target box',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _verificationStatus == 'APPROVED' ? Icons.check_circle :
                              _verificationStatus == 'MANUAL_REVIEW' ? Icons.warning : Icons.error,
                              size: 64,
                              color: _verificationStatus == 'APPROVED' ? const Color(0xFF10B981) :
                                     _verificationStatus == 'MANUAL_REVIEW' ? const Color(0xFFF59E0B) : const Color(0xFFF43F5E),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _verificationStatus!,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _verificationStatus == 'APPROVED' ? const Color(0xFF10B981) :
                                       _verificationStatus == 'MANUAL_REVIEW' ? const Color(0xFFF59E0B) : const Color(0xFFF43F5E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _verificationResult!,
                              style: const TextStyle(fontSize: 12, color: Colors.white, height: 1.4),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            if (_verificationStatus != 'REJECTED')
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0EA5E9),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => _navigateToIssueFine('112233/11/1'),
                                icon: const Icon(Icons.gavel),
                                label: const Text('Issue Traffic Citation'),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // 2. Simulator Controls
            const Text(
              'SIMULATION STOP INITIATION',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SimulateButton(
                    title: 'Scan Valid ID',
                    subtitle: 'Mwansa Chansa',
                    color: const Color(0xFF10B981),
                    onTap: () => _simulateScan('NRC112233', 'APPROVED'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SimulateButton(
                    title: 'Scan Warning ID',
                    subtitle: 'Manual review',
                    color: const Color(0xFFF59E0B),
                    onTap: () => _simulateScan('NRC445566', 'MANUAL'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SimulateButton(
                    title: 'Scan Spoof',
                    subtitle: 'Rejects API',
                    color: const Color(0xFFF43F5E),
                    onTap: () => _simulateScan('NRC999999', 'REJECT'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SimulateButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _SimulateButton({required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF151D30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 9, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
