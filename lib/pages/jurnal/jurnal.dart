import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/services/journal_service.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class JurnalPage extends StatefulWidget {
  const JurnalPage({super.key});

  @override
  State<JurnalPage> createState() => _JurnalPageState();
}

class _JurnalPageState extends State<JurnalPage>
    with SingleTickerProviderStateMixin {
  final JournalService _journalService = JournalService();

  late Stream<List> _journalsStream;
  late final AnimationController _skeletonController;
  late final Animation<double> _skeletonOpacity;

  int _selectedDayIndex =
      6; // Default aktif: hari ini (indeks terakhir dari 7 hari)
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Refleksi',
    'Syukur',
    'Keluarga & Relasi',
  ];

  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  void initState() {
    super.initState();
    _journalsStream = _journalService.getJournalsStream();

    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _skeletonOpacity = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _skeletonController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _skeletonController.dispose();
    super.dispose();
  }

  void _retryStream() {
    setState(() {
      _journalsStream = _journalService.getJournalsStream();
    });
  }

  DateTime _parseDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }

  int _parseScore(Map<String, dynamic> journal) {
    final raw = journal['score'];
    if (raw is num) return raw.toInt().clamp(0, 100);
    return (int.tryParse(raw?.toString() ?? '') ?? 50).clamp(0, 100);
  }

  String _formatJournalTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');

    if (target == today) return 'Hari ini, $hh:$mm';
    if (target == yesterday) return 'Kemarin, $hh:$mm';
    return '${date.day} ${_monthNames[date.month - 1]}, $hh:$mm';
  }

  String _formatDateRange7Days() {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 6));
    if (start.month == now.month) {
      return '${start.day} - ${now.day} ${_monthNames[now.month - 1]} ${now.year} • 7 Hari Terakhir';
    }
    return '${start.day} ${_monthNames[start.month - 1]} - ${now.day} ${_monthNames[now.month - 1]} ${now.year} • 7 Hari Terakhir';
  }

  Map<String, dynamic> _moodStyleFromStressScore(double avgStress) {
    if (avgStress < 40) {
      return {
        'label': 'Tenang',
        'icon': Icons.sentiment_satisfied_alt_rounded,
        'color': AppColors.primary,
        'bg': const Color(0xFFD6EFE9),
      };
    } else if (avgStress < 60) {
      return {
        'label': 'Stabil',
        'icon': Icons.sentiment_satisfied_rounded,
        'color': const Color(0xFFD97706),
        'bg': const Color(0xFFFEF3C7),
      };
    } else if (avgStress < 75) {
      return {
        'label': 'Perlu Jeda',
        'icon': Icons.sentiment_neutral_rounded,
        'color': const Color(0xFF9A5416),
        'bg': const Color(0xFFFDE6D2),
      };
    } else {
      return {
        'label': 'Kewalahan',
        'icon': Icons.sentiment_dissatisfied_rounded,
        'color': const Color(0xFFDC2626),
        'bg': const Color(0xFFFEE2E2),
      };
    }
  }

  /// Menghitung data 7 hari terakhir + ringkasan stabilitas dari Firestore
  Map<String, dynamic> _computeWeeklySummary(List allJournals) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final List days = [];
    final List<double> weeklyStressScores = [];

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dayJournals = allJournals.where((item) {
        final created = _parseDateTime(item['createdAt']);
        return created.year == date.year &&
            created.month == date.month &&
            created.day == date.day;
      }).toList();

      if (dayJournals.isNotEmpty) {
        final totalStress = dayJournals.fold<double>(
          0,
          (sum, item) => sum + _parseScore(item).toDouble(),
        );
        final avgStress = totalStress / dayJournals.length;
        weeklyStressScores.add(avgStress);

        final style = _moodStyleFromStressScore(avgStress);
        // Semakin rendah skor ketegangan, semakin tinggi kurva stabilitas/positif
        final double chartValue = ((100 - avgStress) / 100).clamp(0.15, 0.92);

        days.add({
          'day': _dayNames[date.weekday - 1],
          'date': date.day.toString(),
          'hasData': true,
          'icon': style['icon'],
          'color': style['color'],
          'bg': style['bg'],
          'score': chartValue,
          'label': style['label'],
        });
      } else {
        days.add({
          'day': _dayNames[date.weekday - 1],
          'date': date.day.toString(),
          'hasData': false,
          'icon': Icons.remove_rounded,
          'color': AppColors.neutral,
          'bg': const Color(0xFFE2E8F0),
          'score': null,
          'label': 'Belum ada data',
        });
      }
    }

    final bool hasAnyWeeklyData = weeklyStressScores.isNotEmpty;
    if (!hasAnyWeeklyData) {
      return {
        'days': days,
        'hasData': false,
        'averageMood': 'Belum ada data',
        'stabilityText': 'Belum ada data',
      };
    }

    final overallAvgStress =
        weeklyStressScores.reduce((a, b) => a + b) / weeklyStressScores.length;
    final overallStyle = _moodStyleFromStressScore(overallAvgStress);
    final int positivePercent = (100 - overallAvgStress).round().clamp(0, 100);

    String stabilityStatus = 'Terkendali';
    if (positivePercent < 40) {
      stabilityStatus = 'Perlu Perhatian';
    } else if (positivePercent < 65) {
      stabilityStatus = 'Fluktuatif';
    }

    return {
      'days': days,
      'hasData': true,
      'averageMood': overallStyle['label'],
      'stabilityText': '$stabilityStatus • $positivePercent% Positif',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Custom Top AppBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildTopBar(),
              ),
              const SizedBox(height: 14),

              // 2. Konten Dinamis dari Firestore (tanpa Expanded & tanpa SingleChildScrollView ganda)
              StreamBuilder<List>(
                stream: _journalsStream,
                builder: (context, snapshot) {
                  // Tampilkan skeleton HANYA ketika proses loading berjalan
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildSkeletonContent();
                  }

                  if (snapshot.hasError) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderSection(),
                        const SizedBox(height: 20),
                        _buildErrorCard(),
                      ],
                    );
                  }

                  final allJournals = snapshot.data ?? [];
                  final weeklySummary = _computeWeeklySummary(allJournals);
                  final filteredJournals = _selectedCategory == 'Semua'
                      ? allJournals
                      : allJournals
                            .where(
                              (item) =>
                                  (item['category'] ?? 'Refleksi').toString() ==
                                  _selectedCategory,
                            )
                            .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Jurnal & Mood + Button Catat Mood
                      _buildHeaderSection(),
                      const SizedBox(height: 18),

                      // Card Tren Emosi Mingguan (otomatis dari Firestore)
                      _buildWeeklyTrendCard(weeklySummary),
                      const SizedBox(height: 18),

                      // Banner Latihan Pernapasan 3 Menit
                      _buildBreathingBanner(),
                      const SizedBox(height: 24),

                      // Header Catatan Harian
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'Catatan Harian',
                                style: AppFonts.headingMedium(
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '(${allJournals.length} catatan)',
                                style: AppFonts.caption(
                                  color: AppColors.neutral,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              // TODO: Arahkan ke halaman arsip jurnal
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Lihat Arsip',
                                  style: AppFonts.caption(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Filter Chips Kategori
                      _buildCategoryFilter(),
                      const SizedBox(height: 16),

                      // Daftar Card Catatan Harian / Empty State
                      if (allJournals.isEmpty)
                        _buildEmptyJournalState(
                          title: 'Belum Ada Catatan Jurnal',
                          subtitle:
                              'Simpan hasil analisis AI Triage atau mulai catat suasana hatimu hari ini.',
                        )
                      else if (filteredJournals.isEmpty)
                        _buildEmptyJournalState(
                          title: 'Belum Ada Catatan',
                          subtitle:
                              'Belum ada catatan pada kategori "$_selectedCategory".',
                        )
                      else
                        ...filteredJournals.map(
                          (journal) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _buildJournalCard(journal),
                          ),
                        ),
                      const SizedBox(height: 6),

                      // Card Pengingat Lembut
                      _buildGentleReminderCard(),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonContent() {
    return FadeTransition(
      opacity: _skeletonOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Skeleton Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _skeletonBox(width: 150, height: 24, radius: 8),
                  const SizedBox(height: 6),
                  _skeletonBox(width: 190, height: 14, radius: 6),
                ],
              ),
              _skeletonBox(width: 118, height: 40, radius: 24),
            ],
          ),
          const SizedBox(height: 18),

          // Skeleton Card Tren Emosi Mingguan
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _skeletonBox(width: 160, height: 18, radius: 6),
                        const SizedBox(height: 6),
                        _skeletonBox(width: 140, height: 12, radius: 6),
                      ],
                    ),
                    _skeletonBox(width: 90, height: 34, radius: 16),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: List.generate(
                    7,
                    (_) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        child: _skeletonBox(
                          width: double.infinity,
                          height: 76,
                          radius: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _skeletonBox(width: 90, height: 12, radius: 6),
                    _skeletonBox(width: 120, height: 12, radius: 6),
                  ],
                ),
                const SizedBox(height: 10),
                _skeletonBox(width: double.infinity, height: 92, radius: 16),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Skeleton Banner Pernapasan
          _skeletonBox(width: double.infinity, height: 84, radius: 22),
          const SizedBox(height: 24),

          // Skeleton Header Catatan Harian & Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _skeletonBox(width: 150, height: 20, radius: 6),
              _skeletonBox(width: 70, height: 14, radius: 6),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _skeletonBox(width: 72, height: 32, radius: 20),
              const SizedBox(width: 8),
              _skeletonBox(width: 82, height: 32, radius: 20),
              const SizedBox(width: 8),
              _skeletonBox(width: 74, height: 32, radius: 20),
            ],
          ),
          const SizedBox(height: 16),

          // Skeleton 2 Card Catatan Harian
          ...List.generate(
            2,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _skeletonBox(width: 95, height: 12, radius: 6),
                      _skeletonBox(width: 78, height: 22, radius: 14),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _skeletonBox(width: 180, height: 16, radius: 6),
                  const SizedBox(height: 8),
                  _skeletonBox(width: double.infinity, height: 12, radius: 6),
                  const SizedBox(height: 6),
                  _skeletonBox(width: 220, height: 12, radius: 6),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _skeletonBox(width: 74, height: 22, radius: 12),
                      const SizedBox(width: 8),
                      _skeletonBox(width: 84, height: 22, radius: 12),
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
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 36,
            color: AppColors.neutral,
          ),
          const SizedBox(height: 12),
          Text(
            'Gagal Memuat Data Jurnal',
            style: AppFonts.title(color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 6),
          Text(
            'Periksa koneksi internetmu lalu coba muat ulang.',
            textAlign: TextAlign.center,
            style: AppFonts.body(color: AppColors.neutral),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _retryStream,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: Text(
              'Muat Ulang',
              style: AppFonts.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyJournalState({
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppFonts.title(color: const Color(0xFF0F172A)),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              color: AppColors.neutral,
            ).copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/logo_RuangBicara_only.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RuangBicara',
                  style: AppFonts.title(
                    color: AppColors.primary,
                  ).copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                Text(
                  'Jurnal',
                  style: AppFonts.caption(color: AppColors.neutral),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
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
              backgroundColor: AppColors.secondary.withValues(alpha: 0.45),
              child: const Icon(
                Icons.person_outline,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jurnal & Mood',
                style: AppFonts.headingLarge(color: AppColors.primary),
              ),
              const SizedBox(height: 2),
              Text(
                'Catat & pahami ritme emosimu',
                style: AppFonts.body(color: AppColors.neutral),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Buka halaman / modal Catat Mood
          },
          icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
          label: Text(
            'Catat Mood',
            style: AppFonts.body(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF9A5416),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyTrendCard(Map<String, dynamic> summary) {
    final List weeklyMoods = List.from(summary['days'] as List);
    final bool hasData = summary['hasData'] == true;
    final String averageMood = summary['averageMood'].toString();
    final String stabilityText = summary['stabilityText'].toString();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          // Judul Card & Badge Rata-rata
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren Emosi Mingguan',
                      style: AppFonts.headingMedium(
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateRange7Days(),
                      style: AppFonts.caption(color: AppColors.neutral),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: hasData
                      ? AppColors.secondary.withValues(alpha: 0.65)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: hasData ? AppColors.primary : AppColors.neutral,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasData ? 'Rata-rata:\n$averageMood' : 'Belum ada\ndata',
                      style: AppFonts.caption(
                        color: hasData ? AppColors.primary : AppColors.neutral,
                        fontWeight: FontWeight.w600,
                      ).copyWith(height: 1.2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Baris 7 Hari Terakhir
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(weeklyMoods.length, (index) {
              final item = weeklyMoods[index];
              final isSelected = index == _selectedDayIndex;
              final bool dayHasData = item['hasData'] == true;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          item['day'].toString(),
                          style: AppFonts.caption(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.85)
                                : AppColors.neutral,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['date'].toString(),
                          style: AppFonts.body(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF0F172A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : item['bg'] as Color,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            size: dayHasData ? 18 : 14,
                            color: isSelected
                                ? (dayHasData
                                      ? AppColors.primary
                                      : AppColors.neutral)
                                : item['color'] as Color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          // Header Stabilitas Emosi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Stabilitas Emosi',
                style: AppFonts.caption(color: AppColors.neutral),
              ),
              Text(
                stabilityText,
                style: AppFonts.caption(
                  color: hasData ? const Color(0xFF0F172A) : AppColors.neutral,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Grafik Kurva Stabilitas Emosi atau Empty State
          Container(
            width: double.infinity,
            height: 92,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: hasData
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomPaint(
                      painter: _EmotionChartPainter(moods: weeklyMoods),
                    ),
                  )
                : Center(
                    child: Text(
                      'Belum ada data emosi dalam 7 hari terakhir',
                      style: AppFonts.caption(color: AppColors.neutral),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreathingBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.air_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Latihan Pernapasan 3 Menit',
                  style: AppFonts.title(color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 3),
                Text(
                  'Redakan ketegangan fisik & pikiran sejenak',
                  style: AppFonts.caption(color: const Color(0xFF334155)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Mulai latihan pernapasan
            },
            icon: const Icon(
              Icons.play_arrow_outlined,
              size: 18,
              color: Colors.white,
            ),
            label: Text(
              'Mulai',
              style: AppFonts.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = category),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondary.withValues(alpha: 0.75)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  category,
                  style: AppFonts.caption(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF334155),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildJournalCard(Map<String, dynamic> journal) {
    final DateTime createdAt = _parseDateTime(journal['createdAt']);
    final int score = _parseScore(journal);
    final style = _moodStyleFromStressScore(score.toDouble());

    final String moodText = (journal['mood'] ?? style['label']).toString();
    final Color moodColor = style['color'] as Color;
    final Color moodBg = style['bg'] as Color;

    final String title = (journal['title'] ?? 'Catatan Jurnal').toString();
    final String content = (journal['content'] ?? '').toString();
    final List<String> tags = (journal['tags'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          // Waktu & Badge Mood
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.neutral,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _formatJournalTime(createdAt),
                    style: AppFonts.caption(color: AppColors.neutral),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: moodBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  moodText,
                  style: AppFonts.caption(
                    color: moodColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Judul Catatan
          Text(title, style: AppFonts.title(color: const Color(0xFF0F172A))),
          const SizedBox(height: 6),

          // Isi Ringkas Catatan
          Text(
            content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
              color: AppColors.neutral,
            ).copyWith(height: 1.45),
          ),
          const SizedBox(height: 14),

          // Tag & Opsi Titik Tiga
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tag,
                        style: AppFonts.caption(
                          color: const Color(0xFF334155),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              InkWell(
                onTap: () {
                  // TODO: Menu opsi catatan (edit/hapus)
                },
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.more_horiz_rounded,
                    color: AppColors.neutral,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGentleReminderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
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
                  'Pengingat Lembut',
                  style: AppFonts.body(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Setiap emosi yang hadir bernilai valid. Tidak ada hari yang sempurna, dan mengambil jeda adalah bentuk keberanian.',
                  style: AppFonts.body(
                    color: AppColors.neutral,
                  ).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmotionChartPainter extends CustomPainter {
  final List moods;

  _EmotionChartPainter({required this.moods});

  @override
  void paint(Canvas canvas, Size size) {
    if (moods.isEmpty) return;

    const double horizontalPadding = 18;
    final double usableWidth = size.width - (horizontalPadding * 2);
    final double stepX = moods.length > 1
        ? usableWidth / (moods.length - 1)
        : 0;

    final List<Offset> activePoints = [];
    final List<Color> activeColors = [];

    for (int i = 0; i < moods.length; i++) {
      final rawScore = moods[i]['score'];
      if (rawScore is double) {
        final double x = horizontalPadding + (i * stepX);
        final double y = size.height * (1 - rawScore.clamp(0.15, 0.9));
        activePoints.add(Offset(x, y));
        activeColors.add(moods[i]['color'] as Color);
      }
    }

    if (activePoints.isEmpty) return;

    // Jika baru ada 1 hari data, gambar garis datar halus + 1 titik utama
    if (activePoints.length == 1) {
      final point = activePoints.first;
      final guidePaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.25)
        ..strokeWidth = 1.5;

      canvas.drawLine(
        Offset(horizontalPadding, point.dy),
        Offset(size.width - horizontalPadding, point.dy),
        guidePaint,
      );

      canvas.drawCircle(point, 5, Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = activeColors.first
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      return;
    }

    final Path linePath = Path()
      ..moveTo(activePoints.first.dx, activePoints.first.dy);
    for (int i = 0; i < activePoints.length - 1; i++) {
      final p0 = activePoints[i];
      final p1 = activePoints[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    // Area gradien di bawah kurva
    final Path fillPath = Path.from(linePath)
      ..lineTo(activePoints.last.dx, size.height)
      ..lineTo(activePoints.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.22),
          AppColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Garis kurva utama
    final linePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    // Titik warna mood per hari yang memiliki data
    for (int i = 0; i < activePoints.length; i++) {
      final isLast = i == activePoints.length - 1;
      if (isLast) {
        canvas.drawCircle(activePoints[i], 4.5, Paint()..color = Colors.white);
        canvas.drawCircle(
          activePoints[i],
          4.5,
          Paint()
            ..color = AppColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      } else {
        canvas.drawCircle(
          activePoints[i],
          3.5,
          Paint()..color = activeColors[i],
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EmotionChartPainter oldDelegate) => true;
}
