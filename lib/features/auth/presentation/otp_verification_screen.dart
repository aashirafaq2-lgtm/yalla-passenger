import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../driver/presentation/driver_dashboard_screen.dart';
import '../../passenger/presentation/passenger_home_screen.dart';
import '../../admin/presentation/admin_dashboard_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String role;
  const OtpVerificationScreen({super.key, required this.role});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.brandGradient,
        ),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Verify Phone', style: AppTypography.h2Bold.copyWith(fontSize: 32)),
                  const SizedBox(height: 12),
                  const Text(
                    'We sent a 4-digit code to your number.',
                    style: TextStyle(color: Colors.black54, fontSize: 16),
                  ),
                  const SizedBox(height: 40),
                  
                  // Single Rounded OTP Input Box
                  TextField(
                    controller: _controllers[0],
                    focusNode: _focusNodes[0],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 6,
                      color: Colors.black87,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Enter 4-digit code',
                      hintStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        letterSpacing: 0,
                        color: Colors.black38,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.primaryOrange, width: 1.8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2.2),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.length == 4) {
                        FocusScope.of(context).unfocus();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: () async {
                        final data = await Clipboard.getData('text/plain');
                        final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.isNotEmpty) {
                          _controllers[0].text = digits.length > 4 ? digits.substring(0, 4) : digits;
                          if (_controllers[0].text.length == 4 && mounted) {
                            FocusScope.of(context).unfocus();
                          }
                        }
                      },
                      icon: const Icon(Icons.content_paste_rounded, size: 18, color: AppColors.primaryOrange),
                      label: const Text(
                        'Paste Code',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryOrange),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange.withOpacity(0.08),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.keyboard_hide_rounded, size: 18, color: Colors.black38),
                        SizedBox(width: 6),
                        Text('Tap anywhere to hide keyboard', style: TextStyle(fontSize: 13, color: Colors.black38)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        // verify logic
                        Widget nextScreen;
                        if (widget.role == 'driver') {
                          nextScreen = const DriverDashboardScreen();
                        } else if (widget.role == 'admin') {
                          nextScreen = const AdminDashboardScreen();
                        } else {
                          nextScreen = const PassengerHomeScreen();
                        }

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => nextScreen),
                          (route) => false,
                        );
                      },
                      child: const Text(
                        'Confirm Code',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Didn't receive code? Resend",
                        style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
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
