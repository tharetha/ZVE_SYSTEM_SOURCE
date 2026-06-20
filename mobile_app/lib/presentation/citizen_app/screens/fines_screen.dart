import 'package:flutter/material.dart';

class CitizenFinesScreen extends StatefulWidget {
  const CitizenFinesScreen({super.key});

  @override
  State<CitizenFinesScreen> createState() => _CitizenFinesScreenState();
}

class _CitizenFinesScreenState extends State<CitizenFinesScreen> {
  // Mock citizen fines list
  final List<Map<String, dynamic>> _fines = [
    {
      'id': '1',
      'offense_id': 'TS001',
      'violation': 'Exceeding Speed Limit (Speeding)',
      'officer_man': 'MAN1001',
      'amount': 300.0,
      'gps_location': 'Great East Road, Lusaka',
      'timestamp': '2026-06-03 09:30:15',
      'status': 'UNPAID',
    },
    {
      'id': '2',
      'offense_id': 'TS002',
      'violation': 'Failure to Wear Seatbelt',
      'officer_man': 'MAN1002',
      'amount': 150.0,
      'gps_location': 'Cairo Road, Lusaka',
      'timestamp': '2026-05-28 14:15:22',
      'status': 'PAID',
    }
  ];

  void _triggerPaymentFlow(Map<String, dynamic> fine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151D30),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _MobileMoneyPaymentSheet(
          fine: fine,
          onPaymentSuccess: () {
            setState(() {
              fine['status'] = 'PAID';
            });
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFF10B981),
                content: Text('Fine ZMW ${fine['amount']} paid successfully via Mobile Money!'),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Citations', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TRAFFIC CITATIONS LOG',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _fines.length,
                itemBuilder: (context, index) {
                  final fine = _fines[index];
                  final bool isPaid = fine['status'] == 'PAID';

                  return Container(
                    margin: const EdgeInsets.bottom: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFF151D30),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isPaid ? const Color(0xFF1E2C4C) : const Color(0xFFE0E0E0).withOpacity(0.08),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top bar: Status + Amount
                          Row(
                            mainAxisAlignment: MainAxisAlignment.between,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isPaid
                                      ? const Color(0xFF10B981).withOpacity(0.1)
                                      : const Color(0xFFF59E0B).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isPaid
                                        ? const Color(0xFF10B981).withOpacity(0.3)
                                        : const Color(0xFFF59E0B).withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  fine['status'],
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: isPaid ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                              Text(
                                'ZMW ${fine['amount'].toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Offense Details
                          Text(
                            fine['violation'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Metadata rows
                          _MetaRow(icon: Icons.calendar_today, text: fine['timestamp']),
                          _MetaRow(icon: Icons.map, text: fine['gps_location']),
                          _MetaRow(icon: Icons.badge, text: 'Officer MAN: ${fine['officer_man']}'),
                          
                          // Action buttons if unpaid
                          if (!isPaid) ...[
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF1E2C4C)),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Dispute submitted. Awaiting RTSA manual dispatch evaluation.'),
                                        ),
                                      );
                                    },
                                    child: const Text('Dispute citation', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF10B981), // Emerald
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () => _triggerPaymentFlow(fine),
                                    child: const Text('Pay Fine', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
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

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, size: 12, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// Simulated Mobile Money payment sheet
class _MobileMoneyPaymentSheet extends StatefulWidget {
  final Map<String, dynamic> fine;
  final VoidCallback onPaymentSuccess;

  const _MobileMoneyPaymentSheet({required this.fine, required this.onPaymentSuccess});

  @override
  State<_MobileMoneyPaymentSheet> createState() => _MobileMoneyPaymentSheetState();
}

class _MobileMoneyPaymentSheetState extends State<_MobileMoneyPaymentSheet> {
  int _step = 0; // 0: Select Provider & Number, 1: Enter OTP, 2: Loading, 3: Success
  String _phoneNumber = '';
  String _provider = 'MTN Mobile Money';

  void _submitPhoneNumber() {
    if (_phoneNumber.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number.')),
      );
      return;
    }
    setState(() {
      _step = 1;
    });
  }

  void _verifyOTP() {
    setState(() {
      _step = 2;
    });
    // Simulate transaction delay
    Timer(const Duration(seconds: 2), () {
      widget.onPaymentSuccess();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          if (_step == 0) ...[
            const Text(
              'Select Mobile Money Provider',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _provider,
              dropdownColor: const Color(0xFF151D30),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF0B0F19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['MTN Mobile Money', 'Airtel Money', 'Zamtel Kwacha']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _provider = val);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter Mobile Wallet Number',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            TextField(
              keyboardType: TextInputType.phone,
              onChanged: (val) => _phoneNumber = val,
              decoration: InputDecoration(
                hintText: 'e.g. 0977123456',
                filled: true,
                fillColor: const Color(0xFF0B0F19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _submitPhoneNumber,
                child: Text('Request Payment Prompt (ZMW ${widget.fine['amount']})'),
              ),
            ),
          ] else if (_step == 1) ...[
            const Text(
              'Enter verification PIN / OTP',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'A prompt has been sent to $_phoneNumber. Enter the mock 4-digit code to authorize the deposit.',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: InputDecoration(
                hintText: '● ● ● ●',
                filled: true,
                fillColor: const Color(0xFF0B0F19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _verifyOTP,
                child: const Text('Authorize Payment'),
              ),
            ),
          ] else if (_step == 2) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF10B981)),
                    SizedBox(height: 16),
                    Text('Processing deposit via Bank Gateway...'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
