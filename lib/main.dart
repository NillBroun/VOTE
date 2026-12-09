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
          ? FolderHomeScreen(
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
      icon: Icons.create_new_folder_rounded,
      title: '১. আপনার ওয়ার্ড বা ভোটারদের জন্য ফোল্ডার তৈরি করুন',
      desc:
          'হোম স্ক্রিনের নিচে গোল "+" বাটনে চাপ দিয়ে ফোল্ডারের নাম লিখুন। ভেতরে স্বয়ংক্রিয়ভাবে পুরুষ ও মহিলা দুটি অংশ তৈরি হয়ে যাবে।',
    ),
    SlideItem(
      icon: Icons.upload_file_rounded,
      title: '২. ধাপে ধাপে জেসন ফাইল আপলোড করুন',
      desc:
          'ফোল্ডারের ভেতরে "আপনার জেসন ফাইল আপলোড করুন" বাটনে চাপ দিয়ে পুরুষ বা মহিলা নির্বাচন করুন এবং ধাপে ধাপে ডেটা যুক্ত করুন।',
    ),
    SlideItem(
      icon: Icons.search_rounded,
      title: '৩. হোম স্ক্রিন থেকেই সরাসরি খুঁজুন',
      desc:
          'হোম স্ক্রিনের সার্চ বারে নাম, পিতা বা সিরিয়াল লিখলেই মুহূর্তেই তথ্য চলে আসবে। কার্ড দেওয়া হলে টিক দিয়ে রাখুন— ১০০% অফলাইনে চলবে।',
    ),
  ];

  void _goHome() {
    widget.onFinish();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FolderHomeScreen(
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
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item.desc,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, height: 1.5),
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

// ==================== সংখ্যা রূপান্তর ও সর্টিং হেল্পার ====================
String toBanglaDigits(String input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  String out = input;
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], bn[i]);
  }
  return out;
}

String toEnglishDigits(String input) {
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  String out = input;
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(bn[i], en[i]);
  }
  return out;
}

String normalizeSearchText(String input) {
  return toEnglishDigits(input).toLowerCase().trim();
}

int parseSerialNumber(String serial) {
  final digitsOnly = toEnglishDigits(serial).replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digitsOnly) ?? 999999999;
}

// ==================== ডেটা মডেল (ফোল্ডার ও ভোটার) ====================
class Voter {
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

  bool get isBlank =>
      name.trim().isEmpty &&
      voterNo.trim().isEmpty &&
      guardian.trim().isEmpty &&
      address.trim().isEmpty;

  Map<String, dynamic> toJson() => {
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

  factory Voter.fromJson(Map<String, dynamic> json) {
    final serialVal = (json['serial'] ??
            json['ক্রমিক'] ??
            json['ক্রমিক_নং'] ??
            json['sl'] ??
            '')
        .toString()
        .trim();
    final pageVal = (json['page'] ?? json['পৃষ্ঠা'] ?? json['পৃষ্ঠা_নং'] ?? '')
        .toString()
        .trim();
    final voterNoVal = (json['voterNo'] ?? json['ভোটার_নং'] ?? json['nid'] ?? '')
        .toString()
        .trim();
    final nameVal = (json['name'] ?? json['নাম'] ?? '').toString().trim();

    return Voter(
      serial: serialVal,
      page: pageVal,
      name: nameVal,
      voterNo: voterNoVal,
      guardian: (json['guardian'] ??
              json['father'] ??
              json['husband'] ??
              json['পিতা'] ??
              json['স্বামী'] ??
              '')
          .toString()
          .trim(),
      mother: (json['mother'] ?? json['মাতা'] ?? '').toString().trim(),
      profession: (json['profession'] ?? json['পেশা'] ?? '').toString().trim(),
      dob: (json['dob'] ?? json['জন্ম_তারিখ'] ?? '').toString().trim(),
      address: (json['address'] ?? json['ঠিকানা'] ?? '').toString().trim(),
      delivered: json['delivered'] == true,
    );
  }
}

class WardFolder {
  final String id;
  String title;
  List<Voter> maleVoters;
  List<Voter> femaleVoters;

