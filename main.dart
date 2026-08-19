
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const orange = Color(0xFFF4511E);
const saffron = Color(0xFFFF8A00);
const maroon = Color(0xFF7A1F12);
const cream = Color(0xFFFFFBF5);
const gold = Color(0xFFC58A2A);

void main() => runApp(const MandalApp());

class MandalApp extends StatelessWidget {
  const MandalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'श्री राम मित्र मंडळ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        fontFamily: 'sans',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: maroon,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class Receipt {
  final String no;
  final String name;
  final String mobile;
  final double amount;
  final String mode;
  final DateTime date;
  Receipt({
    required this.no,
    required this.name,
    required this.mobile,
    required this.amount,
    required this.mode,
    required this.date,
  });
}

class MandalEvent {
  String title;
  DateTime date;
  bool active;
  MandalEvent(this.title, this.date, {this.active = true});
}

class AppStore extends ChangeNotifier {
  final List<Receipt> receipts = [
    Receipt(no: 'SRMM-2026-0001', name: 'सचिन पाटील', mobile: '9876543210', amount: 501, mode: 'UPI', date: DateTime.now()),
    Receipt(no: 'SRMM-2026-0002', name: 'राहुल देशमुख', mobile: '9022334455', amount: 1001, mode: 'Cash', date: DateTime.now()),
    Receipt(no: 'SRMM-2026-0003', name: 'अमोल शेलके', mobile: '9638527410', amount: 501, mode: 'UPI', date: DateTime.now()),
  ];

  final List<MandalEvent> events = [
    MandalEvent('गणेश आगमन सोहळा', DateTime(2026, 9, 14)),
    MandalEvent('गणेश स्थापना', DateTime(2026, 9, 15)),
    MandalEvent('सांस्कृतिक कार्यक्रम', DateTime(2026, 9, 20)),
    MandalEvent('महाप्रसाद', DateTime(2026, 9, 27)),
    MandalEvent('गणेश विसर्जन', DateTime(2026, 10, 5)),
  ];

  int nextReceipt = 4;

  double get todayCollection =>
      receipts.where((r) => DateUtils.isSameDay(r.date, DateTime.now()))
          .fold(0, (s, r) => s + r.amount);

  double get totalCollection => receipts.fold(0, (s, r) => s + r.amount);

  String newReceiptNo() => 'SRMM-2026-${(nextReceipt++).toString().padLeft(4, '0')}';

  void addReceipt(Receipt r) {
    receipts.insert(0, r);
    notifyListeners();
  }

  void addEvent(MandalEvent e) {
    events.add(e);
    notifyListeners();
  }

  void deleteEvent(MandalEvent e) {
    events.remove(e);
    notifyListeners();
  }
}

