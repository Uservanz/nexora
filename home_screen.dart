import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final Color seedColor;
  final void Function(ThemeMode, Color) onAppearanceChanged;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.seedColor,
    required this.onAppearanceChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _placeholderPage(
        Icons.auto_awesome_rounded,
        'AI Tutor',
        'Tempat bertanya, memahami konsep, dan membahas soal bersama tutor AI.',
      ),
      _placeholderPage(
        Icons.document_scanner_rounded,
        'Smart Scan',
        'Pindai soal atau halaman buku menggunakan kamera. Integrasi kamera dan OCR akan ditambahkan pada tahap berikutnya.',
      ),
      _placeholderPage(
        Icons.library_books_rounded,
        'Library',
        'Materi, rangkuman, dan catatan yang kamu simpan akan muncul di sini.',
      ),
      _settingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) => setState(() => _selectedIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Tutor'),
          NavigationDestination(icon: Icon(Icons.document_scanner_outlined), selectedIcon: Icon(Icons.document_scanner), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.local_library_outlined), selectedIcon: Icon(Icons.local_library), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), selectedIcon: Icon(Icons.tune), label: 'Custom'),
        ],
      ),
    );
  }

  Widget _dashboard() {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, color.withValues(alpha: .45)]),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.all_inclusive_rounded, color: Colors.white, size: 27),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEXORA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
                  SizedBox(height: 2),
                  Text('YOUR PERSONAL LEARNING SPACE', style: TextStyle(fontSize: 9, letterSpacing: 1.1, color: Colors.grey)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Pengaturan tampilan',
              onPressed: () => setState(() => _selectedIndex = 4),
              icon: const Icon(Icons.account_circle_outlined, size: 29),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Belajar lebih cerdas.', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Apa yang ingin kamu pahami hari ini?', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: .30), const Color(0xFF20243A)],
            ),
            border: Border.all(color: color.withValues(alpha: .25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: color),
                  const SizedBox(width: 8),
                  const Text('NEXORA AI', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                  const Spacer(),
                  _tag('AI ASSISTANT'),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Punya pertanyaan?', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('Mulai dari satu pertanyaan kecil.', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              TextField(
                controller: _questionController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _openTutor(),
                decoration: InputDecoration(
                  hintText: 'Tanyakan materi atau soal...',
                  filled: true,
                  fillColor: theme.scaffoldBackgroundColor.withValues(alpha: .85),
                  prefixIcon: const Icon(Icons.chat_bubble_outline_rounded),
                  suffixIcon: IconButton(onPressed: _openTutor, icon: Icon(Icons.arrow_upward_rounded, color: color)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _smallAction(Icons.image_outlined, 'Gambar', () => setState(() => _selectedIndex = 2)),
                  const SizedBox(width: 16),
                  _smallAction(Icons.mic_none_rounded, 'Suara', () => _showMessage('Fitur suara akan hadir pada tahap berikutnya.')),
                  const SizedBox(width: 16),
                  _smallAction(Icons.attach_file_rounded, 'File', () => _showMessage('Unggah file akan hadir pada tahap berikutnya.')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        _sectionTitle('Akses cepat', 'Semua alat belajar'),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _quickCard(Icons.document_scanner_rounded, 'Scan soal', 'Pindai materi', () => setState(() => _selectedIndex = 2)),
            _quickCard(Icons.quiz_outlined, 'Latihan soal', 'Uji pemahaman', () => _showMessage('Generator latihan akan dikembangkan berikutnya.')),
            _quickCard(Icons.edit_note_rounded, 'Catatan', 'Simpan ide penting', () => setState(() => _selectedIndex = 3)),
            _quickCard(Icons.calendar_month_rounded, 'Jadwal belajar', 'Atur waktu belajar', () => _showMessage('Study planner akan dikembangkan berikutnya.')),
          ],
        ),
        const SizedBox(height: 25),
        _sectionTitle('Mata pelajaran', 'Jelajahi'),
        const SizedBox(height: 13),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            _subjectChip('Matematika', Icons.calculate_outlined),
            _subjectChip('Bahasa Indonesia', Icons.menu_book_outlined),
            _subjectChip('Bahasa Inggris', Icons.language_rounded),
            _subjectChip('Sejarah', Icons.account_balance_outlined),
            _subjectChip('Biologi', Icons.biotech_outlined),
            _subjectChip('Fisika', Icons.science_outlined),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: color, size: 28),
              const SizedBox(width: 12),
              const Expanded(child: Text('Tips: belajar sedikit demi sedikit secara konsisten lebih efektif daripada menumpuk semuanya di akhir.', style: TextStyle(fontSize: 12, height: 1.4))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsPage() {
    final theme = Theme.of(context);
    final isDark = widget.themeMode == ThemeMode.dark;
    final colors = [
      const Color(0xFF8B7CFF),
      const Color(0xFF38BDF8),
      const Color(0xFF22C55E),
      const Color(0xFFF97316),
      const Color(0xFFEC4899),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Personalisasi', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Atur NEXORA agar terasa seperti milikmu.'),
        const SizedBox(height: 24),
        _sectionTitle('Tampilan', 'Mode aplikasi'),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            value: isDark,
            onChanged: (value) => widget.onAppearanceChanged(value ? ThemeMode.dark : ThemeMode.light, widget.seedColor),
            title: const Text('Dark mode'),
            subtitle: Text(isDark ? 'Tampilan gelap aktif' : 'Tampilan terang aktif'),
            secondary: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle('Warna aksen', 'Pilih tema favorit'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: colors.map((color) {
            final selected = color.toARGB32() == widget.seedColor.toARGB32();
            return GestureDetector(
              onTap: () => widget.onAppearanceChanged(widget.themeMode, color),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: selected ? Border.all(color: theme.colorScheme.onSurface, width: 3) : null,
                ),
                child: selected ? const Icon(Icons.check, color: Colors.white) : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        _sectionTitle('Tentang', 'Informasi aplikasi'),
        const SizedBox(height: 10),
        Card(
          child: const ListTile(
            leading: Icon(Icons.school_outlined),
            title: Text('NEXORA Learning Assistant'),
            subtitle: Text('Versi awal 1.0.0 • Gratis'),
          ),
        ),
        const SizedBox(height: 10),
        Text('Catatan: pengaturan tema saat ini berlaku selama aplikasi berjalan. Penyimpanan preferensi permanen akan ditambahkan pada tahap berikutnya.', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _placeholderPage(IconData icon, String title, String description) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: .12), shape: BoxShape.circle),
              child: Icon(icon, size: 48, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 20),
            Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, height: 1.5)),
            const SizedBox(height: 18),
            FilledButton.tonal(onPressed: () => _showMessage('Bagian ini sudah disiapkan untuk pengembangan tahap berikutnya.'), child: const Text('Lihat rencana fitur')),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      Text(subtitle, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary)),
    ],
  );

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .18), borderRadius: BorderRadius.circular(30)),
    child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
  );

  Widget _smallAction(IconData icon, String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 5), Text(label, style: const TextStyle(fontSize: 11))]),
    ),
  );

  Widget _quickCard(IconData icon, String title, String subtitle, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(height: 9),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    ),
  );

  Widget _subjectChip(String label, IconData icon) => ActionChip(
    avatar: Icon(icon, size: 17, color: Theme.of(context).colorScheme.primary),
    label: Text(label),
    onPressed: () => _showMessage('Materi $label akan tersedia saat modul mata pelajaran dibuat.'),
  );

  void _openTutor() {
    final question = _questionController.text.trim();
    setState(() => _selectedIndex = 1);
    if (question.isNotEmpty) {
      _questionController.clear();
      _showMessage('Pertanyaan disiapkan: $question\nAI Tutor akan dihubungkan ke layanan AI pada tahap integrasi backend.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }
}
