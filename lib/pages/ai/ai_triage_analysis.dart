import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/services/ai_triage_service.dart';
import 'package:ruangbicara/services/journal_service.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class AiTriageAnalysisPage extends StatefulWidget {
  const AiTriageAnalysisPage({super.key});

  @override
  State<AiTriageAnalysisPage> createState() => _AiTriageAnalysisPageState();
}

class _AiTriageAnalysisPageState extends State<AiTriageAnalysisPage>
    with SingleTickerProviderStateMixin {
  final AiTriageService _aiService = AiTriageService();

  final JournalService _journalService = JournalService();
  bool _isSaving = false;

  late final AnimationController _skeletonController;
  late final Animation<double> _skeletonOpacity;

  bool _hasInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;

  List _rawMessages = [];
  Map<String, dynamic> _analysisResult = {};

  final List _counselors = [
    {
      'name': 'Dr. Alika Pramesti, M.Psi.',
      'role': 'Psikolog Klinis Dewasa',
      'match': '98% Cocok',
      'rating': '4.9',
      'sessions': '140+ sesi',
      'exp': '6 thn exp',
      'tags': ['Manajemen Stres', 'Burnout & Overthinking'],
      'price': 'Rp 150.000',
    },
    {
      'name': 'Dimas Wicaksono, M.Psi.',
      'role': 'Konselor Karir & Mental',
      'match': '95% Cocok',
      'rating': '5.0',
      'sessions': '98 sesi',
      'exp': '5 thn exp',
      'tags': ['Kecemasan Kerja', 'Work-Life Balance'],
      'price': 'Rp 175.000',
    },
  ];

  @override
  void initState() {
    super.initState();
    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _skeletonOpacity = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _skeletonController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasInitialized) return;
    _hasInitialized = true;

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final rawList = args?['messages'] as List<dynamic>?;

    if (rawList != null) {
      _rawMessages = rawList
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final hasUserMessages = _rawMessages.any((msg) => msg['isAi'] == false);

    // Jika user langsung klik "Lihat Analisis" sebelum sempat bercerita
    if (!hasUserMessages) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _analysisResult = {
          'score': 25,
          'statusLabel': 'Belum Ada Cerita • Siap Mendengarkan',
          'description':
              'Kamu belum menceritakan kondisimu di sesi AI Triage. Kembali ke chat untuk berbagi cerita agar analisis lebih akurat.',
          'findings': ['Belum Ada Data Keluhan', 'Sesi Triage Belum Diisi'],
          'selfCareAdvice':
              'Luangkan 2 menit untuk menuliskan apa yang sedang kamu rasakan di halaman AI Triage atau Jurnal Pribadi.',
        };
      });
      return;
    }

    try {
      final result = await _aiService.analyzeConversation(_rawMessages);
      if (!mounted) return;
      setState(() {
        _analysisResult = result;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error Analisis AI Triage: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Gagal memuat hasil analisis AI. Periksa koneksi internetmu lalu coba lagi.';
        _isLoading = false;
      });
    }
  }

  String _formatCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return 'Hari ini, $hour:$minute WIB';
  }

  int _parseScore() {
    final raw = _analysisResult['score'];
    if (raw is num) return raw.toInt().clamp(0, 100);
    return (int.tryParse(raw?.toString() ?? '') ?? 62).clamp(0, 100);
  }

  List<String> _parseFindings() {
    final raw = _analysisResult['findings'];
    if (raw is List && raw.isNotEmpty) {
      return raw.map((e) => e.toString()).toList();
    }
    return [
      'Kelelahan Beban Kerja',
      'Kualitas Tidur Menurun',
      'Ketegangan Emosional',
    ];
  }

  Color _getScoreAccentColor(int score) {
    if (score < 40) return AppColors.primary;
    if (score >= 75) return const Color(0xFFDC2626);
    return const Color(0xFF9A5416);
  }

  Future<void> _saveToJournal() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final int score = _parseScore();
      final List<String> findings = _parseFindings();
      final String statusLabel =
          (_analysisResult['statusLabel'] ?? 'Stres Moderat • Perlu Istirahat')
              .toString();
      final String description =
          (_analysisResult['description'] ??
                  'Kamu mengalami akumulasi beban pikiran yang mulai mempengaruhi ritme istirahatmu.')
              .toString();
      final String selfCareAdvice =
          (_analysisResult['selfCareAdvice'] ??
                  'Cobalah teknik pernapasan 4–7–8 selama 5 menit malam ini.')
              .toString();

      await _journalService.saveAiTriageToJournal(
        score: score,
        statusLabel: statusLabel,
        description: description,
        findings: findings,
        selfCareAdvice: selfCareAdvice,
      );

      if (!mounted) return;
      setState(() => _isSaving = false);

      await _showStatusDialog(
        isSuccess: true,
        title: 'Berhasil Tersimpan',
        message:
            'Ringkasan hasil AI Triage kamu sudah tersimpan ke Jurnal Pribadi.',
      );
    } catch (e) {
      debugPrint('Error simpan jurnal: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);

      await _showStatusDialog(
        isSuccess: false,
        title: 'Gagal Menyimpan',
        message: 'Terjadi kendala saat menyimpan ke jurnal. Silakan coba lagi.',
      );
    }
  }

  Future<void> _showStatusDialog({
    required bool isSuccess,
    required String title,
    required String message,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isSuccess
                      ? AppColors.secondary.withValues(alpha: 0.7)
                      : const Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                  color: isSuccess
                      ? AppColors.primary
                      : const Color(0xFFDC2626),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppFonts.body(color: AppColors.neutral),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext); // Tutup popup
                    if (isSuccess) {
                      // TODO: Sesuaikan nama route halaman Jurnal Anda di app_routes.dart
                      Navigator.pushReplacementNamed(context, '/jurnal');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSuccess
                        ? AppColors.primary
                        : const Color(0xFFDC2626),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isSuccess ? 'Lihat Jurnal' : 'Tutup',
                    style: AppFonts.body(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _skeletonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Custom Top AppBar
            _buildTopBar(context),

            // 2. Konten Scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sub-Header Ringkasan Kondisi
                    _buildSubHeader(context),
                    const SizedBox(height: 18),

                    if (_isLoading)
                      _buildSkeletonContent()
                    else if (_errorMessage != null)
                      _buildErrorCard()
                    else
                      _buildAnalysisContent(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisContent(BuildContext context) {
    final int stressScore = _parseScore();
    final List<String> findings = _parseFindings();
    final String statusLabel =
        (_analysisResult['statusLabel'] ?? 'Stres Moderat • Perlu Istirahat')
            .toString();
    final String description =
        (_analysisResult['description'] ??
                'Kamu mengalami akumulasi beban pikiran yang mulai mempengaruhi ritme istirahatmu. Ini hal yang wajar dan dapat dipulihkan secara bertahap.')
            .toString();
    final String selfCareAdvice =
        (_analysisResult['selfCareAdvice'] ??
                'Cobalah teknik pernapasan 4–7–8 selama 5 menit malam ini dan batasi interaksi gawai 30 menit sebelum istirahat tidur.')
            .toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Utama Hasil AI Triage
        _buildSummaryCard(
          score: stressScore,
          statusLabel: statusLabel,
          description: description,
          findings: findings,
          selfCareAdvice: selfCareAdvice,
        ),
        const SizedBox(height: 24),

        // Header Saran Konselor
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Saran Konselor untuk Kamu',
              style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
            ),
            Text(
              '${_counselors.length} Rekomendasi',
              style: AppFonts.caption(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Dipilih otomatis berdasarkan kesesuaian profil dan hasil triage kamu.',
          style: AppFonts.body(color: AppColors.neutral),
        ),
        const SizedBox(height: 16),

        // Daftar Card Konselor
        ..._counselors.map(
          (counselor) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _buildCounselorCard(context, counselor),
          ),
        ),
        const SizedBox(height: 6),

        // Banner Privasi HIMPSI
        _buildPrivacyBanner(),
        const SizedBox(height: 18),

        // Button Simpan ke Jurnal Pribadi
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveToJournal,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(
                    Icons.bookmark_add_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
            label: Text(
              _isSaving ? 'Menyimpan...' : 'Simpan ke Jurnal Pribadi',
              style: AppFonts.title(color: AppColors.primary),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              disabledBackgroundColor: AppColors.secondary.withValues(
                alpha: 0.6,
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Button Ulangi Asesmen AI Triage
        Center(
          child: TextButton.icon(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.refresh_rounded,
              size: 18,
              color: AppColors.neutral,
            ),
            label: Text(
              'Ulangi Asesmen AI Triage',
              style: AppFonts.body(
                color: AppColors.neutral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonContent() {
    return FadeTransition(
      opacity: _skeletonOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Skeleton Card Utama
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _skeletonBox(width: 110, height: 26, radius: 20),
                    _skeletonBox(width: 100, height: 16, radius: 8),
                  ],
                ),
                const SizedBox(height: 28),
                // Skeleton Gauge
                Center(
                  child: Column(
                    children: [
                      _skeletonBox(width: 160, height: 85, radius: 80),
                      const SizedBox(height: 16),
                      _skeletonBox(width: 170, height: 26, radius: 20),
                      const SizedBox(height: 14),
                      _skeletonBox(
                        width: double.infinity,
                        height: 14,
                        radius: 6,
                      ),
                      const SizedBox(height: 8),
                      _skeletonBox(width: 240, height: 14, radius: 6),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _skeletonBox(width: 120, height: 14, radius: 6),
                const SizedBox(height: 12),
                _skeletonBox(width: 190, height: 28, radius: 20),
                const SizedBox(height: 8),
                _skeletonBox(width: 160, height: 28, radius: 20),
                const SizedBox(height: 8),
                _skeletonBox(width: 175, height: 28, radius: 20),
                const SizedBox(height: 18),
                _skeletonBox(width: double.infinity, height: 86, radius: 16),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Skeleton Header Konselor
          _skeletonBox(width: 200, height: 20, radius: 8),
          const SizedBox(height: 8),
          _skeletonBox(width: 260, height: 14, radius: 6),
          const SizedBox(height: 16),

          // Skeleton 2 Card Konselor
          ...List.generate(
            2,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _skeletonBox(width: 54, height: 54, radius: 14),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _skeletonBox(width: 150, height: 16, radius: 6),
                            const SizedBox(height: 8),
                            _skeletonBox(width: 110, height: 12, radius: 6),
                            const SizedBox(height: 8),
                            _skeletonBox(width: 130, height: 12, radius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _skeletonBox(width: 100, height: 24, radius: 8),
                      _skeletonBox(width: 130, height: 38, radius: 24),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.tertiary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFF9A5416),
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Analisis Belum Berhasil',
            style: AppFonts.title(color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Terjadi kesalahan saat memproses ringkasan.',
            textAlign: TextAlign.center,
            style: AppFonts.body(color: AppColors.neutral),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _runAnalysis,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: Text(
              'Coba Analisis Ulang',
              style: AppFonts.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipOval(
              child: Image.asset(
                '../assets/logo_RuangBicara_only.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RuangBicara',
                  style: AppFonts.headingMedium(color: AppColors.primary),
                ),
                Text(
                  'Beranda',
                  style: AppFonts.caption(color: AppColors.neutral),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.faq);
            },
            icon: const Icon(
              Icons.headset_mic_outlined,
              color: AppColors.neutral,
              size: 24,
            ),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.secondary,
            child: const Icon(Icons.person, color: AppColors.primary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.maybePop(context),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF0F172A),
              size: 20,
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'Ringkasan Kondisi',
                style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 2),
              Text(
                _isLoading
                    ? 'Menganalisis percakapan...'
                    : _formatCurrentTime(),
                style: AppFonts.caption(color: AppColors.neutral),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () {
            // TODO: Aksi bagikan ringkasan
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.ios_share_rounded,
              color: AppColors.primary,
              size: 19,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required int score,
    required String statusLabel,
    required String description,
    required List<String> findings,
    required String selfCareAdvice,
  }) {
    final accentColor = _getScoreAccentColor(score);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge Card
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Hasil AI Triage',
                      style: AppFonts.caption(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Terverifikasi Klinis',
                    style: AppFonts.caption(color: AppColors.neutral),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Gauge Skor Ketegangan
          Center(
            child: SizedBox(
              width: 190,
              height: 115,
              child: CustomPaint(
                painter: _StressGaugePainter(
                  progress: (score / 100).clamp(0.0, 1.0),
                  activeColor: accentColor,
                  trackColor: const Color(0xFFEBF2FF),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$score',
                              style: AppFonts.headingLarge(
                                color: const Color(0xFF0F172A),
                              ).copyWith(fontSize: 34),
                            ),
                            TextSpan(
                              text: '/100',
                              style: AppFonts.title(color: AppColors.neutral),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'SKOR KETEGANGAN',
                        style: AppFonts.caption(
                          color: AppColors.neutral,
                          fontWeight: FontWeight.w600,
                        ).copyWith(letterSpacing: 0.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Status Pill
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                statusLabel,
                textAlign: TextAlign.center,
                style: AppFonts.caption(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Deskripsi Kondisi
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              color: AppColors.neutral,
            ).copyWith(height: 1.5),
          ),
          const SizedBox(height: 22),

          // Temuan Utama AI
          Text(
            'TEMUAN UTAMA AI',
            style: AppFonts.caption(
              color: AppColors.neutral,
              fontWeight: FontWeight.w700,
            ).copyWith(letterSpacing: 0.5),
          ),
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: findings.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        item,
                        style: AppFonts.caption(
                          color: const Color(0xFF1E293B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Box Langkah Awal Mandiri
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.spa_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Langkah Awal Mandiri',
                        style: AppFonts.body(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selfCareAdvice,
                        style: AppFonts.body(
                          color: const Color(0xFF334155),
                        ).copyWith(height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounselorCard(
    BuildContext context,
    Map<String, dynamic> counselor,
  ) {
    final List<String> tags = List<String>.from(counselor['tags'] as List);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            counselor['name'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.title(
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            counselor['match'].toString(),
                            style: AppFonts.caption(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      counselor['role'].toString(),
                      style: AppFonts.caption(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.tertiary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          counselor['rating'].toString(),
                          style: AppFonts.caption(
                            color: const Color(0xFF0F172A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' • ${counselor['sessions']} • ${counselor['exp']}',
                          style: AppFonts.caption(color: AppColors.neutral),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tag,
                  style: AppFonts.caption(color: const Color(0xFF334155)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tarif Konsultasi',
                    style: AppFonts.caption(color: AppColors.neutral),
                  ),
                  const SizedBox(height: 2),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: counselor['price'].toString(),
                          style: AppFonts.title(color: const Color(0xFF0F172A)),
                        ),
                        TextSpan(
                          text: '/sesi',
                          style: AppFonts.caption(color: AppColors.neutral),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  // Navigator.pushNamed(context, AppRoutes.counseling, arguments: counselor);
                  Navigator.pushReplacementNamed(context, AppRoutes.chat);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Mulai Konseling',
                      style: AppFonts.body(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: Colors.white,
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

  Widget _buildPrivacyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sesi konseling sepenuhnya privat, terenkripsi & dilindungi Kode Etik HIMPSI.',
              style: AppFonts.caption(color: AppColors.neutral),
            ),
          ),
        ],
      ),
    );
  }
}

class _StressGaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _StressGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.82);
    final radius = size.width * 0.42;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);
    canvas.drawArc(rect, math.pi, math.pi * progress, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _StressGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}
