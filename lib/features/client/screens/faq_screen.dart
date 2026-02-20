import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/auth_provider.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  // Client FAQs
  final List<FAQItem> _clientFaqs = [
    FAQItem(
      question: 'How do I book a makeup appointment?',
      answer:
          'To book an appointment, browse available makeup artists, select one you like, and click "Book Now". Choose your preferred date and time, and confirm your booking.',
    ),
    FAQItem(
      question: 'Can I cancel or reschedule my booking?',
      answer:
          'Yes, you can cancel or reschedule your booking up to 24 hours before the appointment. Go to your bookings and select the appointment you want to modify.',
    ),
    FAQItem(
      question: 'How do I pay for my booking?',
      answer:
          'Payment is processed securely through the app. You can pay using credit card, debit card, or other supported payment methods.',
    ),
    FAQItem(
      question: 'What is the service fee?',
      answer:
          'A fixed service fee of €2.50 is added to each booking. This fee covers the cost of operating the platform and is shown clearly at checkout before you confirm your booking.',
    ),
    FAQItem(
      question: 'What if I need to contact my makeup artist?',
      answer:
          'You can contact your makeup artist directly through the chat feature in the app. This allows for easy communication before and after your appointment.',
    ),
    FAQItem(
      question: 'How do I leave a review?',
      answer:
          'After your appointment is completed, you\'ll receive a notification to leave a review. You can rate your experience and provide feedback.',
    ),
    FAQItem(
      question: 'Is my personal information safe?',
      answer:
          'Yes, we take your privacy seriously. All personal information is encrypted and stored securely. Please review our Privacy Policy for more details.',
    ),
  ];

  // MUA FAQs
  final List<FAQItem> _muaFaqs = [
    FAQItem(
      question: 'How do payments work in MUA Match?',
      answer:
          'MUA Match processes the deposit only and applies a 10% service fee. All remaining payments are handled directly between you and the client.',
    ),
    FAQItem(
      question: 'What is the deposit and how much is it?',
      answer:
          'The deposit is a percentage of the total booking price that clients pay upfront through the app to secure their appointment. This protects both you and the client.',
    ),
    FAQItem(
      question: 'When do I receive my deposit payout?',
      answer:
          'After a completed booking, your deposit (minus the 10% service fee) is transferred to your linked bank account within 3-5 business days. View transactions in Settings > Payments & Billing.',
    ),
    FAQItem(
      question: 'How do I set up my payout method?',
      answer:
          'Go to Settings > Payments & Billing and add your bank account (IBAN). Your payout details are securely stored and only used to transfer your earnings.',
    ),
    FAQItem(
      question: 'How do I collect the remaining payment?',
      answer:
          'The remaining payment after the deposit is handled directly between you and your client. You can accept cash, bank transfer, or any method you prefer. MUA Match does not process this part.',
    ),
    FAQItem(
      question: 'Can I set my own prices?',
      answer:
          'Yes, you have full control over your pricing. Set prices for each service in your profile. You can update them anytime.',
    ),
    FAQItem(
      question: 'How do I handle cancellations?',
      answer:
          'If a client cancels within 24 hours, you may keep the deposit. You can also set your own cancellation policy in your profile settings.',
    ),
    FAQItem(
      question: 'How can I get more bookings?',
      answer:
          'Keep your profile complete with quality photos, respond quickly, maintain good reviews, and use visibility boosts in Settings > Promotions & Visibility.',
    ),
    FAQItem(
      question: 'What if a client doesn\'t show up?',
      answer:
          'Report no-shows through the app. Since the deposit was already paid, you still receive the deposit amount (minus service fee) for your time.',
    ),
    FAQItem(
      question: 'How do I boost my profile visibility?',
      answer:
          'Go to Settings > Promotions & Visibility to purchase boosts like "Recommended Badge" or "Featured Profile" to appear higher in search results.',
    ),
    FAQItem(
      question: 'How do taxes work?',
      answer:
          'As an independent professional, you\'re responsible for your own taxes. MUA Match provides earnings statements in Settings > Payments & Billing.',
    ),
  ];

  List<FAQItem> get _faqs {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.accountType == 'mua' ? _muaFaqs : _clientFaqs;
  }

  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [const Color(0xFF121212), const Color(0xFF2D1B1B)]
                  : [Colors.white, const Color(0xFFFFF5F5)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'FAQ',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _faqs.length,
                    itemBuilder: (context, index) {
                      final faq = _faqs[index];
                      final isExpanded = _expandedIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildFAQCard(faq, isExpanded, isDark, () {
                          setState(() {
                            _expandedIndex = isExpanded ? null : index;
                          });
                        }),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAQCard(
      FAQItem faq, bool isExpanded, bool isDark, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 16),
                Text(
                  faq.answer,
                  style: TextStyle(
                    fontSize: 15,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({required this.question, required this.answer});
}
