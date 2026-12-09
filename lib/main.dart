import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  final bool isDark = prefs.getBool('is_dark') ?? false;
  final bool isLargeFont = prefs.getBool('is_large_font') ?? false;

  runApp(VoteApp(
    seenOnboarding: seenOnboarding,
    initialDark: isDark,
    initialLargeFont: isLargeFont,
  ));
}

class VoteApp extends StatefulWidget {
  final bool seenOnboarding;
  final bool initialDark;
  final bool initialLargeFont;

  const VoteApp({
    super.key,
    required this.seenOnboarding,
    required this.initialDark,
    required this.initialLargeFont,
  });

  @override
  State<VoteApp> createState() => _VoteAppState();
}

class _VoteAppState extends State<VoteApp> {
  late bool _isDark;
  late bool _isLargeFont;

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialDark;
    _isLargeFont = widget.initialLargeFont;
  }

  void _updateTheme(bool dark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', dark);
    setState(() => _isDark = dark);
  }

  void _updateFontSize(bool large) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_large_font', large);
    setState(() => _isLargeFont = large);
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = _isDark ? ThemeData.dark() : ThemeData.light();
    return MaterialApp(
      title: 'ভোট',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006A4E),
          brightness: _isDark ? Brightness.dark : Brightness.light,
        ),
        textTheme: GoogleFonts.hindSiliguriTextTheme(baseTheme.textTheme).apply(
          fontSizeFactor: _isLargeFont ? 1.15 : 1.0,
        ),
      ),
      home: widget.seenOnboarding
          ? HomeScreen(
              isDark: _isDark,
              isLargeFont: _isLargeFont,
              onThemeChanged: _updateTheme,
              onFontSizeChanged: _updateFontSize,
            )
          : OnboardingScreen(
              onFinish: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('seen_onboarding', true);
              },
              isDark: _isDark,
              isLargeFont: _isLargeFont,
              onThemeChanged: _updateTheme,
              onFontSizeChanged: _updateFontSize,
            ),
    );
  }
}

// ==================== ৩ ধাপের নির্দেশিকা স্লাইড ====================
class SlideItem {
  final IconData icon;
  final String title;
  final String desc;

  const SlideItem({
    required this.icon,
    required this.title,
    required this.desc,
  });
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;
  final bool isDark;
  final bool isLargeFont;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onFontSizeChanged;