final store = AppStore();

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final pages = const [
    DashboardPage(),
    ReceiptsPage(),
    MembersPage(),
    EventsPage(),
    MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) => Scaffold(
        body: SafeArea(child: pages[index]),
        floatingActionButton: index == 1
            ? FloatingActionButton.extended(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewReceiptPage())),
                icon: const Icon(Icons.add),
                label: const Text('पावती'),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          indicatorColor: orange.withOpacity(.14),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'होम'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'पावती'),
            NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'सदस्य'),
            NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'कार्यक्रम'),
            NavigationDestination(icon: Icon(Icons.more_horiz), label: 'अधिक'),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.temple_hindu, color: Colors.white, size: 25),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('श्री राम मित्र मंडळ', style: TextStyle(fontWeight: FontWeight.w900, color: maroon, fontSize: 18)),
                Text('श्रीराम नगर • Ganesh Utsav 2026', style: TextStyle(fontSize: 12, color: Colors.black54)),
              ]),
            ),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              Image.asset('assets/ganpati_hero.png', height: 205, width: double.infinity, fit: BoxFit.cover),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(.55)]),
              ))),
              const Positioned(
                left: 18, bottom: 16,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('गणपती बाप्पा मोरया!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  SizedBox(height: 3),
                  Text('आगमन • 14-09-2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [orange, saffron]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: orange.withOpacity(.18), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('आजची वर्गणी', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              SizedBox(height: 7),
              Text('₹ 2,003', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
              SizedBox(height: 3),
              Text('आजच्या पावत्यांमधून', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white.withOpacity(.18), shape: BoxShape.circle),
              child: const Icon(Icons.currency_rupee_rounded, color: Colors.white, size: 28),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          _stat('एकूण जमा', money.format(store.totalCollection), Icons.account_balance_wallet_outlined),
          const SizedBox(width: 10),
          _stat('आजच्या पावत्या', '${store.receipts.where((r) => DateUtils.isSameDay(r.date, DateTime.now())).length}', Icons.receipt_long_outlined),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _stat('सदस्य', '256', Icons.groups_outlined),
          const SizedBox(width: 10),
          _stat('कार्यक्रम', '${store.events.length}', Icons.event_available_outlined),
        ]),
        const SizedBox(height: 20),
        _sectionTitle('जलद कृती'),
        const SizedBox(height: 10),
        Row(children: [
          _quick(context, 'वर्गणी पावती', Icons.receipt_long, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewReceiptPage()))),
          _quick(context, 'पावती यादी', Icons.list_alt, () {}),
          _quick(context, 'सदस्य', Icons.people, () {}),
          _quick(context, 'कार्यक्रम', Icons.event, () {}),
        ]),
        const SizedBox(height: 20),
        _sectionTitle('आगामी कार्यक्रम'),
        const SizedBox(height: 8),
        ...store.events.take(3).map((e) => _eventTile(e)),
      ],
    );
  }

  Widget _stat(String title, String value, IconData icon) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.black.withOpacity(.05))),
      child: Row(children: [
        Icon(icon, color: orange),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        ])),
      ]),
    ),
  );

  Widget _sectionTitle(String s) => Text(s, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: maroon));

  Widget _quick(BuildContext c, String label, IconData icon, VoidCallback onTap) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 7),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: orange.withOpacity(.10), shape: BoxShape.circle), child: Icon(icon, color: orange)),
          const SizedBox(height: 7),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ),
    ),
  );

  Widget _eventTile(MandalEvent e) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: orange.withOpacity(.10), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.calendar_month, color: orange)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(DateFormat('dd MMM yyyy').format(e.date), style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ])),
      const Icon(Icons.chevron_right, color: Colors.black38),
    ]),
  );
}

class ReceiptsPage extends StatelessWidget {
  const ReceiptsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('वर्गणी पावती', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: maroon)),
      const SizedBox(height: 4),
      const Text('Digital receipts • Auto numbering • Shareable PDF', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      ...store.receipts.map((r) => ReceiptCard(receipt: r)),
    ],
  );
}

class ReceiptCard extends StatelessWidget {
  final Receipt receipt;
  const ReceiptCard({super.key, required this.receipt});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptPreviewPage(receipt: receipt))),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          CircleAvatar(backgroundColor: orange.withOpacity(.12), child: const Icon(Icons.receipt_long, color: orange)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(receipt.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(receipt.no, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Text('${receipt.mode} • ${DateFormat('dd/MM/yyyy').format(receipt.date)}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ])),
          Text('₹${receipt.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w900, color: maroon, fontSize: 17)),
        ]),
      ),
    ),
  );
}

class NewReceiptPage extends StatefulWidget {
  const NewReceiptPage({super.key});
  @override State<NewReceiptPage> createState() => _NewReceiptPageState();
}
class _NewReceiptPageState extends State<NewReceiptPage> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final amount = TextEditingController();
  String mode = 'UPI';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('नवीन वर्गणी पावती', style: TextStyle(fontWeight: FontWeight.w900))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      _field('वर्गणीदाराचे नाव', name, Icons.person_outline),
      _field('मोबाईल नंबर', mobile, Icons.phone_outlined, keyboard: TextInputType.phone),
      _field('वर्गणी रक्कम', amount, Icons.currency_rupee, keyboard: TextInputType.number),
      const SizedBox(height: 4),
      const Text('पेमेंट पद्धत', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: ['UPI', 'Cash', 'Other'].map((m) => ChoiceChip(label: Text(m), selected: mode == m, onSelected: (_) => setState(() => mode = m))).toList()),
      const SizedBox(height: 24),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: orange, padding: const EdgeInsets.symmetric(vertical: 17)),
        onPressed: () {
          final value = double.tryParse(amount.text.trim());
          if (name.text.trim().isEmpty || value == null || value <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('नाव आणि योग्य रक्कम भरा')));
            return;
          }
          final r = Receipt(no: store.newReceiptNo(), name: name.text.trim(), mobile: mobile.text.trim(), amount: value, mode: mode, date: DateTime.now());
          store.addReceipt(r);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ReceiptPreviewPage(receipt: r)));
        },
        icon: const Icon(Icons.check_circle_outline),
        label: const Text('पावती तयार करा', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    ]),
  );

  Widget _field(String label, TextEditingController c, IconData icon, {TextInputType? keyboard}) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(
      controller: c, keyboardType: keyboard,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none)),
    ),
  );
}

