import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedMoodIndex = 3; // Default: "Tenang"

  final _moods = [
    {
      'label': 'Sedih',
      'icon': Icons.sentiment_dissatisfied_rounded,
      'title': 'Tidak apa-apa merasa sedih.',
      'message':
          ' Ambil napas perlahan, kamu bisa bercerita kapan saja di sini.',
    },
    {
      'label': 'Cemas',
      'icon': Icons.sentiment_neutral_rounded,
      'title': 'Tarik napas dalam-dalam.',
      'message':
          ' Coba lakukan AI Triage untuk membantumu mengurai rasa cemas.',
    },
    {
      'label': 'Netral',
      'icon': Icons.sentiment_satisfied_outlined,
      'title': 'Hari yang cukup stabil.',
      'message': ' Luangkan waktu sejenak untuk mengapresiasi dirimu hari ini.',
    },
    {
      'label': 'Tenang',
      'icon': Icons.sentiment_satisfied_alt_rounded,
      'title': 'Bagus sekali!',
      'message': ' Pertahankan rasa tenang dan damai ini hari ini.',
    },
    {
      'label': 'Semangat',
      'icon': Icons.sentiment_very_satisfied_rounded,
      'title': 'Energi yang luar biasa!',
      'message': ' Bagikan hal positif ini dan tetap jaga keseimbanganmu.',
    },
  ];

  final _counselors = [
    {
      'name': 'Dr. Alika Pramesti, M.Psi.',
      'role': 'Psikolog Klinis Dewasa',
      'specialty': 'Kecemasan & Burnout',
      'rating': '4.9',
      'sessions': '120+ sesi',
      'exp': '6 thn exp',
      'price': 'Rp 150rb',
      'isAiRecommended': true,
      'isOnline': true,
    },
    {
      'name': 'Budi Santoso, M.Psi.',
      'role': 'Konselor Remaja & Karir',
      'specialty': 'Stres Akademik & Relasi',
      'rating': '4.8',
      'sessions': '95+ sesi',
      'exp': '4 thn exp',
      'price': 'Rp 120rb',
      'isAiRecommended': true,
      'isOnline': true,
    },
    {
      'name': 'Berlian Purli, M.Psi.',
      'role': 'Konselor Remaja & Karir',
      'specialty': 'Stres Non Akademik & Relasi',
      'rating': '5.0',
      'sessions': '95+ sesi',
      'exp': '4 thn exp',
      'price': 'Rp 1jt',
      'isAiRecommended': true,
      'isOnline': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentMood = _moods[_selectedMoodIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP BAR (Logo + Support + Avatar)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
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
                            style: AppFonts.title(color: AppColors.primary)
                                .copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                          ),
                          Text(
                            'Beranda',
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
                        backgroundColor: AppColors.secondary.withValues(
                          alpha: 0.45,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 24),

              // 2. GREETING + NOTIFICATION
              Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseAuth.instance.currentUser != null
                                  ? FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(
                                          FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid,
                                        )
                                        .snapshots()
                                  : null,
                              builder: (context, snapshot) {
                                String displayName = 'Sobat';

                                if (snapshot.hasData && snapshot.data!.exists) {
                                  final data =
                                      snapshot.data!.data()
                                          as Map<String, dynamic>?;
                                  final username = data?['username']
                                      ?.toString()
                                      .trim();
                                  if (username != null && username.isNotEmpty) {
                                    displayName = username;
                                  }
                                }

                                return Text(
                                  'Halo, $displayName 👋',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFonts.headingLarge(
                                    color: Colors.black87,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ada yang ingin diceritakan hari ini?',
                              style: AppFonts.body(color: AppColors.neutral),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          // TODO: Navigasi ke halaman notifikasi
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(
                                  alpha: 0.25,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 11,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.tertiary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 450.ms)
                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),

              const SizedBox(height: 20),

              // 3. CARD AI TRIAGE CERDAS
              Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          Color.lerp(AppColors.primary, Colors.black, 0.2)!,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Dekorasi lingkaran lembut di kanan bawah
                        Positioned(
                          right: -30,
                          bottom: -40,
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'AI TRIAGE CERDAS',
                                      style: AppFonts.caption(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ).copyWith(letterSpacing: 0.5),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Cek Tingkat Stresmu Sekarang',
                                style: AppFonts.headingMedium(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Dapatkan analisis awal kondisi psikologis dan rekomendasi bantuan yang paling tepat untukmu dalam 3 menit.',
                                style: AppFonts.body(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ).copyWith(height: 1.45),
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.aiTriage,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.tertiary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Mulai AI Triage',
                                      style: AppFonts.body(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 180.ms, duration: 500.ms)
                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),

              const SizedBox(height: 24),

              // 4. MOOD TRACKER
              Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bagaimana perasaanmu hari ini?',
                        style: AppFonts.headingMedium(color: Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih untuk mencatat suasana hatimu saat ini.',
                        style: AppFonts.body(color: AppColors.neutral),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_moods.length, (index) {
                          final mood = _moods[index];
                          final isSelected = index == _selectedMoodIndex;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMoodIndex = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: EdgeInsets.only(
                                  right: index == _moods.length - 1 ? 0 : 8,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.secondary.withValues(
                                          alpha: 0.35,
                                        )
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary.withValues(
                                            alpha: 0.35,
                                          )
                                        : AppColors.neutral.withValues(
                                            alpha: 0.15,
                                          ),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.neutral.withValues(
                                                alpha: 0.1,
                                              ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        mood['icon'] as IconData,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.neutral,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      mood['label'] as String,
                                      style: AppFonts.caption(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.neutral,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      // Feedback Mood Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.spa_outlined,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppFonts.body(
                                    color: Colors.black87,
                                  ).copyWith(height: 1.4),
                                  children: [
                                    TextSpan(
                                      text: currentMood['title'] as String,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: currentMood['message'] as String,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(delay: 260.ms, duration: 500.ms)
                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),

              const SizedBox(height: 26),

              // 5. REKOMENDASI KONSELOR
              Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Rekomendasi Konselor',
                                style: AppFonts.headingMedium(
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () {
                              // TODO: Navigasi ke daftar semua konselor
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Lihat Semua',
                                  style: AppFonts.body(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 235,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          itemCount: _counselors.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final counselor = _counselors[index];
                            return Container(
                              width: 265,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.neutral.withValues(
                                    alpha: 0.15,
                                  ),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.06,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          CircleAvatar(
                                            radius: 24,
                                            backgroundColor: AppColors.secondary
                                                .withValues(alpha: 0.45),
                                            child: const Icon(
                                              Icons.person_outline,
                                              color: AppColors.primary,
                                              size: 28,
                                            ),
                                          ),
                                          if (counselor['isOnline'] == true)
                                            Positioned(
                                              right: 0,
                                              bottom: 0,
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: Colors.green.shade500,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (counselor['isAiRecommended'] == true)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondary
                                                .withValues(alpha: 0.4),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.verified_outlined,
                                                color: AppColors.primary,
                                                size: 13,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Saran AI',
                                                style: AppFonts.caption(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    counselor['name'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.title(
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    counselor['role'] as String,
                                    style: AppFonts.caption(
                                      color: AppColors.neutral,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withValues(
                                        alpha: 0.25,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      counselor['specialty'] as String,
                                      style: AppFonts.caption(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: AppColors.tertiary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        counselor['rating'] as String,
                                        style: AppFonts.caption(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '  •  ${counselor['sessions']}  •  ${counselor['exp']}',
                                        style: AppFonts.caption(
                                          color: AppColors.neutral,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'TARIF',
                                            style: AppFonts.caption(
                                              color: AppColors.neutral,
                                            ).copyWith(fontSize: 10),
                                          ),
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text:
                                                      counselor['price']
                                                          as String,
                                                  style:
                                                      AppFonts.title(
                                                        color:
                                                            AppColors.primary,
                                                      ).copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                TextSpan(
                                                  text: '/sesi',
                                                  style: AppFonts.caption(
                                                    color: AppColors.neutral,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          // TODO: Navigasi ke booking konselor
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          elevation: 2,
                                          shadowColor: AppColors.primary
                                              .withValues(alpha: 0.35),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Jadwalkan',
                                          style: AppFonts.caption(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(delay: 340.ms, duration: 500.ms)
                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),

              const SizedBox(height: 22),

              // 6. BANNER BANTUAN DARURAT (HOTLINE 119)
              Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.health_and_safety_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Butuh bantuan darurat segera?',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.body(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Hotline Krisis 24/7 kami aman dan rahasia',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.caption(
                                  color: AppColors.neutral,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Panggil Hotline 119 (url_launcher tel:119)
                          },
                          icon: const Icon(Icons.phone_outlined, size: 16),
                          label: Text(
                            '119',
                            style: AppFonts.body(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.tertiary,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: AppColors.tertiary.withValues(
                              alpha: 0.35,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 420.ms, duration: 500.ms)
                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
            ],
          ),
        ),
      ),
    );
  }
}
