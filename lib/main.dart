import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'branding.dart';
import 'splash_screen.dart';

const ink = Color(0xFF292C26);
const muted = Color(0xFF777C70);
const paper = Color(0xFFF9F9F3);
const accent = Color(0xFFC65D3B);
const colors = [
  Color(0xFFF0EDE3),
  Color(0xFFE8EEDC),
  Color(0xFFF6E5D6),
  Color(0xFFE3EBEE),
  Color(0xFFECE5F0),
];

void main() => runApp(const SolidRecordApp());

class SolidRecordApp extends StatelessWidget {
  const SolidRecordApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SolidRecord',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      fontFamily: 'Segoe UI',
      colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: paper),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ink),
        bodyLarge: TextStyle(color: ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    ),
    home: const SplashScreen(child: LibraryScreen()),
  );
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updated,
    this.category = 'Personal',
    this.color = 0,
    this.pinned = false,
    this.archived = false,
  });
  final String id;
  String title, body, category;
  DateTime updated;
  int color;
  bool pinned, archived;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updated': updated.toIso8601String(),
    'category': category,
    'color': color,
    'pinned': pinned,
    'archived': archived,
  };
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    updated: DateTime.parse(json['updated'] as String),
    category: json['category'] as String,
    color: (json['color'] as int).clamp(0, colors.length - 1),
    pinned: json['pinned'] as bool,
    archived: json['archived'] as bool,
  );
  Note copy() => Note.fromJson(toJson());
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _search = TextEditingController();
  List<Note> _notes = [];
  SharedPreferences? _prefs;
  bool _loading = true, _ready = false, _list = false;
  String _section = 'All notes', _category = 'All', _sort = 'Last edited';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final data = _prefs!.getString('solidrecord.notes.v1');
      _notes = data == null
          ? _examples()
          : (jsonDecode(data) as List)
                .map((n) => Note.fromJson(n as Map<String, dynamic>))
                .toList();
      if (data == null) await _persist();
      _ready = true;
    } catch (_) {
      if (mounted) {
        _message('Local storage could not be opened. Please restart the app.');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist() async {
    final saved = await _prefs!.setString(
      'solidrecord.notes.v1',
      jsonEncode(_notes.map((n) => n.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save notes');
  }

  Future<void> _commit(List<Note> previous) async {
    try {
      await _persist();
    } catch (_) {
      if (mounted) {
        setState(() => _notes = previous);
        _message(
          'Could not save to this device. Your previous notes have been kept.',
        );
      }
    }
  }

  List<Note> _examples() {
    final now = DateTime.now();
    return [
      Note(
        id: 'welcome',
        title: 'A little space for big ideas',
        body: 'Welcome to SolidRecord.\n\nA thought, a plan, a small moment worth keeping. It all belongs here.\n\nCreate a note, give it a color, and make this space your own.',
        updated: now,
        color: 1,
        pinned: true,
      ),
      Note(
        id: 'week',
        title: 'A slower, more intentional week',
        body: 'A few things to make room for:\n\n☐ A walk without my phone\n☐ Finish the book on my nightstand\n☐ Make something with my hands\n☐ Catch up with an old friend',
        updated: now.subtract(const Duration(hours: 2)),
        pinned: true,
      ),
      Note(
        id: 'ideas',
        title: 'What if we made it simpler?',
        body: 'Good ideas usually start with a better question.\n\nFor the next project: fewer steps, more breathing room, and a little bit of delight in the details.',
        updated: now.subtract(const Duration(hours: 5)),
        color: 2,
        category: 'Ideas',
      ),
      Note(
        id: 'work',
        title: 'The Monday notebook',
        body: 'Focus for the week\n\n01  Sketch the first concept\n02  Share an early version\n03  Listen, refine, repeat\n\nProgress over perfection.',
        updated: now.subtract(const Duration(days: 1)),
        color: 3,
        category: 'Work',
      ),
      Note(
        id: 'learn',
        title: 'Things I want to learn',
        body: 'How to keep a plant happy.\nHow to make really good coffee.\nA few words in a new language.\n\nStay curious. There is always something new around the corner.',
        updated: now.subtract(const Duration(days: 2)),
        color: 4,
        category: 'Ideas',
      ),
      Note(
        id: 'small',
        title: 'The good, small things',
        body: 'Sunlight across the kitchen table.\nThe first page of a new notebook.\nA song that finds you at the right time.\n\nA reminder to notice.',
        updated: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _edit([Note? note]) async {
    if (!_ready) return;
    final result = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => EditorScreen(note: note?.copy())),
    );
    if (result == null || !mounted) return;
    final previous = _notes.map((n) => n.copy()).toList();
    setState(() {
      final index = _notes.indexWhere((n) => n.id == result.id);
      if (index == -1) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });
    await _commit(previous);
  }

  Future<void> _action(Note note, String action) async {
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete this note?'),
          content: Text('“${note.title}” will be permanently deleted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep note'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    final previous = _notes.map((n) => n.copy()).toList();
    setState(() {
      if (action == 'delete') _notes.remove(note);
      if (action == 'pin') note.pinned = !note.pinned;
      if (action == 'archive') note.archived = !note.archived;
    });
    await _commit(previous);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final filtered =
        _notes.where((n) {
          final query = _search.text.toLowerCase().trim();
          return n.archived == (_section == 'Archive') &&
              (_section != 'Pinned notes' || n.pinned) &&
              (_category == 'All' || n.category == _category) &&
              (query.isEmpty ||
                  '${n.title} ${n.body} ${n.category}'.toLowerCase().contains(
                    query,
                  ));
        }).toList()..sort(
          (a, b) => _sort == 'Title A–Z'
              ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
              : b.updated.compareTo(a.updated),
        );
    return Scaffold(
      drawer: wide ? null : Drawer(child: _sidebar()),
      body: Row(
        children: [
          if (wide) SizedBox(width: 250, child: _sidebar()),
          Expanded(
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Container(
                    height: 88,
                    padding: EdgeInsets.symmetric(horizontal: wide ? 42 : 16),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE4E5DC)),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (!wide)
                          Builder(
                            builder: (context) => IconButton(
                              tooltip: 'Open navigation',
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                              icon: const Icon(Icons.menu_rounded),
                            ),
                          ),
                        const Icon(
                          Icons.search_rounded,
                          color: muted,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Search your notes...',
                              hintStyle: TextStyle(color: muted, fontSize: 14),
                            ),
                          ),
                        ),
                        if (_search.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            onPressed: () => setState(() => _search.clear()),
                            icon: const Icon(Icons.close, size: 19),
                          ),
                        if (wide) ...[
                          const Text(
                            'YOUR PERSONAL SPACE',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.6,
                              color: muted,
                            ),
                          ),
                          const SizedBox(width: 22),
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFFE6E8DA),
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: ink,
                              size: 20,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                wide ? 44 : 22,
                                wide ? 42 : 28,
                                wide ? 44 : 22,
                                18,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _section == 'Archive'
                                          ? 'SAVED FOR LATER'
                                          : 'A CLEAR MIND STARTS HERE',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: muted,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    LayoutBuilder(
                                      builder: (context, size) {
                                        final heading = Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _section == 'All notes'
                                                  ? 'Your thoughts, collected.'
                                                  : _section == 'Archive'
                                                  ? 'Room for what’s next.'
                                                  : 'Keep the good ones close.',
                                              style: TextStyle(
                                                fontFamily: 'Georgia',
                                                color: ink,
                                                fontSize: wide ? 36 : 30,
                                                height: 1.2,
                                                letterSpacing: -1,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              _section == 'Archive'
                                                  ? 'Your notes, tucked away until you need them.'
                                                  : 'Little ideas. Big plans. Everything in between.',
                                              style: const TextStyle(
                                                color: muted,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        );
                                        final button = FilledButton.icon(
                                          onPressed: _ready
                                              ? () => _edit()
                                              : null,
                                          icon: const Icon(Icons.add, size: 20),
                                          label: const Text('Create a note'),
                                        );
                                        return size.maxWidth > 650
                                            ? Row(
                                                children: [
                                                  Expanded(child: heading),
                                                  const SizedBox(width: 24),
                                                  button,
                                                ],
                                              )
                                            : Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  heading,
                                                  const SizedBox(height: 22),
                                                  button,
                                                ],
                                              );
                                      },
                                    ),
                                    const SizedBox(height: 34),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children:
                                          ['All', 'Personal', 'Work', 'Ideas']
                                              .map(
                                                (category) => ChoiceChip(
                                                  label: Text(
                                                    category == 'All'
                                                        ? 'All notes'
                                                        : category,
                                                  ),
                                                  selected:
                                                      _category == category,
                                                  showCheckmark: false,
                                                  selectedColor: ink,
                                                  backgroundColor: paper,
                                                  side: BorderSide(
                                                    color: _category == category
                                                        ? ink
                                                        : const Color(
                                                            0xFFDDDFD4,
                                                          ),
                                                  ),
                                                  labelStyle: TextStyle(
                                                    color: _category == category
                                                        ? Colors.white
                                                        : muted,
                                                    fontSize: 12,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 8,
                                                      ),
                                                  onSelected: (_) => setState(
                                                    () => _category = category,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                    ),
                                    const SizedBox(height: 22),
                                    Row(
                                      children: [
                                        Text(
                                          '${filtered.length} ${filtered.length == 1 ? 'note' : 'notes'}',
                                          style: const TextStyle(
                                            color: muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const Spacer(),
                                        DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: _sort,
                                            style: const TextStyle(
                                              color: muted,
                                              fontSize: 12,
                                            ),
                                            icon: const Icon(
                                              Icons.keyboard_arrow_down,
                                              size: 18,
                                              color: muted,
                                            ),
                                            items: ['Last edited', 'Title A–Z']
                                                .map(
                                                  (s) => DropdownMenuItem(
                                                    value: s,
                                                    child: Text(s),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (value) =>
                                                setState(() => _sort = value!),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        _viewButton(
                                          Icons.grid_view_rounded,
                                          false,
                                        ),
                                        _viewButton(
                                          Icons.view_list_rounded,
                                          true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (filtered.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: _empty(),
                              ),
                            if (filtered.isNotEmpty)
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(
                                  wide ? 44 : 22,
                                  0,
                                  wide ? 44 : 22,
                                  32,
                                ),
                                sliver: SliverLayoutBuilder(
                                  builder: (context, constraints) => SliverGrid(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: _list
                                              ? 1
                                              : (constraints.crossAxisExtent /
                                                        270)
                                                    .floor()
                                                    .clamp(1, 4),
                                          mainAxisExtent: _list ? 184 : 284,
                                          crossAxisSpacing: 18,
                                          mainAxisSpacing: 18,
                                        ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) => NoteCard(
                                        note: filtered[index],
                                        compact: _list,
                                        onOpen: () => _edit(filtered[index]),
                                        onAction: (action) =>
                                            _action(filtered[index], action),
                                      ),
                                      childCount: filtered.length,
                                    ),
                                  ),
                                ),
                              ),
                            if (filtered.isNotEmpty)
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 30),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_outlined,
                                        size: 14,
                                        color: muted,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'A little more space for what’s on your mind.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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

  Widget _viewButton(IconData icon, bool list) => IconButton(
    tooltip: list ? 'List view' : 'Grid view',
    onPressed: () => setState(() => _list = list),
    style: IconButton.styleFrom(
      backgroundColor: _list == list
          ? const Color(0xFFE8EADF)
          : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    icon: Icon(icon, size: 18, color: _list == list ? ink : muted),
  );

  Widget _empty() => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.note_alt_outlined, size: 46, color: muted),
          const SizedBox(height: 20),
          Text(
            _search.text.isNotEmpty
                ? 'No matching thoughts yet.'
                : 'A fresh page awaits.',
            style: const TextStyle(fontFamily: 'Georgia', fontSize: 26),
          ),
          const SizedBox(height: 10),
          Text(
            _search.text.isNotEmpty
                ? 'Try another word or a different category.'
                : _section == 'Archive'
                ? 'Archived notes will appear here.'
                : _section == 'Pinned notes'
                ? 'Pin a note using its menu to keep it close.'
                : 'Create your first note and make yourself at home.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted),
          ),
        ],
      ),
    ),
  );

  Widget _sidebar() => Container(
    decoration: const BoxDecoration(
      color: Color(0xFFF0F1E9),
      border: Border(right: BorderSide(color: Color(0xFFE1E3D8))),
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                AppLogo(size: 31),
                SizedBox(width: 9),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'SolidRecord',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(left: 40, top: 4),
              child: Text(
                'THINK. WRITE. KEEP.',
                style: TextStyle(color: muted, fontSize: 8, letterSpacing: 1.8),
              ),
            ),
            const SizedBox(height: 48),
            const Padding(
              padding: EdgeInsets.only(left: 14, bottom: 16),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.8,
                ),
              ),
            ),
            _nav(
              'All notes',
              Icons.dashboard_outlined,
              _notes.where((n) => !n.archived).length,
            ),
            _nav(
              'Pinned notes',
              Icons.push_pin_outlined,
              _notes.where((n) => !n.archived && n.pinned).length,
            ),
            _nav(
              'Archive',
              Icons.inventory_2_outlined,
              _notes.where((n) => n.archived).length,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE7EADC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 24,
                    color: Color(0xFF727A59),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Make room for ideas.',
                    style: TextStyle(fontFamily: 'Georgia', fontSize: 19),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You don’t have to remember everything. Just write it down.',
                    style: TextStyle(fontSize: 12, height: 1.7, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(
                  _ready
                      ? Icons.check_circle_outline
                      : Icons.cloud_off_outlined,
                  size: 14,
                  color: muted,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _ready
                        ? 'Stored on this device'
                        : 'Local storage unavailable',
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _nav(String label, IconData icon, int count) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: _section == label ? const Color(0xFFE1E5D4) : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () {
          setState(() {
            _section = label;
            _category = 'All';
          });
          if (MediaQuery.sizeOf(context).width < 1000) Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              Icon(icon, size: 19, color: _section == label ? ink : muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: _section == label ? ink : muted,
                    fontWeight: _section == label
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onOpen,
    required this.onAction,
    required this.compact,
  });
  final Note note;
  final VoidCallback onOpen;
  final ValueChanged<String> onAction;
  final bool compact;
  @override
  Widget build(BuildContext context) => Material(
    color: colors[note.color],
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    note.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF686B5F),
                    ),
                  ),
                ),
                const Spacer(),
                if (note.pinned)
                  const Icon(
                    Icons.push_pin_rounded,
                    size: 14,
                    color: Color(0xFF71765D),
                  ),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: PopupMenuButton<String>(
                    tooltip: 'Note options',
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_horiz, size: 20, color: muted),
                    onSelected: onAction,
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: Text(note.pinned ? 'Unpin note' : 'Pin note'),
                      ),
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(
                          note.archived ? 'Restore note' : 'Archive note',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete note',
                          style: TextStyle(color: accent),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              note.title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 23,
                height: 1.25,
                color: ink,
                letterSpacing: -.4,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                note.body,
                maxLines: compact ? 1 : 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.8,
                  color: Color(0xFF6D7065),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  noteDate(note.updated),
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
                const Spacer(),
                const Icon(Icons.north_east, size: 15, color: muted),
                const SizedBox(width: 6),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

String noteDate(DateTime date) {
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (days == 0) return 'Edited today';
  if (days == 1) return 'Edited yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.note});
  final Note? note;
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController _title, _body;
  late String _category;
  late int _color;
  late bool _pinned;
  bool _leaving = false;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
    _category = widget.note?.category ?? 'Personal';
    _color = widget.note?.color ?? 0;
    _pinned = widget.note?.pinned ?? false;
    _title.addListener(_refresh);
    _body.addListener(_refresh);
  }

  void _refresh() => setState(() {});
  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _title.text != (widget.note?.title ?? '') ||
      _body.text != (widget.note?.body ?? '') ||
      _category != (widget.note?.category ?? 'Personal') ||
      _color != (widget.note?.color ?? 0) ||
      _pinned != (widget.note?.pinned ?? false);

  Future<void> _back() async {
    if (_leaving) return;
    if (_dirty) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Leave this page?'),
          content: const Text('Your changes haven’t been saved yet.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep writing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard changes'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  void _save() {
    if (_title.text.trim().isEmpty && _body.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Give your note a title or a thought first.'),
        ),
      );
      return;
    }
    final note = Note(
      id: widget.note?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim().isEmpty ? 'Untitled note' : _title.text.trim(),
      body: _body.text.trim(),
      updated: DateTime.now(),
      category: _category,
      color: _color,
      pinned: _pinned,
      archived: widget.note?.archived ?? false,
    );
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, note);
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 700;
    final words = _body.text.trim().isEmpty
        ? 0
        : _body.text.trim().split(RegExp(r'\s+')).length;
    return PopScope(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 72,
          backgroundColor: paper,
          leading: IconButton(
            onPressed: _back,
            tooltip: 'Back to notes',
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            widget.note == null ? 'A new thought' : 'Your notebook',
            style: const TextStyle(fontSize: 14, color: muted),
          ),
          actions: [
            if (wide)
              Text(
                _dirty ? 'Unsaved changes' : 'Ready to write',
                style: const TextStyle(fontSize: 11, color: muted),
              ),
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onPressed: _save,
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Save note'),
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 44 : 22,
                  wide ? 38 : 16,
                  wide ? 44 : 22,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _category,
                            style: const TextStyle(color: ink, fontSize: 13),
                            items: ['Personal', 'Work', 'Ideas']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _category = value!),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            colors.length,
                            (index) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Semantics(
                                label: 'Note color ${index + 1}',
                                selected: _color == index,
                                button: true,
                                child: InkWell(
                                  onTap: () => setState(() => _color = index),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: colors[index],
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _color == index
                                            ? ink
                                            : const Color(0xFFDDDFD4),
                                        width: _color == index ? 2 : 1,
                                      ),
                                    ),
                                    child: _color == index
                                        ? const Icon(Icons.check, size: 14)
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: _pinned ? 'Unpin note' : 'Pin note',
                          onPressed: () => setState(() => _pinned = !_pinned),
                          icon: Icon(
                            _pinned ? Icons.push_pin : Icons.push_pin_outlined,
                            size: 20,
                            color: _pinned ? accent : muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(wide ? 34 : 22),
                        decoration: BoxDecoration(
                          color: colors[_color],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _title,
                              maxLines: 2,
                              minLines: 1,
                              maxLength: 150,
                              textCapitalization: TextCapitalization.sentences,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: wide ? 34 : 28,
                                height: 1.3,
                                color: ink,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Give it a title...',
                                counterText: '',
                                hintStyle: TextStyle(color: muted),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: TextField(
                                controller: _body,
                                expands: true,
                                maxLines: null,
                                minLines: null,
                                textAlignVertical: TextAlignVertical.top,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.9,
                                  color: ink,
                                ),
                                decoration: const InputDecoration(
                                  hintText:
                                      'Let your thoughts find a home here…',
                                  hintStyle: TextStyle(color: muted),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          '$words ${words == 1 ? 'word' : 'words'} · ${_body.text.length} characters',
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                        if (wide) const Spacer(),
                        if (wide)
                          const Text(
                            'Make it yours.',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontStyle: FontStyle.italic,
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