class ReceiptPreviewPage extends StatelessWidget {
  final Receipt receipt;
  const ReceiptPreviewPage({super.key, required this.receipt});

  Future<Uint8List> _pdf() async {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a5,
      build: (_) => pw.Container(
        padding: const pw.EdgeInsets.all(22),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.orange, width: 2)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Center(child: pw.Text('श्री राम मित्र मंडळ', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold))),
          pw.Center(child: pw.Text('श्रीराम नगर • गणेश उत्सव २०२६', style: const pw.TextStyle(fontSize: 11))),
          pw.SizedBox(height: 18),
          pw.Center(child: pw.Text('वर्गणी पावती', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 18),
          pw.Text('पावती क्र.: ${receipt.no}'),
          pw.Text('दिनांक: ${DateFormat('dd/MM/yyyy').format(receipt.date)}'),
          pw.SizedBox(height: 12),
          pw.Text('वर्गणीदार: ${receipt.name}'),
          pw.Text('मोबाईल: ${receipt.mobile}'),
          pw.Text('पेमेंट: ${receipt.mode}'),
          pw.SizedBox(height: 20),
          pw.Container(padding: const pw.EdgeInsets.all(12), decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.orange)),
            child: pw.Center(child: pw.Text('वर्गणी रक्कम: ₹ ${receipt.amount.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)))),
          pw.Spacer(),
          pw.Center(child: pw.Text('गणपती बाप्पा मोरया! • धन्यवाद!', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 25),
          pw.Align(alignment: pw.Alignment.bottomRight, child: pw.Text('अध्यक्ष / श्री राम मित्र मंडळ')),
        ]),
      ),
    ));
    return doc.save();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('पावती पूर्वदर्शन', style: TextStyle(fontWeight: FontWeight.w900)),
      actions: [
        IconButton(onPressed: () async {
          final bytes = await _pdf();
          await Printing.sharePdf(bytes: bytes, filename: '${receipt.no}.pdf');
        }, icon: const Icon(Icons.share)),
      ],
    ),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: gold, width: 1.4)),
        child: Column(children: [
          const Icon(Icons.temple_hindu, size: 48, color: orange),
          const SizedBox(height: 6),
          const Text('श्री राम मित्र मंडळ', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: maroon)),
          const Text('श्रीराम नगर • गणेश उत्सव २०२६'),
          const Divider(height: 28),
          const Text('वर्गणी पावती', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: orange)),
          const SizedBox(height: 18),
          _line('पावती क्र.', receipt.no),
          _line('दिनांक', DateFormat('dd/MM/yyyy').format(receipt.date)),
          _line('वर्गणीदार', receipt.name),
          _line('मोबाईल', receipt.mobile.isEmpty ? '—' : receipt.mobile),
          _line('पेमेंट', receipt.mode),
          const SizedBox(height: 18),
          Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: orange.withOpacity(.08), borderRadius: BorderRadius.circular(15)),
            child: Column(children: [
              const Text('वर्गणी रक्कम', style: TextStyle(color: Colors.black54)),
              Text('₹ ${receipt.amount.toStringAsFixed(0)} /-', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: orange)),
            ])),
          const SizedBox(height: 25),
          const Text('गणपती बाप्पा मोरया!', style: TextStyle(fontWeight: FontWeight.w900, color: maroon)),
          const SizedBox(height: 25),
          const Align(alignment: Alignment.centerRight, child: Text('अध्यक्ष\nश्री राम मित्र मंडळ', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700))),
        ]),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: maroon, padding: const EdgeInsets.symmetric(vertical: 16)),
        onPressed: () async => Printing.layoutPdf(onLayout: (_) => _pdf()),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('PDF / Print', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    ]),
  );

  Widget _line(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Expanded(child: Text(a, style: const TextStyle(color: Colors.black54))), Expanded(child: Text(b, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700)))]),
  );
}

