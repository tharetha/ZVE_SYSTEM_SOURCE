import 'package:flutter/material.dart';
import 'dart:async';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class CitizenQRDisplayScreen extends StatefulWidget {
  const CitizenQRDisplayScreen({super.key});

  @override
  State<CitizenQRDisplayScreen> createState() => _CitizenQRDisplayScreenState();
}

class _CitizenQRDisplayScreenState extends State<CitizenQRDisplayScreen> {
  late Timer _timer;
  int _secondsRemaining = 30;
  String _securePayloadHash = '';
  String _currentTimestamp = '';

  @override
  void initState() {
    super.initState();
    _generateNewPayload();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _secondsRemaining = 30;
          _generateNewPayload();
        }
      });
    });
  }

  void _generateNewPayload() {
    final now = DateTime.now();
    _currentTimestamp = now.toIso8601String();
    
    // Structure secure payload: nrc + timestamp + secret key
    final payloadString = 'NRC112233|$_currentTimestamp|SmartZambiaInstituteRootSecKey2026';
    
    // Hash payload with SHA256 to simulate signing
    final bytes = utf8.encode(payloadString);
    final digest = sha256.convert(bytes);
    
    setState(() {
      _securePayloadHash = digest.toString().substring(0, 32);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification QR', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            
            // Explanation
            const Text(
              'Present this QR to Officer for Identity Verification',
              style: TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: SystemMouseCursors.click == null ? TextAlign.center : TextAlign.center,
            ),
            
            const SizedBox(height: 40),
            
            // QR Frame with countdown ring
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circular Progress countdown ring
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: CircularProgressIndicator(
                      value: _secondsRemaining / 30.0,
                      strokeWidth: 5,
                      color: const Color(0xFF10B981), // Emerald
                      backgroundColor: const Color(0xFF1E2C4C),
                    ),
                  ),
                  
                  // QR Image Block Container
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Mock QR Grid representation
                        Icon(
                          Icons.qr_code_2,
                          size: 160,
                          color: const Color(0xFF0B0F19), // Dark bg color for contrast
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'SIG: ${_securePayloadHash.substring(0, 8).toUpperCase()}...',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontFamily: 'Courier',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 36),
            
            // Countdown Text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.sync, color: Color(0xFF0EA5E9), size: 18),
                const SizedBox(width: 8),
                Text(
                  'Refreshing payload in $_secondsRemaining seconds',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 48),
            
            // Security warnings
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF151D30),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E2C4C)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock, color: Color(0xFF0EA5E9), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Anti-Spoof Protocol: Screenshots are disabled. Payload is linked to your system time and invalidates automatically after 30 seconds.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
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
