import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const AzkarApp());
}

class AzkarApp extends StatelessWidget {
  const AzkarApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أذكار',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: const Color(0xFFF6F1E7),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  BannerAd? _banner;
  InterstitialAd? _interstitial;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(onAdFailedToLoad: (a, e) => a.dispose()),
    )..load();
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/1033173712',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (e) {},
      ),
    );
  }

  @override
  void dispose() {
    _banner?.dispose();
    _interstitial?.dispose();
    super.dispose();
  }

  void _showAd() {
    if (_interstitial != null) {
      _interstitial!.show();
      _interstitial = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PrayerPage(),
      const AzkarPage(),
      const SebhaPage(),
      const QuranPage(),
      const QiblaPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('أذكار - صدقة جارية', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.teal[800],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(child: pages[_index]),
          if (_banner != null)
            SizedBox(width: _banner!.size.width.toDouble(), height: _banner!.size.height.toDouble(), child: AdWidget(ad: _banner!)),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.teal[800],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (i) { setState(() => _index = i); if (i == 1) _showAd(); },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'الصلاة'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'أذكار'),
          BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: 'سبحة'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'قرآن'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'قبلة'),
        ],
      ),
    );
  }
}

// ---------- الصلاة ----------
class PrayerPage extends StatefulWidget { const PrayerPage({super.key}); @override State<PrayerPage> createState() => _PrayerPageState(); }
class _PrayerPageState extends State<PrayerPage> {
  Map<String, dynamic>? _times; String _status = 'جاري تحديد موقعك...'; String _next = '';
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      var pos = await Geolocator.getCurrentPosition();
      var res = await http.get(Uri.parse('https://api.aladhan.com/v1/timings/${DateTime.now().millisecondsSinceEpoch ~/ 1000}?latitude=${pos.latitude}&longitude=${pos.longitude}&method=5'));
      var data = jsonDecode(res.body)['data'];
      setState(() { _times = Map<String, dynamic>.from(data['timings']); _status = data['date']['hijri']['day'] + ' ' + data['date']['hijri']['month']['ar'] + ' ' + data['date']['hijri']['year'] + ' هـ'; });
    } catch (e) { setState(() => _status = 'تعذر جلب المواقيت، تأكد من النت والموقع'); }
  }
  @override Widget build(BuildContext context) {
    final names = {'Fajr':'الفجر','Sunrise':'الشروق','Dhuhr':'الظهر','Asr':'العصر','Maghrib':'المغرب','Isha':'العشاء'};
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.teal[800], borderRadius: BorderRadius.circular(20)), child: Column(children: [const Text('مواقيت الصلاة', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(_status, style: const TextStyle(color: Colors.white70)) ])),
        const SizedBox(height: 16),
        if (_times == null) const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator())),
        ...names.entries.map((e) => Card(child: ListTile(leading: const Icon(Icons.mosque, color: Colors.teal), title: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), trailing: Text((_times?[e.key] ?? '--').toString().substring(0,5), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))))),
        const SizedBox(height: 12),
        const Text('صدقة جارية على روحي وأبي وأمي - اللهم ارحمهم واغفر لهم', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}

// ---------- أذكار ----------
class AzkarPage extends StatelessWidget {
  const AzkarPage({super.key});
  @override Widget build(BuildContext context) {
    final azkar = [
      ['أذكار الصباح', 'اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور\n\nسبحان الله وبحمده 100 مرة\n\nأستغفر الله العظيم 100 مرة'],
      ['أذكار المساء', 'اللهم بك أمسينا وبك أصبحنا وبك نحيا وبك نموت وإليك المصير\n\nأعوذ بكلمات الله التامات من شر ما خلق 3 مرات\n\nبسم الله الذي لا يضر مع اسمه شيء 3 مرات'],
      ['أذكار النوم', 'باسمك اللهم أموت وأحيا\n\nاللهم قني عذابك يوم تبعث عبادك\n\nآية الكرسي'],
      ['أذكار بعد الصلاة', 'أستغفر الله 3 مرات\n\nاللهم أنت السلام ومنك السلام تباركت يا ذا الجلال والإكرام\n\nسبحان الله 33، الحمد لله 33، الله أكبر 33'],
      ['دعاء الاستغفار', 'اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك وأنا على عهدك ووعدك ما استطعت أعوذ بك من شر ما صنعت أبوء لك بنعمتك علي وأبوء بذنبي فاغفر لي فإنه لا يغفر الذنوب إلا أنت'],
    ];
    return ListView.builder(padding: const EdgeInsets.all(16), itemCount: azkar.length, itemBuilder: (c,i) => Card(child: ExpansionTile(title: Text(azkar[i][0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), children: [Padding(padding: const EdgeInsets.all(16), child: Text(azkar[i][1], textAlign: TextAlign.right, style: const TextStyle(fontSize: 17, height: 1.8)))])));
  }
}

// ---------- سبحة ----------
class SebhaPage extends StatefulWidget { const SebhaPage({super.key}); @override State<SebhaPage> createState() => _SebhaPageState(); }
class _SebhaPageState extends State<SebhaPage> {
  int _count = 0; int _total = 0; int _sel = 0;
  final _zekr = ['سبحان الله','الحمد لله','الله أكبر','لا إله إلا الله','أستغفر الله','اللهم صل على محمد'];
  @override Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      Wrap(spacing: 8, children: List.generate(_zekr.length, (i) => ChoiceChip(label: Text(_zekr[i]), selected: _sel==i, onSelected: (_) => setState((){_sel=i; _count=0;})))),
      const SizedBox(height: 30),
      Text(_zekr[_sel], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal)),
      const SizedBox(height: 20),
      Text('$_count', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold)),
      Text('الإجمالي: $_total', style: const TextStyle(color: Colors.grey
