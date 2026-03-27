// lib/screens/diary/diary_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../../models/models.dart';
import '../../services/firebase_service.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});
  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _search = TextEditingController();
  String _filt = 'All';
  String _tagFilt = '';
  String _srch = '';
  bool _timeline = false;

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<DiaryProvider>();
    final auth = context.read<AuthProvider>();

    final list = provider.entries.where((e) {
      if (_srch.isNotEmpty && !e.title.toLowerCase().contains(_srch.toLowerCase()) &&
          !(e.content.toLowerCase().contains(_srch.toLowerCase()))) {
        return false;
      }
      if (_tagFilt.isNotEmpty && e.tag != _tagFilt) return false;
      if (_filt == 'Recent') {
        return DateTime.now().difference(e.date).inDays < 30;
      }
      if (_filt == 'Favourites ⭐' && !e.favorite) return false;
      return true;
    }).toList();

    final thumbColors = [0xFFFF9500,0xFF0A84FF,0xFF30D158,0xFFBF5AF2,0xFFFF453A,0xFF5AC8FA,0xFFFF2D55];

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Diary'),
        leading: IconButton(icon: const Icon(Icons.chevron_left, color: AppColors.accent),
          onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: Text(_timeline ? '🗂' : '⏱', style: const TextStyle(fontSize: 18)),
            onPressed: () => setState(() => _timeline = !_timeline),
            tooltip: _timeline ? 'Card View' : 'Timeline',
          ),
        ],
      ),
      floatingActionButton: GradientFAB(onPressed: () => _showForm(context, auth.uid!, null)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Column(children: [
          // Search with month picker
          Row(children: [
            Expanded(child: AppSearchBar(
              controller: _search, placeholder: 'Search memories...',
              onClear: () => setState(() => _srch = ''),
            )),
          ]),
          const SizedBox(height: 6),
          FilterChipRow(
            options: const ['All', 'Recent', 'Favourites ⭐'],
            selected: _filt,
            onSelect: (v) => setState(() { _filt = v; if (v != 'All') _tagFilt = ''; }),
          ),
          const SizedBox(height: 4),
          // Tag filters
          SizedBox(height: 34, child: ListView.separated(
            scrollDirection: Axis.horizontal, separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemCount: DiaryTags.all.length,
            itemBuilder: (ctx, i) {
              final t = DiaryTags.all[i];
              final active = _tagFilt == t['id'];
              return GestureDetector(
                onTap: () => setState(() => _tagFilt = active ? '' : t['id'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 130),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? Color(t['color'] as int) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: active ? null : Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                  child: Text(t['label'] as String, style: TextStyle(
                    color: active ? Colors.white : (isDark ? AppColors.text2Dark : AppColors.text2Light),
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600, fontSize: 12))));
            })),
          const SizedBox(height: 8),
        ])),
        Expanded(child: list.isEmpty
          ? EmptyStateWidget(icon: '📔', title: 'No entries found',
              subtitle: 'Start writing about your adventures.',
              ctaLabel: '+ Add Entry',
              onCta: () => _showForm(context, auth.uid!, null))
          : _timeline
            ? _buildTimeline(context, list, isDark)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                itemCount: list.length,
                itemBuilder: (ctx, i) {
                  final e = list[i];
                  final tagData = DiaryTags.all.firstWhere(
                    (t) => t['id'] == e.tag, orElse: () => <String, dynamic>{});
                  final thumbColor = Color(thumbColors[e.title.codeUnits.isNotEmpty
                    ? e.title.codeUnits[0] % thumbColors.length : 0]);
                  return _DiaryCard(
                    entry: e, isDark: isDark, thumbColor: thumbColor,
                    tagData: tagData,
                    onTap: () => _showDetail(context, e),
                    onEdit: () { Navigator.pop(context); _showForm(context, auth.uid!, e); },
                    onDelete: () async {
                      final ok = await showConfirmDialog(context, 'Delete this diary entry?');
                      if (ok == true) context.read<DiaryProvider>().delete(e.id);
                    },
                    onFavorite: () => context.read<DiaryProvider>().toggleFavorite(e),
                  );
                }),
        ),
      ]),
    );
  }

  Widget _buildTimeline(BuildContext ctx, List<DiaryModel> list, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final e = list[i];
        final tagData = DiaryTags.all.firstWhere((t) => t['id'] == e.tag, orElse: () => <String, dynamic>{});
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(width: 60, child: Column(children: [
              const SizedBox(height: 6),
              Container(width: 12, height: 12, decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tagData.isNotEmpty ? Color(tagData['color'] as int) : AppColors.accent)),
              if (i < list.length - 1)
                Expanded(child: Container(width: 2, color: isDark ? AppColors.borderDark : AppColors.borderLight)),
            ])),
            Expanded(child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(onTap: () => _showDetail(ctx, e), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.date.toString().substring(0,10), style: const TextStyle(fontSize: 11, color: AppColors.text2Light, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(e.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textDark : AppColors.textLight)),
                if (e.location != null) Text('📍 ${e.location}', style: const TextStyle(fontSize: 12, color: AppColors.text2Light)),
                if (tagData.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6),
                  child: TagChip(label: tagData['label'] as String,
                    color: Color(tagData['color'] as int),
                    bgColor: Color(tagData['color'] as int).withOpacity(0.15))),
              ])),
            )),
          ]),
        );
      });
  }

  void _showDetail(BuildContext context, DiaryModel e) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.read<AuthProvider>();
    final tagData = DiaryTags.all.firstWhere((t) => t['id'] == e.tag, orElse: () => <String, dynamic>{});
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 38, height: 4, margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          Text(e.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(spacing: 6, children: [
            TagChip(label: '📅 ${e.date.toString().substring(0,10)}', color: AppColors.text2Light, bgColor: isDark ? AppColors.bgDark : AppColors.bgLight),
            if (e.location != null) TagChip(label: '📍 ${e.location}', color: AppColors.text2Light, bgColor: isDark ? AppColors.bgDark : AppColors.bgLight),
            if (tagData.isNotEmpty) TagChip(label: tagData['label'] as String,
              color: Color(tagData['color'] as int),
              bgColor: Color(tagData['color'] as int).withOpacity(0.15)),
          ]),
          if (e.mood != null) Padding(padding: const EdgeInsets.only(top: 10),
            child: Text(e.mood!, style: const TextStyle(fontSize: 36))),
          if (e.thumbMediaUrl != null) Padding(
            padding: const EdgeInsets.only(top: 10),
            child: ClipRRect(borderRadius: BorderRadius.circular(12),
              child: Image.network(e.thumbMediaUrl!, height: 200, width: double.infinity, fit: BoxFit.cover))),
          const SizedBox(height: 12),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 300),
            child: SingleChildScrollView(
              child: Text(e.content.isEmpty ? '(no content)' : e.content,
                style: TextStyle(fontSize: 15, height: 1.9,
                  color: isDark ? AppColors.textDark : AppColors.textLight)))),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: GhostButton(label: '✏️ Edit',
              onPressed: () { Navigator.pop(ctx); _showForm(context, auth.uid!, e); })),
            const SizedBox(width: 8),
            Expanded(child: DangerButton(label: '🗑️ Delete', 
              onPressed: () async {
                Navigator.pop(ctx);
                final ok = await showConfirmDialog(context, 'Delete this entry?');
                if (ok == true) context.read<DiaryProvider>().delete(e.id);
              })),
          ]),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, String uid, DiaryModel? existing) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => _DiaryForm(uid: uid, existing: existing),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  final DiaryModel entry;
  final bool isDark;
  final Color thumbColor;
  final Map<String, dynamic> tagData;
  final VoidCallback onTap, onEdit, onDelete, onFavorite;

  const _DiaryCard({required this.entry, required this.isDark, required this.thumbColor,
    required this.tagData, required this.onTap, required this.onEdit,
    required this.onDelete, required this.onFavorite});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Thumbnail
          Container(width: 70, height: 70,
            decoration: BoxDecoration(
              color: entry.thumbMediaUrl != null ? null : thumbColor,
              borderRadius: BorderRadius.circular(13)),
            child: entry.thumbMediaUrl != null
              ? ClipRRect(borderRadius: BorderRadius.circular(13),
                  child: Image.network(entry.thumbMediaUrl!, fit: BoxFit.cover))
              : Center(child: Text(entry.thumbEmoji ?? entry.mood ?? '📖',
                  style: const TextStyle(fontSize: 26)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textDark : AppColors.textLight)),
            const SizedBox(height: 4),
            Wrap(spacing: 5, children: [
              if (entry.location != null) TagChip(label: entry.location!,
                color: AppColors.text2Light, bgColor: isDark ? AppColors.bgDark : AppColors.bgLight),
              if (tagData.isNotEmpty) TagChip(label: tagData['label'] as String,
                color: Color(tagData['color'] as int),
                bgColor: Color(tagData['color'] as int).withOpacity(0.15)),
            ]),
            const SizedBox(height: 4),
            Text(entry.content, style: const TextStyle(fontSize: 12, color: AppColors.text2Light),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          ])),
        ]),
        const Divider(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          _actionBtn(entry.favorite ? '❤️' : '🤍', onFavorite),
          const SizedBox(width: 12),
          _actionBtn('✏️', onEdit),
          const SizedBox(width: 12),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.redLight, borderRadius: BorderRadius.circular(8)),
            child: GestureDetector(onTap: onDelete,
              child: const Text('🗑️', style: TextStyle(fontSize: 17)))),
        ]),
      ])),
    );
  }

  Widget _actionBtn(String icon, VoidCallback onTap) =>
    GestureDetector(onTap: onTap,
      child: Text(icon, style: const TextStyle(fontSize: 17)));
}

