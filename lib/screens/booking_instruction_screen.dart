import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../screens/orders_screen.dart';

class BookingInstructionScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingInstructionScreen({super.key, required this.booking});

  String get _bookingNumber =>
      booking['booking_number']?.toString() ??
      'QF-${booking['order_id'] ?? ''}';
  int get _fee => (booking['booking_fee'] as num?)?.toInt() ?? 0;
  String get _merchantName => booking['merchant_name']?.toString() ?? 'ИП';
  String get _whatsAppPhone => booking['whatsapp_phone']?.toString() ?? '';

  Future<void> _openWhatsApp(BuildContext context) async {
    final phone = _whatsAppPhone.replaceAll(RegExp(r'\D'), '');
    final text = 'Сәлеметсіз бе! Qadam Food брондауым: $_bookingNumber. '
        'Kaspi арқылы $_fee ₸ аудардым. Төлем түбіртегін жіберіп, растауыңызды сұраймын.';
    final uri = Uri.https('wa.me', '/$phone', {'text': text});
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.platformDefault);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('WhatsApp ашылмады. Нөмірді қолмен теріп көріңіз.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp ашылмады. Қайта көріңіз.')),
        );
      }
    }
  }

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$label көшірілді')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF7),
        foregroundColor: const Color(0xFF0A5443),
        elevation: 0,
        title: const Text('Броньды аяқтау'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 64, color: Color(0xFF0A5443)),
                  const SizedBox(height: 12),
                  const Text('Пакет сізге 15 минутқа брондалды',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B30))),
                  const SizedBox(height: 8),
                  Text(_bookingNumber,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: Color(0xFF0A5443))),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: () =>
                        _copy(context, _bookingNumber, 'Бронь нөмірі'),
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Бронь нөмірін көшіру'),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE6ECE7)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF173B30).withValues(alpha: .06),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0EB),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.qr_code_2_rounded,
                                color: Color(0xFFE54B3D)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kaspi QR арқылы төлеңіз',
                                    style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF173B30))),
                                Text('$_merchantName · $_fee ₸',
                                    style: const TextStyle(
                                        color: Color(0xFF68766E))),
                              ],
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        LayoutBuilder(builder: (context, constraints) {
                          final imageWidth =
                              constraints.maxWidth.clamp(1.0, 360.0);
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/payments/kaspi_ip_qr.jpeg',
                              width: imageWidth,
                              height: imageWidth * (1280 / 720),
                              fit: BoxFit.contain,
                              semanticLabel: 'ИП Габидиннің Kaspi QR төлемі',
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        const Text(
                          'Kaspi қосымшасымен QR-ды сканерлеп, түсініктемеге бронь нөмірін жазыңыз.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: Color(0xFF68766E), height: 1.4),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _copy(context, _bookingNumber, 'Бронь нөмірі'),
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Бронь нөмірін көшіру'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InstructionCard(
                    icon: Icons.chat_outlined,
                    title: '2. WhatsApp-та түбіртек жіберіңіз',
                    body: 'Аударымнан кейін WhatsApp-қа өтіп, бронь нөмірін '
                        'және төлем түбіртегін жіберіңіз.',
                    action: FilledButton.icon(
                      onPressed: () => _openWhatsApp(context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('WhatsApp-қа өту'),
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0A5443)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Төлемді әкімші тексергеннен кейін 6 таңбалы алу коды беріледі. '
                      'Код осы тапсырыстар бетінде көрінеді және оны WhatsApp-та қолмен жібереміз. '
                      '15 минут ішінде төлем расталмаса, бронь автоматты түрде босатылады.',
                      style: TextStyle(height: 1.45, color: Color(0xFF553B12)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    ),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Менің тапсырыстарыма өту'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0A5443),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  const _InstructionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFF0A5443)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(height: 1.4)),
          Align(alignment: Alignment.centerRight, child: action),
        ],
      ),
    );
  }
}