  WardFolder({
    required this.id,
    required this.title,
    required this.maleVoters,
    required this.femaleVoters,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'maleVoters': maleVoters.map((v) => v.toJson()).toList(),
        'femaleVoters': femaleVoters.map((v) => v.toJson()).toList(),
      };

  factory WardFolder.fromJson(Map<String, dynamic> json) {
    final folder = WardFolder(
      id: json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: (json['title'] ?? 'ফোল্ডার').toString(),
      maleVoters: (json['maleVoters'] as List<dynamic>? ?? [])
          .map((e) => Voter.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      femaleVoters: (json['femaleVoters'] as List<dynamic>? ?? [])
          .map((e) => Voter.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
    folder.sortAndDeduplicate();
    return folder;
  }

  void sortAndDeduplicate() {
    maleVoters = _cleanAndSort(maleVoters);
    femaleVoters = _cleanAndSort(femaleVoters);
  }

  static List<Voter> _cleanAndSort(List<Voter> list) {
    final Map<String, Voter> uniqueMap = {};
    for (final v in list) {
      final int numSerial = parseSerialNumber(v.serial);
      final String key = numSerial != 999999999
          ? 's_$numSerial'
          : 'raw_${v.serial}_${v.voterNo}_${v.name}';
      if (uniqueMap.containsKey(key)) {
        final existing = uniqueMap[key]!;
        v.delivered = existing.delivered || v.delivered;
      }
      uniqueMap[key] = v;
    }
    final result = uniqueMap.values.toList();
    result.sort((a, b) =>
        parseSerialNumber(a.serial).compareTo(parseSerialNumber(b.serial)));
    return result;
  }
}

class GlobalVoterMatch {
  final WardFolder folder;
  final String gender;
  final Voter voter;

  GlobalVoterMatch({
    required this.folder,
    required this.gender,
    required this.voter,
  });
}

// ==================== ১. হোম স্ক্রিন: সরাসরি সার্চ বার + ক্রম অনুযায়ী ফোল্ডার ====================
class FolderHomeScreen extends StatefulWidget {
  final bool isDark;
  final bool isLargeFont;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onFontSizeChanged;

  const FolderHomeScreen({
    super.key,
    required this.isDark,
    required this.isLargeFont,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<FolderHomeScreen> createState() => _FolderHomeScreenState();
}

class _FolderHomeScreenState extends State<FolderHomeScreen> {
  List<WardFolder> _folders = [];
  final TextEditingController _wardFilterCtrl = TextEditingController();
  final TextEditingController _voterSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString('vote_folders_v3');
    if (raw != null && raw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(raw);
      setState(() {
        _folders = decoded
            .map((e) => WardFolder.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      });
    }
  }

  Future<void> _saveFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_folders.map((f) => f.toJson()).toList());
    await prefs.setString('vote_folders_v3', encoded);
  }

  // ওয়ার্ড ফিল্টার অনুযায়ী ফোল্ডারগুলো ফিল্টার করা
  List<WardFolder> get _matchingFolders {
    final wQuery = normalizeSearchText(_wardFilterCtrl.text);
    if (wQuery.isEmpty) return _folders;
    return _folders
        .where((f) => normalizeSearchText(f.title).contains(wQuery))
        .toList();
  }

  // হোম স্ক্রিনে নাম/সিরিয়াল লিখলে সব ফোল্ডার থেকে ভোটার খুঁজে বের করা
  List<GlobalVoterMatch> get _globalVoterResults {
    final vQuery = normalizeSearchText(_voterSearchCtrl.text);
    if (vQuery.isEmpty) return [];

    final tokens =
        vQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final List<GlobalVoterMatch> matches = [];

    for (final folder in _matchingFolders) {
      for (final v in folder.maleVoters) {
        if (v.isBlank) continue;
        final combined = normalizeSearchText(
          '${v.serial} ${v.name} ${v.guardian} ${v.mother} ${v.address} ${v.voterNo}',
        );
        if (tokens.every((t) => combined.contains(t))) {
          matches.add(GlobalVoterMatch(folder: folder, gender: 'male', voter: v));
        }
      }
      for (final v in folder.femaleVoters) {
        if (v.isBlank) continue;
        final combined = normalizeSearchText(
          '${v.serial} ${v.name} ${v.guardian} ${v.mother} ${v.address} ${v.voterNo}',
        );
        if (tokens.every((t) => combined.contains(t))) {
          matches
              .add(GlobalVoterMatch(folder: folder, gender: 'female', voter: v));
        }
      }
    }
    return matches;
  }

  void _showCreateFolderDialog() {
    final TextEditingController titleCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'আপনার ওয়ার্ড বা ভোটারদের জন্য ফোল্ডার তৈরি করুন',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: titleCtrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'ফোল্ডারের নাম লিখুন',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006A4E),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final name = titleCtrl.text.trim();
              if (name.isEmpty) return;
              final newFolder = WardFolder(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: name,
                maleVoters: [],
                femaleVoters: [],
              );
              setState(() {
                _folders.add(newFolder);
              });
              await _saveFolders();
              if (ctx.mounted) Navigator.pop(ctx);

              if (mounted) {
                _openFolder(newFolder);
              }
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFolder(WardFolder folder) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('"${folder.title}" ফোল্ডার মুছবেন?'),
        content: const Text(
          'এই ফোল্ডারের ভেতরের পুরুষ ও মহিলা সব ভোটার তালিকা এবং বিতরণের হিসাব স্থায়ীভাবে মুছে যাবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('না, থাকুক'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              setState(() {
                _folders.removeWhere((f) => f.id == folder.id);
              });
              await _saveFolders();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('হ্যাঁ, মুছে ফেলুন'),
          ),
        ],
      ),
    );
  }

  void _openFolder(WardFolder folder) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FolderDetailScreen(
          folder: folder,
          isDark: widget.isDark,
          onSave: _saveFolders,
        ),
      ),
    );
    setState(() {});
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          folders: _folders,
          isDark: widget.isDark,
          isLargeFont: widget.isLargeFont,
          onThemeChanged: widget.onThemeChanged,
          onFontSizeChanged: widget.onFontSizeChanged,
          onFoldersUpdated: (updated) async {
            setState(() => _folders = updated);
            await _saveFolders();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSearchingVoter = _voterSearchCtrl.text.trim().isNotEmpty;
    final displayedFolders = _matchingFolders;
    final voterMatches = _globalVoterResults;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.isDark ? null : const Color(0xFF006A4E),
        foregroundColor: widget.isDark ? const Color(0xFF2ECC71) : Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ভোটার স্লিপ ও',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.15,
              ),
            ),
            Text(
              'সিরিয়াল ফাইন্ডার',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.15,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'সেটিংস',
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          // হোম স্ক্রিনের ওপরের অংশেই সরাসরি সার্চ বার (ওয়ার্ড সিলেক্ট অপশনাল + নাম সার্চ)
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
              children: [
                TextField(
                  controller: _wardFilterCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'ওয়ার্ড নম্বর সিলেক্ট বা লিখুন (অপশনাল)',
                    isDense: true,
                    prefixIcon: const Icon(Icons.folder_outlined, size: 20),
                    suffixIcon: _wardFilterCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _wardFilterCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _voterSearchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'নাম, পিতা, বাড়ি বা সিরিয়াল দিয়ে খুঁজুন...',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _voterSearchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _voterSearchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: widget.isDark
                        ? Colors.grey.shade800
                        : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // সার্চ বারের নিচে: নাম লিখলে ভোটার কার্ড, আর খালি থাকলে ক্রম অনুযায়ী ফোল্ডার লিস্ট
          Expanded(
            child: isSearchingVoter
                ? voterMatches.isEmpty
                    ? const Center(
                        child: Text(
                          'কোনো ভোটার খুঁজে পাওয়া যায়নি',
                          style: TextStyle(fontSize: 17),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: voterMatches.length,
                        itemBuilder: (context, index) {
                          return _buildGlobalVoterCard(voterMatches[index]);
                        },
                      )
                : displayedFolders.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_special_rounded,
                                  size: 72, color: Colors.grey.shade400),
                              const SizedBox(height: 14),
                              const Text(
                                'আপনার ওয়ার্ড বা ভোটারদের জন্য ফোল্ডার তৈরি করুন',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'নিচের গোল "+" বাটনে চাপ দিয়ে ফোল্ডারের নাম লিখুন। ফোল্ডার সেভ হলেই ভেতরে স্বয়ংক্রিয়ভাবে পুরুষ ও মহিলা দুটি অংশ তৈরি হয়ে যাবে।',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                        itemCount: displayedFolders.length,
                        itemBuilder: (context, index) {
                          final folder = displayedFolders[index];
                          final totalVoters = folder.maleVoters.length +
                              folder.femaleVoters.length;
                          final deliveredCount = folder.maleVoters
                                  .where((v) => !v.isBlank && v.delivered)
                                  .length +
                              folder.femaleVoters
                                  .where((v) => !v.isBlank && v.delivered)
                                  .length;

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _openFolder(folder),
                              onLongPress: () => _confirmDeleteFolder(folder),
                              child: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF00A86B),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        toBanglaDigits((index + 1).toString()),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            folder.title,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF006A4E)
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'পুরুষ: ${toBanglaDigits(folder.maleVoters.length.toString())}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF006A4E),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFB01E68)
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'মহিলা: ${toBanglaDigits(folder.femaleVoters.length.toString())}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFFB01E68),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline,
                                              color: Colors.redAccent,
                                              size: 22),
                                          onPressed: () =>
                                              _confirmDeleteFolder(folder),
                                        ),
                                        Text(
                                          'মোট ${toBanglaDigits(totalVoters.toString())} জন',
                                          style: const TextStyle(
                                            color: Color(0xFF00A86B),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (totalVoters > 0)
                                          Text(
                                            'বিতরণ: ${toBanglaDigits(deliveredCount.toString())}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // নিচে স্পষ্ট নির্দেশনা ও ডানপাশে গোল রাউন্ড + বাটন
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'আপনার ওয়ার্ড বা ভোটারদের জন্য ফোল্ডার তৈরি করুন',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 56,
                  height: 56,
                  child: FloatingActionButton(
                    shape: const CircleBorder(),
                    backgroundColor: const Color(0xFF00A86B),
                    foregroundColor: Colors.white,
                    tooltip: 'ফোল্ডার তৈরি করুন',
                    onPressed: _showCreateFolderDialog,
                    child: const Icon(Icons.add, size: 30),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalVoterCard(GlobalVoterMatch match) {
    final v = match.voter;
    final bool isMale = match.gender == 'male';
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
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (v.page.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'পৃষ্ঠা: ${toBanglaDigits(v.page)}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        match.folder.title,
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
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
                    await _saveFolders();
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

// ==================== ২. ফোল্ডারের ভেতরের স্ক্রিন (স্বয়ংক্রিয় পুরুষ ও মহিলা ভাগ) ====================
class FolderDetailScreen extends StatefulWidget {
  final WardFolder folder;
  final bool isDark;
  final Future<void> Function() onSave;

  const FolderDetailScreen({
    super.key,
    required this.folder,
    required this.isDark,
    required this.onSave,
  });

  @override
  State<FolderDetailScreen> createState() => _FolderDetailScreenState();
}

class _FolderDetailScreenState extends State<FolderDetailScreen> {
  String _activeTab = 'male';
  bool _pendingOnly = false;
  final TextEditingController _searchController = TextEditingController();

  List<Voter> get _currentList => _activeTab == 'male'
      ? widget.folder.maleVoters
      : widget.folder.femaleVoters;

  List<Voter> get _filteredVoters {
    final query = normalizeSearchText(_searchController.text);
    final tokens =
        query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    return _currentList.where((v) {
      if (_pendingOnly && (v.delivered || v.isBlank)) return false;
      if (tokens.isNotEmpty) {
        final combined = normalizeSearchText(
          '${v.serial} ${v.name} ${v.guardian} ${v.mother} ${v.address} ${v.voterNo}',
        );
        for (final t in tokens) {
          if (!combined.contains(t)) return false;
        }
      }
      return true;
    }).toList();
  }

  void _openImportDialog() {
    String? selectedGender;
    final TextEditingController pasteCtrl = TextEditingController();
    int sessionCount = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> handleImport(String rawJson) async {
              if (selectedGender == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('অনুগ্রহ করে আগে পুরুষ নাকি মহিলা নির্বাচন করুন!'),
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
                    .map((item) =>
                        Voter.fromJson(Map<String, dynamic>.from(item)))
                    .toList();

                setState(() {
                  if (selectedGender == 'male') {
                    widget.folder.maleVoters.addAll(imported);
                  } else {
                    widget.folder.femaleVoters.addAll(imported);
                  }
                  widget.folder.sortAndDeduplicate();
                  _activeTab = selectedGender!;
                });

                await widget.onSave();

                setModalState(() {
                  pasteCtrl.clear();
                  sessionCount += imported.length;
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${selectedGender == 'male' ? 'পুরুষ' : 'মহিলা'} তালিকায় ${toBanglaDigits(imported.length.toString())} জন যুক্ত ও ক্রম অনুযায়ী সাজানো হয়েছে!',
                      ),
                      backgroundColor: const Color(0xFF006A4E),
                    ),
                  );
                }
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('সঠিক জেসন (JSON) ফরম্যাট পেস্ট করুন!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            Future<void> pickFile() async {
              if (selectedGender == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('অনুগ্রহ করে আগে পুরুষ নাকি মহিলা নির্বাচন করুন!'),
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
                final content =
                    await File(result.files.single.path!).readAsString();
                await handleImport(content);
              }
            }

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'আপনার জেসন ফাইল আপলোড করুন',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '১. পুরুষ নাকি মহিলা? (ক্লিক করে নির্বাচন করুন):',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedGender == 'male'
                                ? const Color(0xFF006A4E)
                                : Colors.grey.shade200,
                            foregroundColor: selectedGender == 'male'
                                ? Colors.white
                                : Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              setModalState(() => selectedGender = 'male'),
                          icon: const Icon(Icons.male),
                          label: const Text(
                            'পুরুষ',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedGender == 'female'
                                ? const Color(0xFFB01E68)
                                : Colors.grey.shade200,
                            foregroundColor: selectedGender == 'female'
                                ? Colors.white
                                : Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              setModalState(() => selectedGender = 'female'),
                          icon: const Icon(Icons.female),
                          label: const Text(
                            'মহিলা',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '২. জেসন ফাইলটি এখানে পেস্ট করুন:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final data = await Clipboard.getData('text/plain');
                          if (data?.text != null) {
                            setModalState(() => pasteCtrl.text = data!.text!);
                          }
                        },
                        icon: const Icon(Icons.paste, size: 16),
                        label: const Text('পেস্ট করুন'),
                      ),
                    ],
                  ),
                  TextField(
                    controller: pasteCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'কপি করা [ { "serial": ... } ] এখানে পেস্ট করুন...',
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
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006A4E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => handleImport(pasteCtrl.text),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text(
                            'সম্পন্ন (ওকে)',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: pickFile,
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('ফাইল'),
                        ),
                      ),
                    ],
                  ),
                  if (sessionCount > 0) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        'মোট ${toBanglaDigits(sessionCount.toString())} জন যুক্ত হয়েছে (চাইলে পরের ধাপ পেস্ট করুন অথবা বন্ধ করুন)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF006A4E),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredVoters;
    final listTotal = _currentList.length;
    final listDelivered =
        _currentList.where((v) => !v.isBlank && v.delivered).length;
    final listPending =
        _currentList.where((v) => !v.isBlank && !v.delivered).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        title: Text(
          widget.folder.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _activeTab = 'male'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _activeTab == 'male'
                                ? const Color(0xFF006A4E)
                                : (widget.isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.male,
                                  color: _activeTab == 'male'
                                      ? Colors.white
                                      : null),
                              const SizedBox(width: 4),
                              Text(
                                'পুরুষ (${toBanglaDigits(widget.folder.maleVoters.length.toString())})',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: _activeTab == 'male'
                                      ? Colors.white
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _activeTab = 'female'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _activeTab == 'female'
                                ? const Color(0xFFB01E68)
                                : (widget.isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.female,
                                  color: _activeTab == 'female'
                                      ? Colors.white
                                      : null),
                              const SizedBox(width: 4),
                              Text(
                                'মহিলা (${toBanglaDigits(widget.folder.femaleVoters.length.toString())})',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: _activeTab == 'female'
                                      ? Colors.white
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF42A41),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _openImportDialog,
                    icon: const Icon(Icons.upload_file_rounded, size: 20),
                    label: const Text(
                      'আপনার জেসন ফাইল আপলোড করুন',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'নাম, পিতা, বাড়ি বা সিরিয়াল খুঁজুন...',
                          isDense: true,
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
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('বাকি'),
                      selected: _pendingOnly,
                      selectedColor: Colors.orange.shade200,
                      onSelected: (val) => setState(() => _pendingOnly = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _currentList.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _activeTab == 'male' ? Icons.male : Icons.female,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${widget.folder.title}-এর ${_activeTab == 'male' ? 'পুরুষ' : 'মহিলা'} তালিকা এখনো খালি',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'ওপরের লাল "আপনার জেসন ফাইল আপলোড করুন" বাটনে চাপ দিয়ে ধাপে ধাপে তালিকা যুক্ত করুন।',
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
                          return _buildVoterCard(filtered[index]);
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: _activeTab == 'male'
                ? const Color(0xFF006A4E)
                : const Color(0xFFB01E68),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'মোট (${_activeTab == 'male' ? 'পুরুষ' : 'মহিলা'}): ${toBanglaDigits(listTotal.toString())}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  'বিতরণ: ${toBanglaDigits(listDelivered.toString())}',
                  style: const TextStyle(
                      color: Colors.lightGreenAccent,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'বাকি: ${toBanglaDigits(listPending.toString())}',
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

  Widget _buildVoterCard(Voter v) {
    final bool isMale = _activeTab == 'male';
    final Color badgeColor =
        isMale ? const Color(0xFF006A4E) : const Color(0xFFB01E68);

    if (v.isBlank) {
      return Card(
        elevation: 1,
        margin: const EdgeInsets.only(bottom: 10),
        color: widget.isDark ? Colors.grey.shade900 : Colors.grey.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade400),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ক্রমিক নম্বর: #${toBanglaDigits(v.serial)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'খালি / অন্যত্র স্থানান্তরিত',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
                if (v.page.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                    await widget.onSave();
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

// ==================== ৩. সেটিংস স্ক্রিন ====================
class SettingsScreen extends StatefulWidget {
  final List<WardFolder> folders;
  final bool isDark;
  final bool isLargeFont;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onFontSizeChanged;
  final ValueChanged<List<WardFolder>> onFoldersUpdated;

  const SettingsScreen({
    super.key,
    required this.folders,
    required this.isDark,
    required this.isLargeFont,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
    required this.onFoldersUpdated,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _dark;
  late bool _largeFont;
  bool _githubCopied = false;

  final String _aiPromptGuide = '''আমার দেওয়া ভোটার তালিকার PDF ফাইলটি থেকে প্রতিটি পাতার আসল পৃষ্ঠা নম্বর (page) এবং প্রতিটি ভোটারের আসল ক্রমিক নম্বর (serial) বের করে নিচের JSON ফরম্যাটে তৈরি করে দিন (কোনো ক্রমিক নম্বরের বিপরীতে নাম না থাকলে সেটি খালি রাখুন):

[
  {
    "serial": "০০১",
    "page": "১",
    "name": "দেবরাজ দেবনাথ",
    "voterNo": "১৫০২১২৫৫৮১৭০",
    "guardian": "রতন কুমার নাথ",
    "mother": "সাধবী রানী নাথ",
    "profession": "ছাত্র/ছাত্রী",
    "dob": "৩০/০১/২০০৬",
    "address": "পিতাম্বর গাইন বাড়ী, পশ্চিম মায়ানি, মিরশরাই, চট্টগ্রাম"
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
    if (widget.folders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ব্যাকআপ নেওয়ার মতো কোনো ফোল্ডার নেই!')),
      );
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/vote_folders_backup.json');
    final encoded = jsonEncode(widget.folders.map((f) => f.toJson()).toList());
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
        final restored = decoded
            .map((e) => WardFolder.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        widget.onFoldersUpdated(restored);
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
          'এটি করলে সংরক্ষিত সব ফোল্ডার, ভোটার তালিকা ও কার্ড বিতরণের হিসাব চিরতরে মুছে যাবে।',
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
              widget.onFoldersUpdated([]);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('সব ফোল্ডার ও তথ্য মুছে ফেলা হয়েছে।')),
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
          'সব ফোল্ডারের ভোটার তালিকা ঠিক রেখে শুধু "বিতরণ সম্পন্ন" টিক চিহ্নগুলো মুছে ফেলতে চান?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              for (final f in widget.folders) {
                for (final v in f.maleVoters) {
                  v.delivered = false;
                }
                for (final v in f.femaleVoters) {
                  v.delivered = false;
                }
              }
              widget.onFoldersUpdated(List.from(widget.folders));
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
                  title: const Text('সব ফোল্ডারের ব্যাকআপ শেয়ার / সেভ করুন'),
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
                    'সব ফোল্ডার ও তথ্য স্থায়ীভাবে মুছুন',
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
