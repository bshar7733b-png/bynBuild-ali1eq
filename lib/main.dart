import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
    };
    try {
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } catch (_) {}
    runApp(const AfdalNetApp());
  }, (_, __) {});
}

class AppColors {
  static const forestGreen = Color(0xFF1F4E23);
  static const sageGreen = Color(0xFF4E6B52);
  static const softGreenBorder = Color(0xFF6B8E4E);
  static const obsidian = Color(0xFF121413);
  static const charcoal = Color(0xFF262927);
  static const surfaceWhite = Color(0xFFF7F8F7);
  static const cardWhite = Color(0xFFFFFFFF);
}

class AfdalNetApp extends StatelessWidget {
  const AfdalNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شبكة الأفضل نت',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.forestGreen,
          primary: AppColors.forestGreen,
          secondary: AppColors.sageGreen,
          surface: AppColors.surfaceWhite,
        ),
        scaffoldBackgroundColor: AppColors.surfaceWhite,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const String portalUrl = 'http://172.20.0.1';
  static const String adminPhone = '967777003452';
  static const String supportPhone = '770281757';
  static const String devWhatsapp = '967773332124';
  static const String devInstagram =
      'https://www.instagram.com/sjn5t?gwpx=OTA0N2N1c250dGU3';

  final TextEditingController _cardController = TextEditingController();
  WebViewController? _webController;

  String _selectedSpeed = 'سرعة افتراضية 2 ميجا';
  bool _webReady = false;
  bool _webLoading = false;
  String? _webError;
  bool _isOnline = true;
  Timer? _netTimer;

  final List<String> _speeds = const [
    'سرعة افتراضية 2 ميجا',
    'سرعة متوسطة 4 ميجا',
    'سرعة عالية 6 ميجا',
    'سرعة قصوى 10 ميجا',
  ];

  final List<Map<String, String>> _packages = const [
    {'category': '200', 'time': 'مفتوح', 'balance': '650 ميجا', 'validity': '1 ايام'},
    {'category': '300', 'time': 'مفتوح', 'balance': '1 جيجا', 'validity': '2 ايام'},
    {'category': '500', 'time': 'مفتوح', 'balance': '1900 ميجا', 'validity': '5 ايام'},
    {'category': '1000', 'time': 'مفتوح', 'balance': '3.5 جيجا', 'validity': '10 يوم'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedCard();
    _startNetworkCheck();
  }

  Future<void> _loadSavedCard() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('last_card');
      if (saved != null && mounted) {
        _cardController.text = saved;
      }
    } catch (_) {}
  }

  void _startNetworkCheck() {
    _checkPortalReachability();
    _netTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      _checkPortalReachability();
    });
  }

  Future<void> _checkPortalReachability() async {
    try {
      final socket = await Socket.connect(
        '172.20.0.1',
        80,
        timeout: const Duration(seconds: 2),
      );
      socket.destroy();
      if (mounted && !_isOnline) {
        setState(() => _isOnline = true);
      }
    } catch (_) {
      if (mounted && _isOnline) {
        setState(() => _isOnline = false);
      }
    }
  }

  WebViewController? _ensureWebView({bool loadPortal = false}) {
    if (_webController != null) {
      if (loadPortal && !_webReady) {
        _webReady = true;
        try {
          _webController!.loadRequest(Uri.parse(portalUrl));
        } catch (_) {}
      }
      return _webController;
    }

    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) {
                setState(() {
                  _webLoading = true;
                  _webError = null;
                });
              }
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _webLoading = false);
            },
            onWebResourceError: (_) {
              if (mounted) {
                setState(() {
                  _webLoading = false;
                  _webError =
                      'تعذر الوصول إلى صفحة الشبكة ($portalUrl). تأكد من الاتصال بالشبكة المحلية.';
                });
              }
            },
          ),
        );
      _webController = controller;
      if (loadPortal) {
        _webReady = true;
        _webLoading = true;
        controller.loadRequest(Uri.parse(portalUrl));
      }
      return controller;
    } catch (_) {
      if (mounted) {
        setState(() {
          _webLoading = false;
          _webError = 'تعذر تهيئة متصفح الشبكة الداخلي على هذا الجهاز.';
        });
      }
      return null;
    }
  }

  void _openPortalTab() {
    setState(() => _index = 3);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ensureWebView(loadPortal: true);
      if (mounted) setState(() {});
    });
  }

  Future<void> _launchExternal(Uri uri, String failMsg) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failMsg)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failMsg)),
        );
      }
    }
  }

  Future<void> _submitCardLogin() async {
    final code = _cardController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال رمز البطاقة أولًا')),
      );
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_card', code);
    } catch (_) {}

    final controller = _ensureWebView(loadPortal: true);
    setState(() => _index = 3);

    if (controller == null) return;
    final jsCodeValue = jsonEncode(code);
    final js = '''
      (function() {
        const inputs = Array.from(document.querySelectorAll('input'));
        const target = inputs.find(i => !['hidden','submit','button','checkbox','radio'].includes((i.type||'').toLowerCase()));
        if (target) {
          target.focus();
          target.value = $jsCodeValue;
          target.dispatchEvent(new Event('input', {bubbles: true}));
          target.dispatchEvent(new Event('change', {bubbles: true}));
        }
        const form = target ? target.closest('form') : document.querySelector('form');
        const btn = document.querySelector('button[type="submit"], input[type="submit"], button');
        if (btn) btn.click();
        else if (form) form.submit();
      })();
    ''';

    Future.delayed(const Duration(milliseconds: 900), () async {
      if (!mounted || _webController == null) return;
      try {
        await _webController!.runJavaScript(js);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _netTimer?.cancel();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      _buildPricesTab(),
      _buildPointsTab(),
      _buildPortalTab(),
      _buildAboutTab(),
    ];

    return Scaffold(
      body: Column(
        children: [
          if (!_isOnline)
            Container(
              width: double.infinity,
              color: Colors.red.shade800,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: const SafeArea(
                bottom: false,
                child: Text(
                  'غير متصل ببوابة الشبكة (172.20.0.1) — يمكنك تصفح الأسعار ونقاط البيع أو الاتصال بالإدارة',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          Expanded(child: pages[_index]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          if (i == 3) {
            _openPortalTab();
          } else {
            setState(() => _index = i);
          }
        },
        backgroundColor: AppColors.cardWhite,
        indicatorColor: AppColors.forestGreen.withValues(alpha: 0.14),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments),
              label: 'الأسعار'),
          NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'نقاط البيع'),
          NavigationDestination(
              icon: Icon(Icons.wifi_tethering),
              selectedIcon: Icon(Icons.wifi),
              label: 'البوابة'),
          NavigationDestination(
              icon: Icon(Icons.info_outline),
              selectedIcon: Icon(Icons.info),
              label: 'المطور'),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner({required String title, String? subtitle}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.obsidian, AppColors.charcoal, AppColors.forestGreen],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: const Icon(Icons.router, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeaderBanner(
            title: 'شبكة الأفضل نت',
            subtitle: 'بوابة الدخول السريع • خدمة العملاء: $supportPhone',
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 0,
                  color: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(
                        color: AppColors.softGreenBorder.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'إختر سرعتك من هنا',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.forestGreen),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _speeds.map((s) {
                            final selected = s == _selectedSpeed;
                            return ChoiceChip(
                              label: Text(s,
                                  style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : AppColors.obsidian,
                                      fontSize: 12)),
                              selected: selected,
                              selectedColor: AppColors.obsidian,
                              backgroundColor: AppColors.surfaceWhite,
                              onSelected: (_) =>
                                  setState(() => _selectedSpeed = s),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _cardController,
                          decoration: InputDecoration(
                            hintText: 'ادخل رمز البطاقة هنا',
                            prefixIcon: const Icon(Icons.person,
                                color: AppColors.forestGreen),
                            filled: true,
                            fillColor: AppColors.surfaceWhite,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                  color: AppColors.softGreenBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                  color: AppColors.softGreenBorder
                                      .withValues(alpha: 0.6)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _submitCardLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.cardWhite,
                              foregroundColor: AppColors.obsidian,
                              side: const BorderSide(
                                  color: AppColors.softGreenBorder, width: 2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28)),
                            ),
                            icon: const Icon(Icons.chevron_left,
                                color: AppColors.forestGreen),
                            label: const Text('تسجيل الدخول',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _CircleActionButton(
                        label: 'الأسعار',
                        icon: Icons.payments,
                        onTap: () => setState(() => _index = 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CircleActionButton(
                        label: 'نقاط البيع',
                        icon: Icons.storefront,
                        onTap: () => setState(() => _index = 2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CircleActionButton(
                        label: 'الاشتراك',
                        icon: Icons.support_agent,
                        onTap: () => _launchExternal(
                          Uri.parse(
                              'https://wa.me/$adminPhone?text=${Uri.encodeComponent("مرحباً إدارة شبكة الأفضل نت، أرغب بالاشتراك.")}'),
                          'تعذر فتح واتساب',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  color: AppColors.obsidian,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تواصل مع إدارة الشبكة',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.forestGreen),
                                onPressed: () => _launchExternal(
                                  Uri.parse('https://wa.me/$adminPhone'),
                                  'تعذر فتح واتساب الإدارة',
                                ),
                                icon: const Icon(Icons.chat),
                                label: const Text('واتساب الإدارة'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(
                                      color: AppColors.softGreenBorder),
                                ),
                                onPressed: () => _launchExternal(
                                  Uri.parse('tel:$adminPhone'),
                                  'تعذر إجراء الاتصال',
                                ),
                                icon: const Icon(Icons.call),
                                label: const Text('اتصال بالمالك'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricesTab() {
    return Column(
      children: [
        _buildHeaderBanner(title: 'الأسعار', subtitle: 'باقات شبكة الأفضل نت'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.obsidian,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                      AppColors.sageGreen.withValues(alpha: 0.35)),
                  columns: const [
                    DataColumn(
                        label: Text('الفئة',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('الوقت',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('الرصيد',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('الصلاحية',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                  ],
                  rows: _packages.map((p) {
                    return DataRow(
                      cells: [
                        DataCell(Text(p['category']!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                        DataCell(Text(p['time']!,
                            style: const TextStyle(color: Colors.white70))),
                        DataCell(Text(p['balance']!,
                            style: const TextStyle(color: Colors.white))),
                        DataCell(Text(p['validity']!,
                            style: const TextStyle(color: Colors.white70))),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.forestGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _openPortalTab,
                icon: const Icon(Icons.login),
                label: const Text('الذهاب إلى تسجيل الدخول'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPointsTab() {
    return Column(
      children: [
        _buildHeaderBanner(
            title: 'نقاط البيع', subtitle: 'جميع البقالات المجاورة للشبكة'),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.obsidian,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.softGreenBorder),
                  ),
                  child: const Text(
                    'جميع البقالات المجاورة للشبكة معتمدة لبيع كروت شبكة الأفضل نت.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  color: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.forestGreen,
                      child: Icon(Icons.support_agent, color: Colors.white),
                    ),
                    title: const Text('خدمة العملاء والاستفسار عن أقرب نقطة'),
                    subtitle:
                        const Text('اتصال: 770281757 • واتساب: 967777003452'),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: AppColors.forestGreen),
                      onPressed: () => _launchExternal(
                          Uri.parse('tel:$supportPhone'), 'تعذر الاتصال'),
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: AppColors.softGreenBorder, width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => setState(() => _index = 0),
                    child: const Text('تسجيل الدخول',
                        style: TextStyle(
                            color: AppColors.obsidian,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortalTab() {
    final controller = _webController;
    return Column(
      children: [
        _buildHeaderBanner(title: 'صفحة الشبكة', subtitle: portalUrl),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.refresh, color: AppColors.forestGreen),
              onPressed: () {
                final c = _ensureWebView(loadPortal: true);
                if (c != null) c.reload();
              },
            ),
            IconButton(
              icon: const Icon(Icons.open_in_browser,
                  color: AppColors.forestGreen),
              onPressed: () =>
                  _launchExternal(Uri.parse(portalUrl), 'تعذر فتح المتصفح'),
            ),
          ],
        ),
        Expanded(
          child: _webError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off,
                            size: 48, color: AppColors.sageGreen),
                        const SizedBox.height(12),
                        Text(_webError!, textAlign: TextAlign.center),
                        const SizedBox.height(12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: AppColors.forestGreen),
                          onPressed: () {
                            setState(() {
                              _webError = null;
                              _webLoading = true;
                            });
                            final c = _ensureWebView(loadPortal: false);
                            c?.loadRequest(Uri.parse(portalUrl));
                          },
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                )
              : controller == null
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.forestGreen))
                  : Stack(
                      children: [
                        WebViewWidget(controller: controller),
                        if (_webLoading)
                          const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.forestGreen)),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildAboutTab() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeaderBanner(
            title: 'المطور والإدارة', subtitle: 'BASHAR • شبكة الأفضل نت'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                elevation: 0,
                color: AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.verified_user,
                          color: AppColors.forestGreen),
                      title: Text('اسم المطور'),
                      subtitle: Text('BASHAR'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading:
                          const Icon(Icons.chat, color: AppColors.forestGreen),
                      title: const Text('تواصل مع المطور عبر واتساب'),
                      subtitle: const Text('+967773332124'),
                      onTap: () => _launchExternal(
                        Uri.parse('https://wa.me/$devWhatsapp'),
                        'تعذر فتح واتساب المطور',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.camera_alt,
                          color: AppColors.forestGreen),
                      title: const Text('تواصل مع المطور عبر إنستغرام'),
                      subtitle: const Text('@sjn5t'),
                      onTap: () => _launchExternal(
                        Uri.parse(devInstagram),
                        'تعذر فتح إنستغرام',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: AppColors.obsidian,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          const Icon(Icons.support_agent, color: Colors.white),
                      title: const Text('واتساب إدارة الشبكة',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('967777003452',
                          style: TextStyle(color: Colors.white70)),
                      onTap: () => _launchExternal(
                        Uri.parse('https://wa.me/$adminPhone'),
                        'تعذر فتح واتساب الإدارة',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.call, color: Colors.white),
                      title: const Text('اتصال بصاحب الشبكة',
                          style: TextStyle(color: Colors.white)),
                      subtitle: const Text('967777003452',
                          style: TextStyle(color: Colors.white70)),
                      onTap: () => _launchExternal(
                        Uri.parse('tel:$adminPhone'),
                        'تعذر إجراء الاتصال',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.softGreenBorder, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.forestGreen, size: 22),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.obsidian)),
          ],
        ),
      ),
    );
  }
}
