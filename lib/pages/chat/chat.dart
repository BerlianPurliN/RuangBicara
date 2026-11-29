import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  String _searchQuery = '';

  final _filters = ['Semua', 'Aktif', 'Selesai', 'Arsip'];

  final _chatList = [
    {
      'name': 'Dr. Alika Pramesti, M.Psi.',
      'avatar': '../../../assets/avatar.png',
      'isVerified': true,
      'time': '14:20',
      'badgeText': 'Psikolog Klinis',
      'badgeType': 'primary',
      'subInfo': 'Telekonseling',
      'message': 'Halo Berlian, bagaimana perasaanmu hari ini?',
      'unreadCount': 1,
      'isOnline': true,
      'isCompleted': false,
      'isReadByPeer': false,
      'status': 'Aktif',
    },
    {
      'name': 'Dimas Wicaksono, M.Psi.',
      'avatar': '../../../assets/avatar.png',
      'isVerified': true,
      'time': 'Kemarin',
      'badgeText': 'Konselor Karir & Mental',
      'badgeType': 'blue',
      'subInfo': null,
      'message': 'Ringkasan AI Triage kamu sudah saya baca.',
      'unreadCount': 0,
      'isOnline': false,
      'isCompleted': false,
      'isReadByPeer': true,
      'status': 'Aktif',
    },
    {
      'name': 'Psikolog Nadia, M.Psi.',
      'avatar': '../../../assets/avatar.png',
      'isVerified': false,
      'time': '20 Nov',
      'badgeText': '• Sesi Selesai',
      'badgeType': 'primary',
      'subInfo': '4 Pertemuan',
      'message': '"Terima kasih sudah berproses bersama kami..."',
      'unreadCount': 0,
      'isOnline': false,
      'isCompleted': true,
      'isReadByPeer': false,
      'status': 'Selesai',
    },
    {
      'name': 'Berlian Purli N, M.Psi.',
      'avatar': '../../../assets/avatar.png',
      'isVerified': false,
      'time': '20 Nov',
      'badgeText': '• Sesi Selesai',
      'badgeType': 'primary',
      'subInfo': '4 Pertemuan',
      'message': '"Terima kasih sudah berproses bersama kami..."',
      'unreadCount': 0,
      'isOnline': false,
      'isCompleted': true,
      'isReadByPeer': false,
      'status': 'Selesai',
    },
  ];

  get _filteredChats {
    return _chatList.where((chat) {
      final matchesFilter =
          _selectedFilter == 'Semua' || chat['status'] == _selectedFilter;
      final matchesSearch =
          chat['name'].toString().toLowerCase().contains(_searchQuery) ||
          chat['message'].toString().toLowerCase().contains(_searchQuery);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(),
              // const SizedBox(height: 16),
              // _buildEncryptionBanner(),
              const SizedBox(height: 8),
              _buildCtaBanner(),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 14),
              _buildFilterChips(),
              const SizedBox(height: 18),
              if (_filteredChats.isEmpty)
                _buildEmptyState()
              else
                ..._filteredChats.map((chat) => _buildChatCard(chat)),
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
                Text('Chat', style: AppFonts.caption(color: AppColors.neutral)),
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
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Pesan Konseling',
              style: AppFonts.headingLarge(color: const Color(0xFF0F172A)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '• 3 Sesi Aktif',
                style: AppFonts.caption(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Ruang percakapan privat & aman bersama psikologmu',
          style: AppFonts.body(color: AppColors.neutral),
        ),
      ],
    );
  }

  // Widget _buildEncryptionBanner() {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFEDF3F8),
  //       borderRadius: BorderRadius.circular(16),
  //     ),
  //     child: Row(
  //       children: [
  //         Container(
  //           width: 34,
  //           height: 34,
  //           decoration: const BoxDecoration(
  //             color: AppColors.secondary,
  //             shape: BoxShape.circle,
  //           ),
  //           child: const Icon(
  //             Icons.verified_user_outlined,
  //             color: AppColors.primary,
  //             size: 18,
  //           ),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Text(
  //             'Sesi percakapan terlindungi enkripsi end-to-end sesuai standar etik HIMPSI.',
  //             style: AppFonts.caption(
  //               color: const Color(0xFF334155),
  //               fontWeight: FontWeight.w400,
  //             ).copyWith(height: 1.4),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        style: AppFonts.body(color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: 'Cari psikolog atau percakapan...',
          hintStyle: AppFonts.body(color: AppColors.neutral),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF475569)),
          suffixIcon: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune, color: Color(0xFF475569), size: 20),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: isSelected
                      ? null
                      : Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: isSelected
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Text(
                  filter,
                  style: AppFonts.body(
                    color: isSelected ? Colors.white : const Color(0xFF334155),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChatCard(Map<String, dynamic> chat) {
    final bool isUnread = (chat['unreadCount'] as int) > 0;
    final bool isCompleted = chat['isCompleted'] as bool;
    final bool isOnline = chat['isOnline'] as bool;
    final bool isBlueBadge = chat['badgeType'] == 'blue';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.chatRoom);
        },
        borderRadius: BorderRadius.circular(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar + Status Indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.secondary,
                  backgroundImage: AssetImage(chat['avatar']),
                ),
                if (isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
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
                if (isCompleted)
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Verified + Time
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                chat['name'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.title(
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            if (chat['isVerified'] == true) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_outlined,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        chat['time'],
                        style: AppFonts.caption(color: AppColors.neutral),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Role / Session Badge + Sub Info
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isBlueBadge
                              ? const Color(0xFFE7EFF8)
                              : AppColors.secondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          chat['badgeText'],
                          style: AppFonts.caption(
                            color: isBlueBadge
                                ? const Color(0xFF2B4C7E)
                                : AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (chat['subInfo'] != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '•  ${chat['subInfo']}',
                          style: AppFonts.caption(color: AppColors.neutral),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Message Preview + Unread Badge
                  Row(
                    children: [
                      if (chat['isReadByPeer'] == true) ...[
                        const Icon(
                          Icons.done_all,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          chat['message'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppFonts.body(
                                color: isUnread
                                    ? const Color(0xFF0F172A)
                                    : AppColors.neutral,
                                fontWeight: isUnread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ).copyWith(
                                fontStyle: isCompleted
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                        ),
                      ),
                      if (isUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFF9E5A14),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${chat['unreadCount']}',
                            style: AppFonts.caption(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCtaBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE5EFFA), Color(0xFFDCE9F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.psychology_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Asisten Pencocokan',
                      style: AppFonts.caption(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Butuh konseling baru?',
                  style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Temukan psikolog yang cocok lewat kuis AI Triage 2 menit.',
                  style: AppFonts.caption(
                    color: const Color(0xFF475569),
                    fontWeight: FontWeight.w400,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.aiTriage);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Mulai',
                  style: AppFonts.body(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Text(
        'Belum ada percakapan di kategori ini.',
        style: AppFonts.body(color: AppColors.neutral),
      ),
    );
  }
}
