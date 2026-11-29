import 'package:flutter/material.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Item FAQ pertama terbuka secara default sesuai desain
  final Set<String> _expandedFaqIds = {'faq-1'};

  final List<_QuickGuideItem> _quickGuides = const [
    _QuickGuideItem(
      id: 'guide-1',
      icon: Icons.auto_awesome_rounded,
      title: 'Cara Pakai AI Triage',
      subtitle: 'Kenali asesmen cepat',
      summary:
          'AI Triage membantu memetakan kondisi emosional dan tingkat stresmu secara awal sebelum menentukan langkah pendampingan yang paling sesuai.',
      steps: [
        'Buka tab AI Triage dan ceritakan perasaan atau keluhan yang sedang kamu alami dengan bahasa sehari-hari.',
        'Jawab beberapa pertanyaan lanjutan dari asisten secara jujur dan santai tanpa terburu-buru.',
        'Klik "Lihat Analisis" untuk membaca rangkuman kondisi, level urgensi, dan rekomendasi langkah awal.',
        'Kamu bisa menyimpan hasil analisis ke Jurnal Pribadi atau langsung melanjutkan ke sesi konseling.',
      ],
    ),
    _QuickGuideItem(
      id: 'guide-2',
      icon: Icons.chat_rounded,
      title: 'Alur Konseling',
      subtitle: 'Langkah temu psikolog',
      summary:
          'Proses konseling di RuangBicara dirancang agar aman, terstruktur, dan nyaman sejak pemilihan psikolog hingga evaluasi pasca-sesi.',
      steps: [
        'Pilih psikolog atau konselor berdasarkan spesialisasi, pendekatan klinis, dan jadwal yang tersedia.',
        'Tentukan jadwal sesi yang paling nyaman dan konfirmasi reservasi.',
        'Kamu bebas memilih apakah ingin membagikan ringkasan AI Triage kepada konselor sebelum sesi dimulai.',
        'Ikuti sesi melalui ruang chat terenkripsi dan pantau catatan perkembanganmu secara berkala.',
      ],
    ),
    _QuickGuideItem(
      id: 'guide-3',
      icon: Icons.verified_user_rounded,
      title: 'Privasi & Data',
      subtitle: 'Standar etik HIMPSI',
      summary:
          'Seluruh percakapan, hasil triage, dan catatan pribadimu dilindungi dengan enkripsi dan mengacu pada prinsip kerahasiaan Kode Etik Psikologi Indonesia.',
      steps: [
        'Percakapan dan catatan pribadimu dienkripsi secara end-to-end.',
        'Data jurnal bersifat privat secara bawaan dan tidak dibagikan ke pihak mana pun tanpa persetujuan eksplisit darimu.',
        'Psikolog mitra terikat kode etik kerahasiaan profesional HIMPSI.',
        'Kamu dapat mengelola akun atau mengatur ulang kata sandi kapan saja melalui halaman Profil.',
      ],
    ),
    _QuickGuideItem(
      id: 'guide-4',
      icon: Icons.menu_book_rounded,
      title: 'Mood & Jurnal',
      subtitle: 'Refleksi harian aman',
      summary:
          'Mencatat suasana hati dan refleksi harian membantu kamu mengenali pola emosi, pemicu stres, serta progres pemulihan dari minggu ke minggu.',
      steps: [
        'Catat suasana hati harianmu secara singkat meski hanya 1–2 menit setiap hari.',
        'Simpan rangkuman AI Triage ke Jurnal Pribadi agar progres kondisimu terdokumentasi rapi.',
        'Pantau ringkasan emosi mingguan untuk melihat pola yang berulang.',
        'Jaga konsistensi streak jurnal untuk membangun kebiasaan refleksi diri yang sehat.',
      ],
    ),
  ];

  final List<_FaqItem> _faqItems = const [
    _FaqItem(
      id: 'faq-1',
      question: 'Apakah hasil AI Triage saya bersifat rahasia?',
      answer:
          'Ya, seluruh data analisis triage dienkripsi end-to-end dan hanya dapat diakses oleh Anda serta konselor yang Anda pilih saat reservasi sesi.',
    ),
    _FaqItem(
      id: 'faq-2',
      question: 'Bagaimana cara memilih konselor yang cocok?',
      answer:
          'Anda dapat melihat spesialisasi (seperti trauma, kecemasan, atau relasi), pendekatan klinis, ulasan terverifikasi, dan profil lisensi profesional pada direktori konselor kami.',
    ),
    _FaqItem(
      id: 'faq-3',
      question: 'Apakah data jurnal dibagikan ke psikolog?',
      answer:
          'Tidak secara otomatis. Catatan jurnal bersifat privat secara bawaan. Anda memiliki kontrol penuh untuk membagikan entri tertentu hanya jika Anda mengizinkannya saat sesi konsultasi.',
    ),
  ];

  final List<_EducationArticle> _articles = const [
    _EducationArticle(
      id: 'edu-1',
      category: 'Manajemen Stres',
      title: 'Mengenal Tanda Burnout Sejak Dini',
      readTime: '3 mnt baca',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDOQz-7dvzVo7zIvqR7zQFozuw-qEVi8_f24wU4lu7OqsJYDWMWNOd-BXSitzR_LKyfGEBJC8MkN8zqDV48bl3g316A7hi-dfKBSyh8nQqNLkum24uihmPaBYfBvo8QFitR-XB6D_XUHOn_mb7f4r-z6N0hpXWH0RfKL4WwdEZtdz-docJizpojM-kYAM_BFQb69oxGeZ3hG_FQ2AHfWX9Afl9u-O2Vse9nQTsffv0V',
      fallbackIcon: Icons.spa_outlined,
      paragraphs: [
        'Burnout bukan sekadar rasa lelah biasa setelah hari yang sibuk. Kondisi ini merupakan kelelahan fisik, emosional, dan mental yang muncul akibat tekanan berkepanjangan yang tidak terkelola dengan baik.',
        'Beberapa tanda awal yang sering terlewat antara lain sulit berkonsentrasi, merasa sinis atau kehilangan minat pada aktivitas yang biasanya disukai, kualitas tidur menurun, serta tubuh tetap terasa lelah meski sudah beristirahat.',
      ],
      tips: [
        'Tetapkan batas waktu kerja atau belajar yang jelas setiap harinya.',
        'Ambil jeda singkat 5–10 menit di sela aktivitas tanpa melihat layar.',
        'Catat hal-hal yang paling menguras energimu di Jurnal Pribadi untuk dievaluasi.',
        'Bicarakan beban yang kamu rasakan kepada orang tepercaya atau psikolog jika berlangsung lebih dari dua minggu.',
      ],
    ),
    _EducationArticle(
      id: 'edu-2',
      category: 'Self-Care',
      title: 'Teknik Pernapasan 4-7-8 Redakan Cemas',
      readTime: '4 mnt baca',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA2E5ugUrz4Gm3DETuWbTTNUsbH2jHx80k15XemVZsDCln-Agc6siJNw3nCHTbHeh10DKE60xH0LWcrUKBRvSqtF4lQiFV5yEj3vW3ZfA-3R5WRf9pNvZPS8eqzXaV3eu8lrI7SIcMBtWV4x5exQsuWJQWq5M2Osl4j8F3Q9LhXl2qSOnjdnUHltlX0gwXWUnGj2Pr4QHbqkDLGeU10CDFCL_46miIvuZ5Hsc3jqRwR',
      fallbackIcon: Icons.air_rounded,
      paragraphs: [
        'Saat cemas melanda, detak jantung cenderung meningkat dan napas menjadi pendek. Teknik pernapasan 4-7-8 bekerja dengan mengaktifkan sistem saraf parasimpatis yang memberi sinyal aman ke otak.',
        'Latihan ini sangat praktis dilakukan kapan saja—baik sebelum tidur, saat menghadapi tekanan mendadak, maupun ketika pikiran terasa penuh.',
      ],
      tips: [
        'Duduk atau berbaring dalam posisi nyaman dengan bahu rileks.',
        'Tarik napas perlahan melalui hidung selama 4 hitungan.',
        'Tahan napas dengan lembut selama 7 hitungan.',
        'Hembuskan napas perlahan melalui mulut selama 8 hitungan, lalu ulangi sebanyak 4 siklus.',
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_QuickGuideItem> get _filteredGuides {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _quickGuides;
    return _quickGuides.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.summary.toLowerCase().contains(q) ||
          item.steps.any((step) => step.toLowerCase().contains(q));
    }).toList();
  }

  List<_FaqItem> get _filteredFaqs {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _faqItems;
    return _faqItems.where((item) {
      return item.question.toLowerCase().contains(q) ||
          item.answer.toLowerCase().contains(q);
    }).toList();
  }

  List<_EducationArticle> get _filteredArticles {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _articles;
    return _articles.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.paragraphs.any((p) => p.toLowerCase().contains(q)) ||
          item.tips.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void _toggleFaq(String id) {
    setState(() {
      if (_expandedFaqIds.contains(id)) {
        _expandedFaqIds.remove(id);
      } else {
        _expandedFaqIds.add(id);
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _showQuickGuideSheet(_QuickGuideItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.45,
          maxChildSize: 0.88,
          expand: false,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: const BoxDecoration(
                                color: AppColors.secondary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                size: 22,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PANDUAN CEPAT',
                                    style: AppFonts.caption(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(letterSpacing: 0.6),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.title,
                                    style: AppFonts.headingMedium(
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item.summary,
                          style: AppFonts.body(
                            color: AppColors.neutral,
                          ).copyWith(height: 1.55),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Langkah & Poin Penting',
                          style: AppFonts.title(color: const Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(item.steps.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.7,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: AppFonts.caption(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.steps[index],
                                    style: AppFonts.body(
                                      color: const Color(0xFF334155),
                                    ).copyWith(height: 1.5),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'Mengerti',
                              style: AppFonts.title(
                                color: Colors.white,
                              ).copyWith(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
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

  void _showArticleSheet(_EducationArticle article) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.74,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            width: double.infinity,
                            height: 170,
                            child: Image.network(
                              article.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.secondary.withValues(
                                  alpha: 0.55,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  article.fallbackIcon,
                                  size: 44,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                article.category,
                                style: AppFonts.caption(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.schedule_outlined,
                              size: 14,
                              color: AppColors.neutral,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              article.readTime,
                              style: AppFonts.caption(color: AppColors.neutral),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          article.title,
                          style: AppFonts.headingMedium(
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...article.paragraphs.map(
                          (paragraph) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              paragraph,
                              style: AppFonts.body(
                                color: const Color(0xFF334155),
                              ).copyWith(height: 1.6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tips Praktis',
                                style: AppFonts.title(color: AppColors.primary),
                              ),
                              const SizedBox(height: 10),
                              ...article.tips.map(
                                (tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 5),
                                        child: Icon(
                                          Icons.circle,
                                          size: 6,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          tip,
                                          style: AppFonts.body(
                                            color: const Color(0xFF1E3A38),
                                          ).copyWith(height: 1.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'Tutup Artikel',
                              style: AppFonts.title(
                                color: Colors.white,
                              ).copyWith(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    final guides = _filteredGuides;
    final faqs = _filteredFaqs;
    final articles = _filteredArticles;
    final hasAnyResult =
        guides.isNotEmpty || faqs.isNotEmpty || articles.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 20),
              _buildHeroAndSearch(),
              const SizedBox(height: 24),

              if (!hasAnyResult) ...[
                _buildEmptySearchState(),
                const SizedBox(height: 24),
              ] else ...[
                if (guides.isNotEmpty) ...[
                  _buildQuickGuidesSection(guides),
                  const SizedBox(height: 24),
                ],
                if (faqs.isNotEmpty) ...[
                  _buildFaqSection(faqs),
                  const SizedBox(height: 24),
                ],
                if (articles.isNotEmpty) ...[
                  _buildEducationSection(articles),
                  const SizedBox(height: 24),
                ],
              ],

              _buildDirectSupportCard(),
            ],
          ),
        ),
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
                  '../assets/logo_RuangBicara_only.png',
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
                  'Pusat Bantuan',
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
                // TODO: Aksi bantuan / CS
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

  Widget _buildHeroAndSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            customBorder: const CircleBorder(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.neutral.withValues(alpha: 0.14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Ada yang bisa kami bantu?',
          style: AppFonts.headingMedium(
            color: const Color(0xFF0B1C30),
          ).copyWith(fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          'Temukan jawaban cepat atau pelajari materi seputar kesehatan mental.',
          style: AppFonts.body(color: AppColors.neutral).copyWith(height: 1.5),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            style: AppFonts.body(color: const Color(0xFF0B1C30)),
            decoration: InputDecoration(
              hintText: 'Cari panduan, FAQ, atau topik...',
              hintStyle: AppFonts.body(color: AppColors.neutral),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.neutral,
                size: 22,
              ),
              suffixIcon: IconButton(
                onPressed: _searchQuery.isNotEmpty ? _clearSearch : null,
                icon: Icon(
                  _searchQuery.isNotEmpty
                      ? Icons.close_rounded
                      : Icons.tune_rounded,
                  color: _searchQuery.isNotEmpty
                      ? AppColors.primary
                      : AppColors.neutral,
                  size: 20,
                ),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickGuidesSection(List<_QuickGuideItem> guides) {
    final List<Widget> rows = [];
    for (int i = 0; i < guides.length; i += 2) {
      final left = guides[i];
      final right = i + 1 < guides.length ? guides[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildQuickGuideCard(left)),
              const SizedBox(width: 12),
              Expanded(
                child: right != null
                    ? _buildQuickGuideCard(right)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < guides.length) {
        rows.add(const SizedBox(height: 12));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Panduan Cepat',
          style: AppFonts.headingMedium(color: const Color(0xFF0B1C30)),
        ),
        const SizedBox(height: 12),
        ...rows,
      ],
    );
  }

  Widget _buildQuickGuideCard(_QuickGuideItem item) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _showQuickGuideSheet(item),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppFonts.title(
                      color: const Color(0xFF0B1C30),
                    ).copyWith(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    style: AppFonts.caption(
                      color: AppColors.neutral,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqSection(List<_FaqItem> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pertanyaan Umum (FAQ)',
          style: AppFonts.headingMedium(color: const Color(0xFF0B1C30)),
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: List.generate(faqs.length, (index) {
              final faq = faqs[index];
              final isExpanded = _expandedFaqIds.contains(faq.id);
              final isLast = index == faqs.length - 1;

              return Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _toggleFaq(faq.id),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                faq.question,
                                style: AppFonts.title(
                                  color: isExpanded
                                      ? AppColors.primary
                                      : const Color(0xFF0B1C30),
                                ).copyWith(fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.expand_more_rounded,
                                size: 22,
                                color: isExpanded
                                    ? AppColors.primary
                                    : AppColors.neutral,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Container(
                      width: double.infinity,
                      color: const Color(0xFFEFF4FF).withValues(alpha: 0.65),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Text(
                        faq.answer,
                        style: AppFonts.body(
                          color: AppColors.neutral,
                        ).copyWith(height: 1.55),
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE5EEFF),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildEducationSection(List<_EducationArticle> articles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Edukasi & Tips',
              style: AppFonts.headingMedium(color: const Color(0xFF0B1C30)),
            ),
            InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Semua',
                      style: AppFonts.body(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(articles.length, (index) {
          final article = articles[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == articles.length - 1 ? 0 : 12,
            ),
            child: _buildArticleCard(article),
          );
        }),
      ],
    );
  }

  Widget _buildArticleCard(_EducationArticle article) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _showArticleSheet(article),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Image.network(
                    article.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: AppColors.secondary.withValues(alpha: 0.5),
                        alignment: Alignment.center,
                        child: const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.secondary.withValues(alpha: 0.6),
                      alignment: Alignment.center,
                      child: Icon(
                        article.fallbackIcon,
                        size: 28,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        article.category,
                        style: AppFonts.caption(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.title,
                      style: AppFonts.title(
                        color: const Color(0xFF0B1C30),
                      ).copyWith(fontSize: 14, height: 1.35),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: AppColors.neutral,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          article.readTime,
                          style: AppFonts.caption(
                            color: AppColors.neutral,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirectSupportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Masih butuh bantuan langsung?',
            textAlign: TextAlign.center,
            style: AppFonts.headingMedium(color: const Color(0xFF0B1C30)),
          ),
          const SizedBox(height: 4),
          Text(
            'Tim RuangBicara siap mendampingi Anda kapan pun dibutuhkan.',
            textAlign: TextAlign.center,
            style: AppFonts.body(
              color: AppColors.neutral,
            ).copyWith(fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: Text(
                    'Hubungi CS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                  label: Text(
                    'Darurat 119',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      color: const Color(0xFF2F1400),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tertiary.withValues(alpha: 0.32),
                    foregroundColor: const Color(0xFF2F1400),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Topik tidak ditemukan',
            style: AppFonts.title(color: const Color(0xFF0B1C30)),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba gunakan kata kunci lain seperti "triage", "konselor", atau "jurnal".',
            textAlign: TextAlign.center,
            style: AppFonts.body(color: AppColors.neutral),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: _clearSearch,
            child: Text(
              'Reset Pencarian',
              style: AppFonts.body(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickGuideItem {
  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final String summary;
  final List<String> steps;

  const _QuickGuideItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.steps,
  });
}

class _FaqItem {
  final String id;
  final String question;
  final String answer;

  const _FaqItem({
    required this.id,
    required this.question,
    required this.answer,
  });
}

class _EducationArticle {
  final String id;
  final String category;
  final String title;
  final String readTime;
  final String imageUrl;
  final IconData fallbackIcon;
  final List<String> paragraphs;
  final List<String> tips;

  const _EducationArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.readTime,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.paragraphs,
    required this.tips,
  });
}