  const OnboardingScreen({
    super.key,
    required this.onFinish,
    required this.isDark,
    required this.isLargeFont,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<SlideItem> _slides = const [
    SlideItem(
      icon: Icons.upload_file_rounded,
      title: '১. ডেটা বা জেসন যুক্ত করুন',
      desc:
          'প্রথমে ওপরে ডানপাশের "+ ডেটা / জেসন" বাটনে চাপ দিয়ে আপনার ওয়ার্ডের পুরুষ ও মহিলার জেসন কোড পেস্ট করুন বা ফাইল আপলোড করুন।',
    ),
    SlideItem(
      icon: Icons.search_rounded,
      title: '২. দ্রুত নাম ও সিরিয়াল খুঁজুন',
      desc:
          'সার্চ বারে ভোটারের নাম, পিতার নাম বা বাড়ির নাম লিখলেই মুহূর্তেই তার ক্রমিক নম্বর ও পৃষ্ঠা নম্বর চলে আসবে।',
    ),
    SlideItem(
      icon: Icons.check_circle_outline_rounded,
      title: '৩. কার্ড বিতরণ হিসাব রাখুন',
      desc:
          'কার্ড দেওয়া হয়ে গেলে "কার্ড দেওয়া হয়েছে" বাটনে চাপ দিয়ে টিক দিয়ে রাখুন। ইন্টারনেট ছাড়াই এটি ১০০% কাজ করবে।',
    ),
  ];

  void _goHome() {
    widget.onFinish();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          isDark: widget.isDark,
          isLargeFont: widget.isLargeFont,
          onThemeChanged: widget.onThemeChanged,
          onFontSizeChanged: widget.onFontSizeChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _goHome,
                child: const Text('এড়িয়ে যান', style: TextStyle(fontSize: 16)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (idx) => setState(() => _currentIndex = idx),
                itemBuilder: (context, idx) {
                  final item = _slides[idx];
                  return Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF006A4E).withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 80,
                            color: const Color(0xFF006A4E),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item.desc,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 17, height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (idx) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == idx ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentIndex == idx
                        ? const Color(0xFF006A4E)
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006A4E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (_currentIndex < _slides.length - 1) {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _goHome();
                    }
                  },
                  child: Text(
                    _currentIndex == _slides.length - 1
                        ? 'শুরু করুন'
                        : 'পরবর্তী',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== ভোটার মডেল ====================
class Voter {
  final String id;
  final String ward;
  final String gender;
  final String serial;
  final String page;
  final String name;
  final String voterNo;
  final String guardian;
  final String mother;
  final String profession;
  final String dob;
  final String address;
  bool delivered;

  Voter({
    required this.id,
    required this.ward,
    required this.gender,
    required this.serial,
    required this.page,
    required this.name,
    required this.voterNo,
    required this.guardian,
    required this.mother,
    required this.profession,
    required this.dob,
    required this.address,
    this.delivered = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ward': ward,
        'gender': gender,
        'serial': serial,
        'page': page,
        'name': name,
        'voterNo': voterNo,
        'guardian': guardian,
        'mother': mother,
        'profession': profession,
        'dob': dob,
        'address': address,
        'delivered': delivered,
      };

  factory Voter.fromJson(Map<String, dynamic> json,
      {String defaultWard = '', String defaultGender = 'male'}) {
    final serialVal = (json['serial'] ??
            json['ক্রমিক'] ??
            json['ক্রমিক_নং'] ??
            json['sl'] ??
            '')
        .toString();
    final pageVal =
        (json['page'] ?? json['পৃষ্ঠা'] ?? json['পৃষ্ঠা_নং'] ?? '').toString();
    final wardVal =
        (json['ward'] ?? json['ওয়ার্ড'] ?? defaultWard).toString().trim();
    final genderVal =
        (json['gender'] ?? defaultGender).toString().toLowerCase();

    return Voter(
      id: json['id']?.toString() ??
          '${wardVal}_${genderVal}_${serialVal}_${json['voterNo'] ?? json['name']}',
      ward: wardVal,
      gender: (genderVal == 'female' || genderVal == 'মহিলা') ? 'female' : 'male',
      serial: serialVal,
      page: pageVal,
      name: (json['name'] ?? json['নাম'] ?? '').toString(),
      voterNo:
          (json['voterNo'] ?? json['ভোটার_নং'] ?? json['nid'] ?? '').toString(),
      guardian: (json['guardian'] ??
              json['father'] ??
              json['husband'] ??
              json['পিতা'] ??
              json['স্বামী'] ??
              '')
          .toString(),
      mother: (json['mother'] ?? json['মাতা'] ?? '').toString(),
      profession: (json['profession'] ?? json['পেশা'] ?? '').toString(),
      dob: (json['dob'] ?? json['জন্ম_তারিখ'] ?? '').toString(),
      address: (json['address'] ?? json['ঠিকানা'] ?? '').toString(),
      delivered: json['delivered'] == true,
    );
  }
}

// ==================== সংখ্যা রূপান্তর (ইংরেজি <-> বাংলা) ====================
String toBanglaDigits(String input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  String out = input;
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], bn[i]);
  }
  return out;
}

String normalizeSearchText(String input) {
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  String out = input.toLowerCase().trim();
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(bn[i], en[i]);
  }
  return out;
}

// ==================== মূল হোম স্ক্রিন ====================
class HomeScreen extends StatefulWidget {
  final bool isDark;
  final bool isLargeFont;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onFontSizeChanged;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.isLargeFont,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Voter> _allVoters = [];
  String _selectedGender = 'all';
  bool _pendingOnly = false;
  final TextEditingController _wardFilterController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVoters();
  }

  Future<void> _loadVoters() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString('voters_data_v1');
    if (rawData != null && rawData.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(rawData);
      setState(() {
        _allVoters = decoded.map((e) => Voter.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveVoters() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        jsonEncode(_allVoters.map((v) => v.toJson()).toList());
    await prefs.setString('voters_data_v1', encoded);
  }

  List<Voter> get _filteredVoters {
    final wardQuery = normalizeSearchText(_wardFilterController.text);
    final query = normalizeSearchText(_searchController.text);
    final queryTokens =
        query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    return _allVoters.where((v) {
      if (_selectedGender != 'all' && v.gender != _selectedGender) {
        return false;
      }
      if (_pendingOnly && v.delivered) {
        return false;
      }
      if (wardQuery.isNotEmpty) {
        final vWard = normalizeSearchText(v.ward);
        if (vWard != wardQuery && !vWard.contains(wardQuery)) {
          return false;
        }
      }
      if (queryTokens.isNotEmpty) {
        final combined = normalizeSearchText(
          '${v.serial}${v.name} ${v.guardian}${v.mother} ${v.address}${v.voterNo}',
        );
        for (final token in queryTokens) {
          if (!combined.contains(token)) return false;
        }
      }
      return true;
    }).toList();
  }

  void _openImportDialog() {
    final TextEditingController wardInputCtrl =
        TextEditingController(text: _wardFilterController.text);
    final TextEditingController jsonPasteCtrl = TextEditingController();
    int maleCount = 0;
    int femaleCount = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> processJsonContent(
                String rawJson, String gender) async {
              final wardText = wardInputCtrl.text.trim();
              if (wardText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('অনুগ্রহ করে আগে ওয়ার্ড নম্বর লিখুন!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              if (rawJson.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('আগে জেসন (JSON) লেখাটি পেস্ট করুন!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                // যদি কোড ব্লকের ```json ... ``` চিহ্ন থাকে তা পরিষ্কার করা
                String cleaned = rawJson.trim();
                if (cleaned.startsWith('```json')) {
                  cleaned = cleaned.substring(7);
                } else if (cleaned.startsWith('```')) {
                  cleaned = cleaned.substring(3);
                }
                if (cleaned.endsWith('```')) {
                  cleaned = cleaned.substring(0, cleaned.length - 3);
                }
                cleaned = cleaned.trim();

                final dynamic parsed = jsonDecode(cleaned);
                List<dynamic> list = [];
                if (parsed is List) {
                  list = parsed;
                } else if (parsed is Map && parsed['voters'] is List) {
                  list = parsed['voters'];
                }

                final imported = list
                    .map((item) => Voter.fromJson(
                          Map<String, dynamic>.from(item),
                          defaultWard: wardText,
                          defaultGender: gender,
                        ))
                    .toList();

                setState(() {
                  _allVoters.removeWhere(
                      (v) => v.ward == wardText && v.gender == gender);
                  _allVoters.addAll(imported);
                });
                await _saveVoters();

                setModalState(() {
                  jsonPasteCtrl.clear();
                  if (gender == 'male') {
                    maleCount = imported.length;
                  } else {
                    femaleCount = imported.length;
                  }
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${toBanglaDigits(imported.length.toString())} জন ${gender == 'male' ? 'পুরুষ' : 'মহিলা'} ভোটার যুক্ত হয়েছে!'),
                      backgroundColor: const Color(0xFF006A4E),
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('সঠিক জেসন (JSON) কোড পেস্ট করুন!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            Future<void> pickFileAndImport(String gender) async {
              final wardText = wardInputCtrl.text.trim();
              if (wardText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('অনুগ্রহ করে আগে ওয়ার্ড নম্বর লিখুন!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['json'],
              );

              if (result != null && result.files.single.path != null) {
                final file = File(result.files.single.path!);
                final content = await file.readAsString();
                await processJsonContent(content, gender);
              }
            }

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ডেটা / জেসন যুক্ত করুন',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '১. ওয়ার্ড নম্বর লিখুন (বাধ্যতামূলক)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: wardInputCtrl,
                    decoration: InputDecoration(
                      hintText: 'যেমন: ৮ বা ৯',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '২. সরাসরি জেসন কোড পেস্ট করুন',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final data = await Clipboard.getData('text/plain');
                          if (data?.text != null) {
                            setModalState(() {
                              jsonPasteCtrl.text = data!.text!;
                            });
                          }
                        },
                        icon: const Icon(Icons.paste, size: 16),
                        label: const Text('পেস্ট করুন'),
                      ),
                    ],
                  ),
                  TextField(
                    controller: jsonPasteCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'এখানে কপি করা [ { "serial": ... } ] পেস্ট করুন...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006A4E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              processJsonContent(jsonPasteCtrl.text, 'male'),
                          icon: const Icon(Icons.male, size: 20),
                          label: Text(
                            maleCount > 0
                                ? 'পুরুষ যুক্ত (${toBanglaDigits(maleCount.toString())})'
                                : 'পুরুষ হিসেবে সেভ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB01E68),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              processJsonContent(jsonPasteCtrl.text, 'female'),
                          icon: const Icon(Icons.female, size: 20),
                          label: Text(
                            femaleCount > 0
                                ? 'মহিলা যুক্ত (${toBanglaDigits(femaleCount.toString())})'
                                : 'মহিলা হিসেবে সেভ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text(
                    'অথবা ফোন থেকে .json ফাইল নির্বাচন করুন:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pickFileAndImport('male'),
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('পুরুষ ফাইল'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pickFileAndImport('female'),
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('মহিলা ফাইল'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade800,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('সম্পন্ন',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSettingsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          voters: _allVoters,
          isDark: widget.isDark,
          isLargeFont: widget.isLargeFont,
          onThemeChanged: widget.onThemeChanged,
          onFontSizeChanged: widget.onFontSizeChanged,
          onVotersUpdated: (updatedList) async {
            setState(() => _allVoters = updatedList);
            await _saveVoters();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredVoters;
    final totalCount = _allVoters.length;
    final deliveredCount = _allVoters.where((v) => v.delivered).length;
    final pendingCount = totalCount - deliveredCount;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        title: const Text(
          'ভোটার স্লিপ ও সিরিয়াল ফাইন্ডার',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: const Color(0xFFF42A41),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _openImportDialog,
            icon: const Icon(Icons.add, size: 18),
            label: const Text(
              'ডেটা / জেসন',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: 'সেটিংস',
            icon: const Icon(Icons.settings),
            onPressed: _openSettingsScreen,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _wardFilterController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'ওয়ার্ড নম্বর দিন (ঐচ্ছিক)',
                          hintText: 'যেমন: ৮ বা ৯',
                          isDense: true,
                          prefixIcon: const Icon(Icons.location_on_outlined),
                          suffixIcon: _wardFilterController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _wardFilterController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('শুধু বাকি'),
                      selected: _pendingOnly,
                      selectedColor: Colors.orange.shade200,
                      onSelected: (val) => setState(() => _pendingOnly = val),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildGenderTab('all', 'সকল', Icons.people),
                    const SizedBox(width: 8),
                    _buildGenderTab('male', 'পুরুষ', Icons.male),
                    const SizedBox(width: 8),
                    _buildGenderTab('female', 'মহিলা', Icons.female),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'নাম, পিতা, বাড়ি বা সিরিয়াল দিয়ে খুঁজুন...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: widget.isDark
                        ? Colors.grey.shade800
                        : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _allVoters.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open_rounded,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          const Text(
                            'এখনো কোনো ভোটার তালিকা যুক্ত করা হয়নি',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'ওপরে ডানপাশের "+ ডেটা / জেসন" বাটনে চাপ দিয়ে সরাসরি জেসন কোড পেস্ট করুন অথবা ফাইল আপলোড করুন।',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'কোনো ভোটার খুঁজে পাওয়া যায়নি',
                          style: TextStyle(fontSize: 17),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final voter = filtered[index];
                          return _buildVoterCard(voter);
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xFF006A4E),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'মোট ভোটার: ${toBanglaDigits(totalCount.toString())}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  'বিতরণ: ${toBanglaDigits(deliveredCount.toString())}',
                  style: const TextStyle(
                      color: Colors.lightGreenAccent,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'বাকি: ${toBanglaDigits(pendingCount.toString())}',
                  style: const TextStyle(
                      color: Colors.amberAccent, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderTab(String key, String label, IconData icon) {
    final bool isSelected = _selectedGender == key;
    Color activeColor = const Color(0xFF006A4E);
    if (key == 'female') activeColor = const Color(0xFFB01E68);

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = key),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor
                : (widget.isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : null,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoterCard(Voter v) {
    final bool isMale = v.gender == 'male';
    final Color badgeColor =
        isMale ? const Color(0xFF006A4E) : const Color(0xFFB01E68);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: v.delivered ? Colors.green : badgeColor.withOpacity(0.35),
          width: v.delivered ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF42A41),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ক্রমিক নম্বর: #${toBanglaDigits(v.serial)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (v.page.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'পৃষ্ঠা: ${toBanglaDigits(v.page)}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    if (v.ward.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: badgeColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'ওয়ার্ড ${toBanglaDigits(v.ward)}',
                          style: TextStyle(
                            color: badgeColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const Divider(height: 16),
            Text(
              'নাম: ${v.name}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (v.guardian.isNotEmpty)
              Text('পিতা / স্বামী: ${v.guardian}',
                  style: const TextStyle(fontSize: 15)),
            if (v.mother.isNotEmpty)
              Text('মাতা: ${v.mother}', style: const TextStyle(fontSize: 15)),
            if (v.address.isNotEmpty)
              Text('ঠিকানা: ${v.address}',
                  style: const TextStyle(fontSize: 15)),
            if (v.voterNo.isNotEmpty)
              Text('ভোটার নং: ${toBanglaDigits(v.voterNo)}',
                  style: const TextStyle(fontSize: 14)),
            if (v.profession.isNotEmpty || v.dob.isNotEmpty)
              Text(
                'পেশা ও জন্ম: ${v.profession}${v.profession.isNotEmpty && v.dob.isNotEmpty ? ' | ' : ''}${toBanglaDigits(v.dob)}',
                style: const TextStyle(fontSize: 14),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        v.delivered ? Colors.green : Colors.grey.shade200,
                    foregroundColor:
                        v.delivered ? Colors.white : Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    setState(() => v.delivered = !v.delivered);
                    await _saveVoters();
                  },
                  icon: Icon(v.delivered
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked),
                  label: Text(
                    v.delivered ? 'বিতরণ সম্পন্ন' : 'কার্ড দেওয়া হয়েছে',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isMale ? 'পুরুষ' : 'মহিলা',
                    style: const TextStyle(
                      color: Colors.white,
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

// ==================== সেটিংস স্ক্রিন ====================
class SettingsScreen extends StatefulWidget {
  final List<Voter> voters;
  final bool isDark;
  final bool isLargeFont;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onFontSizeChanged;
  final ValueChanged<List<Voter>> onVotersUpdated;

  const SettingsScreen({
    super.key,
    required this.voters,
    required this.isDark,
    required this.isLargeFont,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
    required this.onVotersUpdated,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _dark;
  late bool _largeFont;
  bool _githubCopied = false;

  final String _aiPromptGuide = '''আমার দেওয়া ভোটার তালিকার PDF ফাইলটি থেকে প্রতিটি পাতার আসল পৃষ্ঠা নম্বর (page) এবং প্রতিটি ভোটারের আসল ক্রমিক নম্বর (serial) বের করে নিচের JSON ফরম্যাটে একটি ফাইল তৈরি করে দিন:

[
  {
    "serial": "২৩১",
    "page": "৮",
    "name": "নিবারণ জলদাস",
    "voterNo": "১৫০২১২১৯১৮১৫",
    "guardian": "হর কুমার জলদাস",
    "mother": "শিউলি বালা জলদাস",
    "profession": "ব্যবসা",
    "dob": "১৫/০৬/১৯৫৭",
    "address": "জলদাস বাড়ী, পশ্চিম মায়ানী, মিরশরাই, চট্টগ্রাম"
  }
]''';

  @override
  void initState() {
    super.initState();
    _dark = widget.isDark;
    _largeFont = widget.isLargeFont;
  }

  Future<void> _openFacebookPage() async {
    final Uri fbAppUri = Uri.parse(
        'fb://facewebmodal/f?href=[https://www.facebook.com/Officialahm](https://www.facebook.com/Officialahm)');
    final Uri webUri = Uri.parse('[https://www.facebook.com/Officialahm](https://www.facebook.com/Officialahm)');

    try {
      if (await canLaunchUrl(fbAppUri)) {
        await launchUrl(fbAppUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _exportBackup() async {
    if (widget.voters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ব্যাকআপ নেওয়ার মতো কোনো তথ্য নেই!')),
      );
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/vote_backup.json');
    final encoded = jsonEncode(widget.voters.map((v) => v.toJson()).toList());
    await file.writeAsString(encoded);
    await Share.shareXFiles([XFile(file.path)], text: 'ভোট অ্যাপ ব্যাকআপ ফাইল');
  }

  Future<void> _importBackup() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result != null && result.files.single.path != null) {
      try {
        final file = File(result.files.single.path!);
        final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
        final restored = decoded.map((e) => Voter.fromJson(e)).toList();
        widget.onVotersUpdated(restored);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ব্যাকআপ ফাইল সফলভাবে চালু হয়েছে!'),
              backgroundColor: Color(0xFF006A4E),
            ),
          );
        }
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('সঠিক ব্যাকআপ ফাইল নির্বাচন করুন!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('সতর্কবার্তা! আপনি কি নিশ্চিত?'),
        content: const Text(
          'এটি করলে সংরক্ষিত সব ওয়ার্ডের ভোটার তালিকা ও কার্ড বিতরণের হিসাব চিরতরে মুছে যাবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('না, বাতিল করুন'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              widget.onVotersUpdated([]);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('সব তথ্য মুছে ফেলা হয়েছে।')),
              );
            },
            child: const Text('হ্যাঁ, মুছে ফেলুন'),
          ),
        ],
      ),
    );
  }

  void _confirmResetDelivery() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('বিতরণ হিসাব রিসেট'),
        content: const Text(
          'ভোটার তালিকা ঠিক রেখে শুধু "বিতরণ সম্পন্ন" টিক চিহ্নগুলো মুছে ফেলতে চান?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              for (final v in widget.voters) {
                v.delivered = false;
              }
              widget.onVotersUpdated(List.from(widget.voters));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('বিতরণ হিসাব রিসেট করা হয়েছে।')),
              );
            },
            child: const Text('হ্যাঁ, রিসেট করুন'),
          ),
        ],
      ),
    );
  }

  void _showJsonGuideDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('জেসন (JSON) তৈরির নির্দেশিকা'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'নিচের লেখাটি কপি করে এআই (AI)-কে দিন এবং সাথে আপনার ওয়ার্ডের পুরুষ বা মহিলার PDF ফাইলটি আপলোড করুন:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _aiPromptGuide,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বন্ধ করুন'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006A4E),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _aiPromptGuide));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('নির্দেশিকা কপি হয়েছে! এখন AI-কে পেস্ট করুন।'),
                  backgroundColor: Color(0xFF006A4E),
                ),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('প্রম্পট কপি করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        title: const Text('সেটিংস ও ব্যবস্থাপনা'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text('থিম ও ডিসপ্লে',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('রাতের মোড (ডার্ক থিম)'),
                  subtitle: const Text('রাতে বা কম আলোতে ব্যবহারের জন্য'),
                  value: _dark,
                  onChanged: (val) {
                    setState(() => _dark = val);
                    widget.onThemeChanged(val);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('বড় লেখা (ফন্ট সাইজ)'),
                  subtitle: const Text('নাম ও ক্রমিক নম্বর আরও বড় করে দেখতে'),
                  value: _largeFont,
                  onChanged: (val) {
                    setState(() => _largeFont = val);
                    widget.onFontSizeChanged(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('ব্যাকআপ ও নির্দেশিকা',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline, color: Colors.teal),
                  title: const Text('জেসন ফরম্যাট ও এআই নির্দেশিকা'),
                  subtitle: const Text('পিডিএফ থেকে জেসন বানানোর প্রম্পট কপি করুন'),
                  onTap: _showJsonGuideDialog,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share, color: Colors.blue),
                  title: const Text('কাজের ব্যাকআপ শেয়ার / সেভ করুন'),
                  subtitle: const Text('বিতরণ হিসাবসহ ফাইল সংরক্ষণ করুন'),
                  onTap: _exportBackup,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore, color: Colors.green),
                  title: const Text('ব্যাকআপ ফাইল চালু করুন'),
                  subtitle: const Text('পূর্বে সেভ করা ব্যাকআপ ফাইল লোড করুন'),
                  onTap: _importBackup,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('ডেটা মুছুন ও রিসেট',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.refresh, color: Colors.orange),
                  title: const Text('বিতরণ হিসাব রিসেট করুন'),
                  subtitle: const Text('শুধু টিক চিহ্নগুলো মুছে নতুন করে শুরু করুন'),
                  onTap: _confirmResetDelivery,
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    'সব তথ্য স্থায়ীভাবে মুছুন',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('নতুন নির্বাচনের আগে পুরনো তালিকা মুছতে'),
                  onTap: _confirmDeleteAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('অ্যাপ সম্পর্কে',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ভোট — ভোটার স্লিপ ও সিরিয়াল ফাইন্ডার',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('ভার্সন: ১.০.০'),
                  const SizedBox(height: 8),
                  const Text(
                    'সুরক্ষা ও গোপনীয়তা: এই অ্যাপটি সম্পূর্ণ অফলাইনে কাজ করে। আপনার আপলোড করা কোনো ভোটার তালিকা ইন্টারনেট বা সার্ভারে পাঠানো হয় না— সব তথ্য শুধুমাত্র আপনার ফোনেই সুরক্ষিত থাকে।',
                  ),
                  const Divider(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1877F2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _openFacebookPage,
                      icon: const Icon(Icons.facebook, size: 22),
                      label: const Text(
                        'সার্বিক সহযোগিতায়: AHM',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006A4E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(
                            text: '[https://github.com/NillBroun/VOTE/releases](https://github.com/NillBroun/VOTE/releases)'));
                        setState(() => _githubCopied = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ডাউনলোড লিংক কপি হয়েছে!'),
                            backgroundColor: Color(0xFF006A4E),
                          ),
                        );
                      },
                      icon: Icon(
                        _githubCopied ? Icons.check_circle : Icons.copy_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _githubCopied
                            ? 'ডাউনলোড লিংক কপি হয়েছে ✓'
                            : 'ডাউনলোড করার জন্য গিটহাব লিংক কপি করুন',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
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
