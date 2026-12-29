import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/locale_provider.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const String _supportPhoneDisplay = '07745892969';
  static const String _supportPhoneIntl = '+9647745892969';
  static const String _supportWhatsappDigits = '9647745892969';
  static const String _supportEmail = 'support@yalla.app';

  Future<void> _openWhatsApp(BuildContext context, bool isArabic) async {
    final msg = isArabic
        ? 'مرحباً، أحتاج إلى مساعدة في تطبيق يلا.'
        : 'Hello, I need help with the Yalla app.';
    final waWebUri = Uri.parse(
      'https://wa.me/$_supportWhatsappDigits?text=${Uri.encodeComponent(msg)}',
    );
    final waAppUri = Uri.parse(
      'whatsapp://send?phone=$_supportWhatsappDigits&text=${Uri.encodeComponent(msg)}',
    );

    try {
      if (await canLaunchUrl(waAppUri)) {
        await launchUrl(waAppUri, mode: LaunchMode.externalApplication);
        return;
      }
      if (await launchUrl(waWebUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر فتح واتساب. الرقم: $_supportPhoneDisplay'
                : 'Could not open WhatsApp. Number: $_supportPhoneDisplay',
          ),
        ),
      );
    }
  }

  Future<void> _callSupport(BuildContext context, bool isArabic) async {
    final telUri = Uri(scheme: 'tel', path: _supportPhoneIntl);
    try {
      if (await launchUrl(telUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'رقم الدعم: $_supportPhoneDisplay'
                : 'Support number: $_supportPhoneDisplay',
          ),
        ),
      );
    }
  }

  Future<void> _emailSupport(BuildContext context, bool isArabic) async {
    final mailUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': isArabic ? 'طلب دعم - تطبيق يلا' : 'Yalla App Support',
      },
    );
    try {
      if (await launchUrl(mailUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'البريد الإلكتروني للدعم: $_supportEmail'
                : 'Support email: $_supportEmail',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context);
    final isArabic = locale.isArabic;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: Icon(
            isArabic ? Icons.arrow_forward : Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isArabic ? 'مركز الدعم' : 'Support Center',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? 'NotoKufiArabic' : null,
          ),
        ),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(
                Icons.support_agent_rounded,
                size: 84,
                color: AppColors.primaryOrange,
              ),
              const SizedBox(height: 18),
              Text(
                isArabic ? 'كيف يمكننا مساعدتك؟' : 'How can we help you?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'NotoKufiArabic' : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isArabic
                    ? 'فريقنا متاح على مدار الساعة لمساعدتك عبر واتساب أو الاتصال المباشر.'
                    : 'Our team is available 24/7 to assist you via WhatsApp or direct call.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontFamily: isArabic ? 'NotoKufiArabic' : null,
                ),
              ),
              const SizedBox(height: 32),

              // Primary WhatsApp Support Card
              _buildContactCard(
                icon: Icons.chat_rounded,
                iconColor: const Color(0xFF25D366),
                bgColor: const Color(0xFF25D366).withOpacity(0.12),
                borderColor: const Color(0xFF25D366).withOpacity(0.45),
                title: isArabic ? 'تواصل عبر واتساب' : 'Chat on WhatsApp',
                subtitle: isArabic
                    ? '$_supportPhoneDisplay · رد فوري 24/7'
                    : '$_supportPhoneDisplay · Instant 24/7 Support',
                isArabic: isArabic,
                onTap: () => _openWhatsApp(context, isArabic),
              ),
              const SizedBox(height: 16),

              // Direct Phone Call Card
              _buildContactCard(
                icon: Icons.phone_outlined,
                iconColor: AppColors.primaryOrange,
                bgColor: AppColors.primaryOrange.withOpacity(0.1),
                borderColor: Colors.black12,
                title: isArabic ? 'اتصل بنا' : 'Call Support',
                subtitle: '+964 774 589 2969',
                isArabic: isArabic,
                onTap: () => _callSupport(context, isArabic),
              ),
              const SizedBox(height: 16),

              // Email Support Card
              _buildContactCard(
                icon: Icons.email_outlined,
                iconColor: AppColors.primaryOrange,
                bgColor: AppColors.primaryOrange.withOpacity(0.1),
                borderColor: Colors.black12,
                title: isArabic ? 'راسلنا بالبريد' : 'Email Support',
                subtitle: _supportEmail,
                isArabic: isArabic,
                onTap: () => _emailSupport(context, isArabic),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String title,
    required String subtitle,
    required bool isArabic,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: isArabic ? 'NotoKufiArabic' : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                      fontFamily: isArabic ? 'NotoKufiArabic' : null,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic ? Icons.chevron_left : Icons.chevron_right,
              color: Colors.black45,
            ),
          ],
        ),
      ),
    );
  }
}
