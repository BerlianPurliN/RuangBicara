import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<DocumentSnapshot>? _userStream;
  Stream<QuerySnapshot>? _journalsStream;

  bool _isLoggingOut = false;
  bool _isSendingResetEmail = false;

  @override
  void initState() {
    super.initState();
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      _userStream = _firestore.collection('users').doc(uid).snapshots();
      _journalsStream = _firestore
          .collection('users')
          .doc(uid)
          .collection('journals')
          .snapshots();
    }
  }

  /// Menghitung streak harian dari koleksi `users/{uid}/journals`.
  /// Mendukung nama field timestamp umum (`createdAt`, `created_at`, `timestamp`, `date`).
  int _calculateJournalStreak(List<QueryDocumentSnapshot> docs) {
    if (docs.isEmpty) return 0;

    final Set<DateTime> uniqueDates = {};

    for (final doc in docs) {
      final rawDoc = doc.data();
      final Map<String, dynamic>? data = rawDoc is Map<String, dynamic>
          ? rawDoc
          : null;
      if (data == null) continue;

      final dynamic rawDate =
          data['createdAt'] ??
          data['created_at'] ??
          data['timestamp'] ??
          data['date'];

      DateTime? parsedDate;
      if (rawDate is Timestamp) {
        parsedDate = rawDate.toDate().toLocal();
      } else if (rawDate is DateTime) {
        parsedDate = rawDate.toLocal();
      } else if (rawDate is String) {
        parsedDate = DateTime.tryParse(rawDate)?.toLocal();
      }

      if (parsedDate != null) {
        uniqueDates.add(
          DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
        );
      }
    }

    if (uniqueDates.isEmpty) return 0;

    final now = DateTime.now();
    DateTime checkDate = DateTime(now.year, now.month, now.day);

    // Jika hari ini belum mengisi jurnal, cek mulai dari kemarin agar streak tidak langsung 0
    if (!uniqueDates.contains(checkDate)) {
      final yesterday = checkDate.subtract(const Duration(days: 1));
      if (!uniqueDates.contains(yesterday)) {
        return 0;
      }
      checkDate = yesterday;
    }

    int streak = 0;
    while (uniqueDates.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'RB';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: AppFonts.body(color: Colors.white)),
          backgroundColor: isError
              ? const Color(0xFFDC2626)
              : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        ),
      );
  }

  Future<void> _openEditProfileSheet({
    required String currentUsername,
    required String phone,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final updatedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditUsernameBottomSheet(
        uid: uid,
        initialUsername: currentUsername,
        phone: phone,
      ),
    );

    if (updatedName != null && mounted) {
      _showSnackBar('Nama profil berhasil diperbarui.');
    }
  }

  Future<void> _handleForgotPassword() async {
    if (_isSendingResetEmail) return;

    final email = _auth.currentUser?.email;
    if (email == null || email.trim().isEmpty) {
      _showSnackBar(
        'Email akun tidak ditemukan. Pastikan akun terhubung dengan email.',
        isError: true,
      );
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Atur Ulang Kata Sandi',
          style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
        ),
        content: Text(
          'Tautan untuk mengatur ulang kata sandi akan dikirim ke email:\n\n$email',
          style: AppFonts.body(color: AppColors.neutral),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Batal',
              style: AppFonts.body(
                color: AppColors.neutral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Kirim Tautan',
              style: AppFonts.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSendingResetEmail = true);
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      _showSnackBar(
        'Tautan atur ulang kata sandi telah dikirim ke $email. Cek kotak masuk atau folder spam.',
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Gagal mengirim tautan atur ulang kata sandi.';
      if (e.code == 'too-many-requests') {
        message = 'Terlalu banyak permintaan. Coba lagi beberapa saat.';
      } else if (e.code == 'network-request-failed') {
        message = 'Periksa koneksi internet kamu terlebih dahulu.';
      } else if (e.code == 'invalid-email' || e.code == 'user-not-found') {
        message = 'Email akun tidak valid atau tidak terdaftar.';
      }
      _showSnackBar(message, isError: true);
    } catch (_) {
      _showSnackBar(
        'Terjadi kesalahan saat memproses permintaan.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSendingResetEmail = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Keluar dari Akun?',
          style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
        ),
        content: Text(
          'Kamu perlu masuk kembali untuk mengakses jurnal pribadi dan riwayat sesi RuangBicara.',
          style: AppFonts.body(color: AppColors.neutral),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Batal',
              style: AppFonts.body(
                color: AppColors.neutral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Keluar',
              style: AppFonts.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoggingOut = true);
    try {
      await _auth.signOut();
      if (!mounted) return;
      // Kembali ke root agar AuthWrapper langsung mengambil alih navigasi ke halaman login
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      if (mounted) {
        setState(() => _isLoggingOut = false);
        _showSnackBar('Gagal keluar dari akun. Coba lagi.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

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
              _buildTrustBanner(),
              const SizedBox(height: 24),

              // Bagian Header Profil (Stream dari users/{uid})
              StreamBuilder<DocumentSnapshot>(
                stream: _userStream,
                builder: (context, userSnapshot) {
                  final isLoading =
                      userSnapshot.connectionState == ConnectionState.waiting &&
                      !userSnapshot.hasData;
                  final rawUserData = userSnapshot.data?.data();
                  final Map<String, dynamic>? userData =
                      rawUserData is Map<String, dynamic> ? rawUserData : null;

                  final String rawUsername =
                      (userData?['username'] as String?)?.trim() ?? '';
                  final String username = rawUsername.isNotEmpty
                      ? rawUsername
                      : (currentUser?.displayName?.trim().isNotEmpty == true
                            ? currentUser!.displayName!.trim()
                            : 'Pengguna RuangBicara');

                  final String phone =
                      (userData?['phone'] as String?)?.trim() ?? '';
                  final String email = currentUser?.email ?? '-';

                  return _buildProfileHeader(
                    username: username,
                    email: email,
                    phone: phone,
                    photoUrl: currentUser?.photoURL,
                    isLoading: isLoading,
                  );
                },
              ),

              const SizedBox(height: 24),

              // Bagian Statistik & Menu Aktivitas (Stream dari users/{uid}/journals)
              StreamBuilder<QuerySnapshot>(
                stream: _journalsStream,
                builder: (context, journalSnapshot) {
                  final isLoading =
                      journalSnapshot.connectionState ==
                          ConnectionState.waiting &&
                      !journalSnapshot.hasData;
                  final docs = journalSnapshot.data?.docs ?? [];
                  final int totalTriage = docs.length;
                  final int streakDays = _calculateJournalStreak(docs);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatsRow(
                        totalTriage: totalTriage,
                        streakDays: streakDays,
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 24),
                      _buildSectionTitle('AKTIVITAS & RIWAYAT'),
                      const SizedBox(height: 10),
                      _buildMenuCard([
                        _MenuItemData(
                          icon: Icons.assignment_ind_outlined,
                          iconColor: AppColors.primary,
                          iconBgColor: AppColors.secondary.withValues(
                            alpha: 0.45,
                          ),
                          title: 'Riwayat Analisis AI Triage',
                          subtitle: isLoading
                              ? 'Memuat rangkuman evaluasi...'
                              : totalTriage > 0
                              ? 'Lihat $totalTriage rangkuman evaluasi kondisi'
                              : 'Belum ada rangkuman evaluasi kondisi',
                          onTap: () {},
                        ),
                        _MenuItemData(
                          icon: Icons.calendar_today_outlined,
                          iconColor: AppColors.primary,
                          iconBgColor: AppColors.secondary.withValues(
                            alpha: 0.45,
                          ),
                          title: 'Riwayat Konseling',
                          subtitle: 'Lihat jadwal & riwayat sesi konseling',
                          onTap: () {},
                        ),
                      ]),
                    ],
                  );
                },
              ),

              const SizedBox(height: 22),
              _buildSectionTitle('PREFERENSI & KEAMANAN'),
              const SizedBox(height: 10),
              _buildMenuCard([
                _MenuItemData(
                  icon: Icons.lock_reset_rounded,
                  iconColor: AppColors.primary,
                  iconBgColor: AppColors.secondary.withValues(alpha: 0.45),
                  title: 'Lupa Sandi',
                  subtitle: _isSendingResetEmail
                      ? 'Mengirim tautan atur ulang...'
                      : 'Atur ulang kata sandi melalui email',
                  trailing: _isSendingResetEmail
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                  onTap: _handleForgotPassword,
                ),
                _MenuItemData(
                  icon: Icons.notifications_none_rounded,
                  iconColor: const Color(0xFF334155),
                  iconBgColor: const Color(0xFFE2E8F0).withValues(alpha: 0.7),
                  title: 'Pengaturan Notifikasi',
                  subtitle: 'Pengingat jurnal, refleksi & sesi',
                  onTap: () {},
                ),
              ]),

              const SizedBox(height: 22),
              _buildSectionTitle('BANTUAN & DUKUNGAN'),
              const SizedBox(height: 10),
              _buildMenuCard([
                _MenuItemData(
                  icon: Icons.help_outline_rounded,
                  iconColor: AppColors.primary,
                  iconBgColor: AppColors.secondary.withValues(alpha: 0.45),
                  title: 'Pusat Bantuan & Edukasi',
                  subtitle: 'FAQ, panduan & kontak krisis',
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.faq);
                  },
                ),
                _MenuItemData(
                  icon: Icons.lock_outline_rounded,
                  iconColor: const Color(0xFF334155),
                  iconBgColor: const Color(0xFFE2E8F0).withValues(alpha: 0.7),
                  title: 'Kebijakan Privasi & Kode Etik',
                  subtitle: 'Standar perlindungan konseling',
                  onTap: () {},
                ),
              ]),

              const SizedBox(height: 28),
              _buildLogoutButton(),
              const SizedBox(height: 18),
              _buildFooterVersion(),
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
                  'Profil',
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

  Widget _buildTrustBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sesi & Data Terenkripsi Kode Etik Psikologi',
              style: AppFonts.caption(
                color: const Color(0xFF1E3A38),
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'HIMPSI',
            style: AppFonts.caption(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader({
    required String username,
    required String email,
    required String phone,
    required String? photoUrl,
    required bool isLoading,
  }) {
    return Center(
      child: Column(
        children: [
          // Avatar dengan border hijau muda & badge daun
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.secondary, width: 3),
                  color: Colors.white,
                ),
                child: CircleAvatar(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.5),
                  backgroundImage:
                      (photoUrl != null && photoUrl.trim().isNotEmpty)
                      ? NetworkImage(photoUrl)
                      : null,
                  child: (photoUrl == null || photoUrl.trim().isEmpty)
                      ? Text(
                          _getInitials(username),
                          style: AppFonts.headingLarge(
                            color: AppColors.primary,
                          ).copyWith(fontSize: 28),
                        )
                      : null,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFF8FAFC),
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 15,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Nama Pengguna
          if (isLoading)
            Container(
              width: 160,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(8),
              ),
            )
          else
            Text(
              username,
              textAlign: TextAlign.center,
              style: AppFonts.headingLarge(color: const Color(0xFF0F172A)),
            ),

          const SizedBox(height: 6),

          // Email & Badge Member Aktif
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(email, style: AppFonts.body(color: AppColors.neutral)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Member Aktif',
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

          if (phone.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(phone, style: AppFonts.caption(color: AppColors.neutral)),
          ],

          const SizedBox(height: 14),

          // Tombol Ubah Profil
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: isLoading
                  ? null
                  : () => _openEditProfileSheet(
                      currentUsername: username,
                      phone: phone,
                    ),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.neutral.withValues(alpha: 0.16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ubah Profil',
                      style: AppFonts.body(
                        color: const Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow({
    required int totalTriage,
    required int streakDays,
    required bool isLoading,
  }) {
    final String triageStatus = totalTriage == 0
        ? 'Belum Ada Sesi'
        : totalTriage >= 3
        ? 'Kondisi Membaik'
        : 'Mulai Terpantau';

    final String streakStatus = streakDays >= 7
        ? 'Konsistensi Baik'
        : streakDays > 0
        ? 'Terus Pertahankan'
        : 'Mulai Hari Ini';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu Kiri: AI Triage Selesai
          Expanded(
            child: _buildStatCard(
              icon: Icons.monitor_heart_outlined,
              iconColor: AppColors.primary,
              iconBgColor: AppColors.secondary.withValues(alpha: 0.5),
              sparkleColor: AppColors.neutral.withValues(alpha: 0.65),
              valueWidget: isLoading
                  ? _buildStatSkeleton()
                  : Text(
                      '${totalTriage}x',
                      style: AppFonts.headingLarge(
                        color: AppColors.primary,
                      ).copyWith(fontSize: 26, height: 1.1),
                    ),
              label: 'AI Triage Selesai',
              footer: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      triageStatus,
                      style: AppFonts.caption(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Kartu Kanan: Streak Jurnal
          Expanded(
            child: _buildStatCard(
              icon: Icons.local_fire_department_outlined,
              iconColor: const Color(0xFF9A5016),
              iconBgColor: AppColors.tertiary.withValues(alpha: 0.22),
              sparkleColor: const Color(0xFF9A5016),
              valueWidget: isLoading
                  ? _buildStatSkeleton()
                  : RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$streakDays ',
                            style: AppFonts.headingLarge(
                              color: const Color(0xFF9A5016),
                            ).copyWith(fontSize: 26, height: 1.1),
                          ),
                          TextSpan(
                            text: 'Hari',
                            style: AppFonts.title(
                              color: const Color(0xFF9A5016),
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
              label: 'Streak Jurnal',
              footer: Row(
                children: [
                  const Icon(
                    Icons.chevron_left_rounded,
                    size: 15,
                    color: Color(0xFF9A5016),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      streakStatus,
                      style: AppFonts.caption(
                        color: const Color(0xFF9A5016),
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required Color sparkleColor,
    required Widget valueWidget,
    required String label,
    required Widget footer,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              Icon(Icons.auto_awesome_outlined, size: 18, color: sparkleColor),
            ],
          ),
          const SizedBox(height: 14),
          valueWidget,
          const SizedBox(height: 4),
          Text(label, style: AppFonts.caption(color: AppColors.neutral)),
          const SizedBox(height: 8),
          footer,
        ],
      ),
    );
  }

  Widget _buildStatSkeleton() {
    return Container(
      width: 64,
      height: 26,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppFonts.caption(
        color: AppColors.neutral,
        fontWeight: FontWeight.w600,
      ).copyWith(letterSpacing: 0.8),
    );
  }

  Widget _buildMenuCard(List<_MenuItemData> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isFirst = index == 0;
          final isLast = index == items.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: item.onTap,
                  borderRadius: BorderRadius.vertical(
                    top: isFirst ? const Radius.circular(20) : Radius.zero,
                    bottom: isLast ? const Radius.circular(20) : Radius.zero,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: item.iconBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: item.iconColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppFonts.title(
                                  color: const Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: AppFonts.body(
                                  color: AppColors.neutral,
                                ).copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        item.trailing ??
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: AppColors.neutral.withValues(alpha: 0.7),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: Color(0xFFF1F5F9),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: _isLoggingOut ? null : _handleLogout,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFFECACA).withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isLoggingOut)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFDC2626),
                    ),
                  )
                else
                  const Icon(
                    Icons.logout_rounded,
                    size: 19,
                    color: Color(0xFFDC2626),
                  ),
                const SizedBox(width: 8),
                Text(
                  _isLoggingOut ? 'Sedang Keluar...' : 'Keluar dari Akun',
                  style: AppFonts.title(
                    color: const Color(0xFFDC2626),
                  ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterVersion() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'RuangBicara v1.4.0 • Terenkripsi End-to-End',
          style: AppFonts.caption(color: AppColors.neutral),
        ),
        const SizedBox(width: 8),
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuItemData({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });
}

class _EditUsernameBottomSheet extends StatefulWidget {
  final String uid;
  final String initialUsername;
  final String phone;

  const _EditUsernameBottomSheet({
    required this.uid,
    required this.initialUsername,
    required this.phone,
  });

  @override
  State<_EditUsernameBottomSheet> createState() =>
      _EditUsernameBottomSheetState();
}

class _EditUsernameBottomSheetState extends State<_EditUsernameBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _saveUsername() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final newUsername = _usernameController.text.trim();
    if (newUsername == widget.initialUsername.trim()) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.uid).set({
        'username': newUsername,
      }, SetOptions(merge: true));

      await FirebaseAuth.instance.currentUser?.updateDisplayName(newUsername);

      if (!mounted) return;
      Navigator.of(context).pop(newUsername);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Gagal menyimpan perubahan. Periksa koneksi internetmu.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Ubah Profil',
              style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            Text(
              'Perbarui nama panggilan atau username yang tampil di profilmu.',
              style: AppFonts.body(color: AppColors.neutral),
            ),
            const SizedBox(height: 20),
            Text(
              'Nama / Username',
              style: AppFonts.body(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _usernameController,
              textCapitalization: TextCapitalization.words,
              style: AppFonts.body(color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: 'Masukkan nama kamu',
                hintStyle: AppFonts.body(
                  color: AppColors.neutral.withValues(alpha: 0.7),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                if (trimmed.length < 2) {
                  return 'Nama minimal 2 karakter';
                }
                return null;
              },
            ),
            if (widget.phone.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Nomor Telepon (Terverifikasi)',
                style: AppFonts.caption(
                  color: AppColors.neutral,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  widget.phone,
                  style: AppFonts.body(color: AppColors.neutral),
                ),
              ),
            ],
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorText!,
                style: AppFonts.caption(color: const Color(0xFFDC2626)),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveUsername,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.6,
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Simpan Perubahan',
                        style: AppFonts.title(
                          color: Colors.white,
                        ).copyWith(fontSize: 14),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