class MembersPage extends StatelessWidget {
  const MembersPage({super.key});
  final members = const ['सचिन पाटील', 'राहुल देशमुख', 'अमोल शेलके', 'रोहित काळे', 'प्रतिक मुंडे', 'मयूर शिंदे'];
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('सदस्य / वर्गणीदार', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: maroon)),
      const SizedBox(height: 12),
      TextField(decoration: InputDecoration(hintText: 'नाव किंवा नंबर शोधा...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none))),
      const SizedBox(height: 14),
      ...members.asMap().entries.map((e) => Card(child: ListTile(
        leading: CircleAvatar(backgroundColor: orange.withOpacity(.12), child: Text(e.value.substring(0, 1), style: const TextStyle(color: orange, fontWeight: FontWeight.w900))),
        title: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: const Text('वर्गणीदार • सक्रिय'),
        trailing: const Icon(Icons.chevron_right),
      ))),
    ],
  );
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});
  @override State<EventsPage> createState() => _EventsPageState();
}
class _EventsPageState extends State<EventsPage> {
  Future<void> addEvent() async {
    final controller = TextEditingController();
    DateTime date = DateTime(2026, 9, 14);
    final ok = await showDialog<bool>(context: context, builder: (_) => StatefulBuilder(builder: (c, set) => AlertDialog(
      title: const Text('कार्यक्रम जोडा', style: TextStyle(fontWeight: FontWeight.w900)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: controller, decoration: const InputDecoration(labelText: 'कार्यक्रमाचे नाव')),
        const SizedBox(height: 10),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_month), title: Text(DateFormat('dd/MM/yyyy').format(date)),
          onTap: () async { final d = await showDatePicker(context: c, firstDate: DateTime(2026), lastDate: DateTime(2027), initialDate: date); if (d != null) set(() => date = d); }),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('रद्द')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('जोडा')),
      ],
    )));
    if (ok == true && controller.text.trim().isNotEmpty) {
      store.addEvent(MandalEvent(controller.text.trim(), date));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(children: [
        const Expanded(child: Text('कार्यक्रम', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: maroon))),
        FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: orange), onPressed: addEvent, icon: const Icon(Icons.add), label: const Text('जोडा')),
      ]),
      const SizedBox(height: 14),
      ...store.events.map((e) => Card(child: ListTile(
        leading: CircleAvatar(backgroundColor: orange.withOpacity(.10), child: const Icon(Icons.event, color: orange)),
        title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(DateFormat('dd MMM yyyy').format(e.date)),
        trailing: PopupMenuButton<String>(
          onSelected: (v) { if (v == 'delete') { store.deleteEvent(e); setState(() {}); } },
          itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Remove'))],
        ),
      ))),
    ],
  );
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('अधिक', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: maroon)),
      const SizedBox(height: 14),
      _item(Icons.bar_chart, 'Collection Reports', 'दिवस / आठवडा / एकूण'),
      _item(Icons.account_balance_wallet_outlined, 'खर्च व्यवस्थापन', 'Mandal expenses'),
      _item(Icons.admin_panel_settings_outlined, 'Admin & Roles', 'अध्यक्ष / खजिनदार / कार्यकर्ता'),
      _item(Icons.settings_outlined, 'Mandal Settings', 'Logo, name, receipt prefix'),
      _item(Icons.backup_outlined, 'Backup & Sync', 'Cloud database integration'),
      const SizedBox(height: 25),
      const Center(child: Text('श्री राम मित्र मंडळ • Ganesh Utsav 2026', style: TextStyle(color: Colors.black45, fontSize: 12))),
    ],
  );

  Widget _item(IconData icon, String title, String sub) => Card(
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: orange.withOpacity(.10), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: orange)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(sub),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
