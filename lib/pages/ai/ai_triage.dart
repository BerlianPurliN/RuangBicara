import 'package:flutter/material.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/services/ai_triage_service.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';
// Sesuaikan path import di bawah ini dengan struktur folder project Anda

class AiTriagePage extends StatefulWidget {
  const AiTriagePage({super.key});

  @override
  State<AiTriagePage> createState() => _AiTriagePageState();
}

class _AiTriagePageState extends State<AiTriagePage> {
  final AiTriageService _aiService = AiTriageService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isAiTyping = false;

  // Riwayat seluruh percakapan
  final List _messages = [
    {
      'isAi': true,
      'text':
          'Haloo, aku di sini untuk mendengarkan. Bagaimana perasaanmu atau bagaimana harimu berjalan minggu ini?',
      'timestamp': DateTime.now().toIso8601String(),
    },
  ];

  // Quick reply awal untuk membantu pengguna memulai cerita
  final List<String> _initialQuickReplies = [
    'Kewalahan kerjaan',
    'Sulit tidur',
    'Lelah mental',
    'Cemas berlebih',
  ];

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty || _isAiTyping) return;

    setState(() {
      _messages.add({
        'isAi': false,
        'text': text,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _messageController.clear();
      _isAiTyping = true;
    });

    _scrollToBottom();

    try {
      final aiReply = await _aiService.sendMessage(_messages);

      if (!mounted) return;
      setState(() {
        _isAiTyping = false;
        _messages.add({
          'isAi': true,
          'text': aiReply,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAiTyping = false;
        _messages.add({
          'isAi': true,
          'text':
              'Maaf, koneksi ke AI sedang terkendala. Coba kirim ulang pesanmu sebentar lagi ya.',
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
      debugPrint('Error AI Triage: $e');
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _goToAnalysis() {
    final userAnswers = _messages
        .where((msg) => msg['isAi'] == false)
        .map((msg) => msg['text'] as String)
        .toList();

    Navigator.pushNamed(
      context,
      '/analysis',
      arguments: {'messages': List.from(_messages), 'userAnswers': userAnswers},
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan quick replies awal hanya sebelum user mengirim pesan pertama
    final bool showInitialQuickReplies = !_isAiTyping && _messages.length == 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Custom Top AppBar
            _buildTopBar(context),

            // 2. Sub-Header AI Triage
            _buildSubHeader(context),

            // 3. Area Chat & Quick Replies
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  // Badge Keamanan
                  _buildSecurityBadge(),
                  const SizedBox(height: 20),

                  // Daftar Bubble Chat
                  ..._messages.map((msg) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: msg['isAi'] == true
                          ? _buildAiBubble(msg['text'])
                          : _buildUserBubble(msg['text']),
                    );
                  }),

                  // Indikator AI sedang mengetik
                  if (_isAiTyping)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildTypingIndicator(),
                    ),

                  // Quick Reply Chips Awal
                  if (showInitialQuickReplies) _buildQuickReplies(),
                ],
              ),
            ),

            // 4. Input Bar Melayang
            _buildInputBar(),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Triage RuangBicara',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.headingMedium(color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Row(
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
                    Text(
                      _isAiTyping ? 'Sedang mengetik...' : 'Siap mendengarkan',
                      style: AppFonts.caption(color: AppColors.neutral),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _goToAnalysis,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.tertiary.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: Color(0xFF0F172A),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Lihat Analisis',
                    style: AppFonts.caption(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w700,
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

  Widget _buildSecurityBadge() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 15,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Sesi Anda Terenkripsi & Terlindungi',
              style: AppFonts.caption(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiBubble(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.65),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology_outlined,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Text(
              text,
              style: AppFonts.body(
                color: const Color(0xFF1E3A37),
              ).copyWith(height: 1.45),
            ),
          ),
        ),
        const SizedBox(width: 32),
      ],
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.65),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology_outlined,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
          ),
          child: Text(
            'Sedang mendengarkan & merangkai balasan...',
            style: AppFonts.caption(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserBubble(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const SizedBox(width: 48),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              text,
              style: AppFonts.body(color: Colors.white).copyWith(height: 1.45),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickReplies() {
    return Padding(
      padding: const EdgeInsets.only(left: 40, top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _initialQuickReplies.map((label) {
          return InkWell(
            onTap: () => _sendMessage(label),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label,
                style: AppFonts.body(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                enabled: !_isAiTyping,
                style: AppFonts.body(color: const Color(0xFF0F172A)),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Ceritakan perasaanmu di sini...',
                  hintStyle: AppFonts.body(color: AppColors.neutral),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                // TODO: Aksi voice input
              },
              icon: const Icon(
                Icons.mic_none_rounded,
                color: AppColors.neutral,
                size: 22,
              ),
            ),
            InkWell(
              onTap: () => _sendMessage(),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
