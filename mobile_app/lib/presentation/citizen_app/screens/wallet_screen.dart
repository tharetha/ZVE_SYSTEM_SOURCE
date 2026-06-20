import 'package:flutter/material.dart';
import 'dart:math' as math;

class CitizenWalletScreen extends StatefulWidget {
  const CitizenWalletScreen({super.key});

  @override
  State<CitizenWalletScreen> createState() => _CitizenWalletScreenState();
}

class _CitizenWalletScreenState extends State<CitizenWalletScreen> with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleCardFlip() {
    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital ID Card', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // 3D Flip Card Container
            Center(
              child: GestureDetector(
                onTap: _toggleCardFlip,
                child: AnimatedBuilder(
                  animation: _flipController,
                  builder: (context, child) {
                    final double angle = _flipController.value * math.pi;
                    final bool isUnder = _flipController.value > 0.5;

                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001) // Perspective factor
                        ..rotateY(angle),
                      alignment: Alignment.center,
                      child: isUnder
                          ? Transform(
                              transform: Matrix4.identity()..rotateY(math.pi),
                              alignment: Alignment.center,
                              child: const _NRCCardBack(),
                            )
                          : const _NRCCardFront(),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 36),
            
            // Helpful instruction
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app, size: 18, color: Colors.grey[500]),
                const SizedBox(width: 8),
                Text(
                  'Tap identity card to flip (3D Security View)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 48),
            
            // Metadata Compliance summary card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF151D30),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E2C4C)),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.gpp_good, color: Color(0xFF10B981), size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Government Crypto Anchor',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This document is signed using the National Public Key Infrastructure (PKI) root key. It is cryptographically tethered to your local device secure enclave to prevent cloning.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[400],
                      height: 1.4,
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

// NRC Card Front Design
class _NRCCardFront extends StatelessWidget {
  const _NRCCardFront();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1E2C4C),
          width: 1.5,
        ),
        gradient: const LinearGradient(
          colors: [Color(0xFF132B4F), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Coat of Arms watermark or background shape
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.shield,
              size: 160,
              color: Colors.white.withOpacity(0.02),
            ),
          ),
          
          // Card Details
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.between,
              children: [
                // Header (Republic of Zambia)
                Row(
                  mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REPUBLIC OF ZAMBIA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          'NATIONAL REGISTRATION CARD',
                          style: TextStyle(
                            fontSize: 8,
                            color: Color(0xFF0EA5E9),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    // Small flag representation
                    Container(
                      width: 24,
                      height: 16,
                      color: const Color(0xFF1E3A1E), // Green flag representation
                      child: const Center(
                        child: Text(
                          '🇿🇲',
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
                
                // Citizen biometric selfie and details
                Row(
                  children: [
                    // Mock Profile Avatar Frame
                    Container(
                      width: 70,
                      height: 85,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF0EA5E9).withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: const ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(8.5)),
                        child: Icon(
                          Icons.person,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Personal Information
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mwansa Chansa',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'NRC: 112233/11/1',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Courier',
                              color: Color(0xFF0EA5E9),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'DOB: 15 May 1990',
                            style: TextStyle(fontSize: 9, color: Colors.grey),
                          ),
                          Text(
                            'District: LUSAKA',
                            style: TextStyle(fontSize: 9, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                // Footer
                const Row(
                  mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    Text(
                      'STATUS: VALID e-ID',
                      style: TextStyle(
                        fontSize: 9,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'MINISTRY OF HOME AFFAIRS',
                      style: TextStyle(
                        fontSize: 8,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// NRC Card Back Design
class _NRCCardBack extends StatelessWidget {
  const _NRCCardBack();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1E2C4C),
          width: 1.5,
        ),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E1E2F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.between,
          children: [
            const Text(
              'SECURITY METRICS & COMPLIANCE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
            
            // Security details
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SecurityRow(label: 'Chip Serial', value: 'SZ-ID-9204-ZA'),
                _SecurityRow(label: 'Hash Algorithm', value: 'SHA-256 (WORM Logged)'),
                _SecurityRow(label: 'Sign Scheme', value: 'ECDSA P-256 Authority Root'),
                _SecurityRow(label: 'Encryption', value: 'AES-256-GCM Secure Enclave'),
              ],
            ),
            
            // Signature verification seal
            Row(
              mainAxisAlignment: MainAxisAlignment.between,
              children: [
                const Icon(
                  Icons.fingerprint,
                  color: Color(0xFF0EA5E9),
                  size: 28,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: const Text(
                    'SECURITY SECURED',
                    style: TextStyle(
                      fontSize: 8,
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                    ),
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

class _SecurityRow extends StatelessWidget {
  final String label;
  final String value;

  const _SecurityRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.between,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 9, color: Colors.white, fontFamily: 'Courier'),
          ),
        ],
      ),
    );
  }
}