class _DiaryForm extends StatefulWidget {
  final String uid;
  final DiaryModel? existing;
  const _DiaryForm({required this.uid, this.existing});
  @override
  State<_DiaryForm> createState() => _DiaryFormState();
}

class _DiaryFormState extends State<_DiaryForm> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String? _tag, _mood, _thumbEmoji;
  DateTime _date = DateTime.now();
  File? _thumbFile;
  bool _saving = false;

  final _moods = ['😊','😢','😤','😌','🤩','😨','🥺','😂','🔥','💪','😍','🤯'];
  final _thumbEmojis = ['🏔️','🏖️','🌆','🌄','🏛️','🌿','❄️','🏜️','🌊','🗼','🏕️','🎭'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _locationCtrl.text = e.location ?? '';
      _contentCtrl.text = e.content;
      _tag = e.tag; _mood = e.mood;
      _thumbEmoji = e.thumbEmoji; _date = e.date;
    }
  }

  @override
  void dispose() { _titleCtrl.dispose(); _locationCtrl.dispose(); _contentCtrl.dispose(); super.dispose(); }

  Future<void> _pickThumb() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _thumbFile = File(img.path));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 38, height: 4, margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          Text(widget.existing != null ? 'Edit Entry' : 'New Entry',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Expanded(child: SingleChildScrollView(child: Column(children: [
            FieldRow(label: 'Title', child: TextField(controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'What happened?'))),
            Row(children: [
              Expanded(child: FieldRow(label: 'Date', child: GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(context: context,
                    initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2099));
                  if (d != null) setState(() => _date = d);
                },
                child: Container(padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2C2C2E) : AppColors.bgLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                  child: Text('${_date.day}/${_date.month}/${_date.year}',
                    style: TextStyle(color: isDark ? AppColors.textDark : AppColors.textLight)))))),
              const SizedBox(width: 10),
              Expanded(child: FieldRow(label: 'Location', child: TextField(controller: _locationCtrl,
                decoration: const InputDecoration(hintText: 'City...')))),
            ]),
            // Thumbnail
            FieldRow(label: 'Thumbnail', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, runSpacing: 6, children: _thumbEmojis.map((em) =>
                GestureDetector(onTap: () => setState(() { _thumbEmoji = em; _thumbFile = null; }),
                  child: AnimatedContainer(duration: const Duration(milliseconds: 130),
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: _thumbEmoji == em && _thumbFile == null ? AppColors.accentLight : (isDark ? AppColors.bgDark : AppColors.bgLight),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _thumbEmoji == em && _thumbFile == null ? AppColors.accent : (isDark ? AppColors.borderDark : AppColors.borderLight))),
                    child: Center(child: Text(em, style: const TextStyle(fontSize: 20)))))).toList()),
              const SizedBox(height: 8),
              UploadCardWidget(
                label: 'Or choose from gallery', previewUrl: _thumbFile?.path,
                onTap: _pickThumb, note: 'Image or video',
                onView: _thumbFile != null ? () {} : null,
              ),
            ])),
            // Mood
            FieldRow(label: 'Mood', child: Wrap(spacing: 6, runSpacing: 6, children: _moods.map((m) =>
              GestureDetector(onTap: () => setState(() => _mood = _mood == m ? null : m),
                child: AnimatedContainer(duration: const Duration(milliseconds: 130),
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: _mood == m ? AppColors.accentLight : (isDark ? AppColors.bgDark : AppColors.bgLight),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _mood == m ? AppColors.accent : (isDark ? AppColors.borderDark : AppColors.borderLight))),
                  child: Text(m, style: const TextStyle(fontSize: 18))))).toList())),
            // Tag
            FieldRow(label: 'Tag', child: SizedBox(height: 34,
              child: ListView.separated(scrollDirection: Axis.horizontal,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemCount: DiaryTags.all.length,
                itemBuilder: (ctx, i) {
                  final t = DiaryTags.all[i];
                  final active = _tag == t['id'];
                  return GestureDetector(onTap: () => setState(() => _tag = active ? null : t['id'] as String),
                    child: AnimatedContainer(duration: const Duration(milliseconds: 130),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? Color(t['color'] as int) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: active ? null : Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                      child: Text(t['label'] as String, style: TextStyle(
                        color: active ? Colors.white : (isDark ? AppColors.text2Dark : AppColors.text2Light),
                        fontWeight: active ? FontWeight.w700 : FontWeight.w600, fontSize: 12))));
                }))),
            FieldRow(label: 'Entry', child: TextField(controller: _contentCtrl, maxLines: 6,
              decoration: const InputDecoration(hintText: 'Write your story...'))),
            OrangeButton(
              label: _saving ? 'Saving...' : (widget.existing != null ? 'Update Entry' : 'Save Entry'),
              fullWidth: true, isLoading: _saving,
              onPressed: () async {
                if (_titleCtrl.text.isEmpty) return;
                setState(() => _saving = true);
                String? mediaUrl = widget.existing?.thumbMediaUrl;
                if (_thumbFile != null) {
                  mediaUrl = await FirebaseService().uploadFile(
                    file: _thumbFile!, path: AppConstants.diaryMediaPath,
                    filename: '${widget.uid}_${const Uuid().v4()}.jpg');
                }
                final model = DiaryModel(
                  id: widget.existing?.id ?? const Uuid().v4(),
                  userId: widget.uid, title: _titleCtrl.text.trim(),
                  content: _contentCtrl.text.trim(),
                  location: _locationCtrl.text.isEmpty ? null : _locationCtrl.text.trim(),
                  tag: _tag, mood: _mood, thumbEmoji: _thumbEmoji,
                  thumbMediaUrl: mediaUrl,
                  favorite: widget.existing?.favorite ?? false,
                  date: _date, createdAt: widget.existing?.createdAt ?? DateTime.now());
                await context.read<DiaryProvider>().save(model);
                setState(() => _saving = false);
                if (mounted) Navigator.pop(context);
              }),
          ]))),
        ]),
      ),
    );
  }
}
