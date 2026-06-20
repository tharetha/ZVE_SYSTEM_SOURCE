import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Screens imports (we will implement these next)
import 'presentation/citizen_app/screens/home_screen.dart';
import 'presentation/officer_app/screens/login_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: ZVEApp(),
    ),
  );
}

class ZVEApp extends StatelessWidget {
  const ZVEApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zambia Verify & Enforce',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0EA5E9), // Sky Blue
        scaffoldBackgroundColor: const Color(0xFF0B0F19), // Dark bg
        cardColor: const Color(0xFF151D30),
        fontFamily: 'Outfit',
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0EA5E9),
          secondary: Color(0xFF10B981), // Emerald green
          surface: Color(0xFF151D30),
          error: Color(0xFFF43F5E),
        ),
      ),
      home: const RoleSelectionScreen(),
    );
  }
}

// RoleSelectionScreen lets reviewers test both Citizen and Officer views easily
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background Glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0EA5E9).withOpacity(0.15),
                filters: const [
                  // blur is handled by decoration or BackdropFilter
                ],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0EA5E9).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF0EA5E9).withOpacity(0.3),
                      ),
                    ),
                    child: const Icon(
                      Icons.shield,
                      size: 64,
                      color: Color(0xFF0EA5E9),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'ZVE SYSTEM',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Zambia Verify & Enforce',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    'SELECT ROLE TO INITIALIZE MVP APPLICATION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Citizen App Button
                  _RoleButton(
                    title: 'CITIZEN IDENTITY WALLET',
                    subtitle: 'Dynamic QR, 3D NRC Card, Fine Pay, Disputes',
                    icon: Icons.wallet_membership,
                    color: const Color(0xFF10B981), // Emerald
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CitizenHomeScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Officer Enforcer Button
                  _RoleButton(
                    title: 'OFFICER ENFORCER',
                    subtitle: 'Secure Login, Offline QR Scanner, Fixed Fines',
                    icon: Icons.local_police,
                    color: const Color(0xFF0EA5E9), // Sky Blue
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OfficerLoginScreen(),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 48),
                  const Text(
                    'ZDPA Act No. 3 of 2021 Compliant • RSA/AES Encrypted Store',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151D30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1E2C4C),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
