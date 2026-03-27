// lib/screens/adventures_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../models/models.dart';

class AdventuresScreen extends StatefulWidget {
  const AdventuresScreen({super.key});
  @override
  State<AdventuresScreen> createState() => _AdventuresScreenState();
}

class _AdventuresScreenState extends State<AdventuresScreen> {
  String _typeFilter = 'All';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<AdventureProvider>();
    final auth = context.read<AuthProvider>();

    final filtered = provider.adventures.where((a) {
      if (_typeFilter != 'All' &&
          a.type != _typeFilter.toLowerCase().split(' ')[0]) return false;
      if (_statusFilter == 'Todo 📋' && a.status != 'todo') return false;
      if (_statusFilter == 'Done ✅' && a.status != 'done') return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Adventures'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.accent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton:
          GradientFAB(onPressed: () => _showForm(context, auth.uid!, null)),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(children: [
              FilterChipRow(
                options: const ['All', 'Todo 📋', 'Done ✅'],
                selected: _statusFilter,
                onSelect: (v) => setState(() => _statusFilter = v),
              ),
              const SizedBox(height: 6),
              FilterChipRow(
                options: [
                  'All',
                  ...AdventureTypes.all.map((t) => '${t['icon']} ${t['label']}')
                ],
                selected: _typeFilter,
                onSelect: (v) => setState(() => _typeFilter = v),
              ),
              const SizedBox(height: 8),
            ])),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateWidget(
                  icon: '🏔️',
                  title: 'No adventures yet',
                  subtitle: 'Record your epic journeys.',
                  ctaLabel: '+ Add Adventure',
                  onCta: () => _showForm(context, auth.uid!, null))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) => _AdventureCard(
                    adv: filtered[i],
                    isDark: isDark,
                    onEdit: () => _showForm(context, auth.uid!, filtered[i]),
                    onDelete: () async {
                      final ok = await showConfirmDialog(
                          context, 'Delete this adventure?');
                      if (ok == true) provider.delete(filtered[i].id);
                    },
                    onToggle: () => provider.toggle(filtered[i]),
                  ),
                ),
        ),
      ]),
    );
  }

  void _showForm(BuildContext context, String uid, AdventureModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AdventureForm(uid: uid, existing: existing),
    );
  }
}

class _AdventureCard extends StatelessWidget {
  final AdventureModel adv;
  final bool isDark;
  final VoidCallback onEdit, onDelete, onToggle;
  const _AdventureCard(
      {required this.adv,
      required this.isDark,
      required this.onEdit,
      required this.onDelete,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final type = AdventureTypes.all.firstWhere((t) => t['id'] == adv.type,
        orElse: () => {'icon': '⚡', 'label': 'Other'});
    final isDone = adv.status == 'done';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBox(
            icon: type['icon']!,
            bgColor: isDone ? AppColors.greenLight : AppColors.accentLight,
            size: 46),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(adv.title,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDone
                      ? AppColors.green
                      : (isDark ? AppColors.textDark : AppColors.textLight),
                  decoration: isDone ? TextDecoration.lineThrough : null)),
          if (adv.location != null)
            Text('📍 ${adv.location}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.text2Light)),
          if (adv.date != null)
            Text('📅 ${_fmt(adv.date!)}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.text2Light)),
          if (adv.notes != null)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(adv.notes!,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.text2Light),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: [
            TagChip(
                label: isDone ? '✅ Done' : '📋 Todo',
                color: isDone ? AppColors.green : AppColors.accent,
                bgColor: isDone ? AppColors.greenLight : AppColors.accentLight),
            TagChip(
                label: '${type['icon']} ${type['label']}',
                color: AppColors.blue,
                bgColor: AppColors.blueLight),
          ]),
        ])),
        Column(children: [
          _iconBtn(isDone ? '↩️' : '✅', onToggle),
          const SizedBox(height: 4),
          _iconBtn('✏️', onEdit),
          const SizedBox(height: 4),
          _iconBtn('🗑️', onDelete, red: true),
        ]),
      ])),
    );
  }

  Widget _iconBtn(String icon, VoidCallback onTap, {bool red = false}) =>
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: red
                      ? AppColors.redLight
                      : (isDark ? AppColors.bgDark : AppColors.bgLight),
                  borderRadius: BorderRadius.circular(9)),
              child: Text(icon, style: const TextStyle(fontSize: 13))));

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _AdventureForm extends StatefulWidget {
  final String uid;
  final AdventureModel? existing;
  const _AdventureForm({required this.uid, this.existing});
  @override
  State<_AdventureForm> createState() => _AdventureFormState();
}

class _AdventureFormState extends State<_AdventureForm> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _type = 'car';
  String _status = 'todo';
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _locationCtrl.text = e.location ?? '';
      _notesCtrl.text = e.notes ?? '';
      _type = e.type;
      _status = e.status;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(26))),
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          _handle(),
          Text(widget.existing != null ? 'Edit Adventure' : 'New Adventure',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          FieldRow(
              label: 'Title',
              child: TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                      hintText: 'e.g. Manali Road Trip'))),
          FieldRow(
              label: 'Type',
              child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemCount: AdventureTypes.all.length,
                      itemBuilder: (ctx, i) {
                        final t = AdventureTypes.all[i];
                        final active = _type == t['id'];
                        return GestureDetector(
                            onTap: () => setState(() => _type = t['id']!),
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 130),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                    border: active
                                        ? null
                                        : Border.all(
                                            color: isDark
                                                ? AppColors.borderDark
                                                : AppColors.borderLight)),
                                child: Text('${t['icon']} ${t['label']}',
                                    style: TextStyle(
                                        color: active
                                            ? Colors.white
                                            : AppColors.text2Light,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 13))));
                      }))),
          FieldRow(
              label: 'Location',
              child: TextField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(hintText: 'City / Route'))),
          FieldRow(
              label: 'Date',
              child: GestureDetector(
                  onTap: () async {
                    final d = await showDatePicker(
                        context: context,
                        initialDate: _date ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2099));
                    if (d != null) setState(() => _date = d);
                  },
                  child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2C2C2E)
                              : AppColors.bgLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight)),
                      child: Text(
                          _date != null
                              ? '${_date!.day}/${_date!.month}/${_date!.year}'
                              : 'Pick date',
                          style: TextStyle(
                              color: _date != null
                                  ? (isDark
                                      ? AppColors.textDark
                                      : AppColors.textLight)
                                  : AppColors.text3Light))))),
          FieldRow(
              label: 'Status',
              child: Row(children: [
                for (final s in [
                  ['todo', '📋 Todo'],
                  ['done', '✅ Done']
                ])
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                          onTap: () => setState(() => _status = s[0]),
                          child: AnimatedContainer(
                              duration: const Duration(milliseconds: 130),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                  color: _status == s[0]
                                      ? AppColors.accent
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: _status == s[0]
                                      ? null
                                      : Border.all(
                                          color: isDark
                                              ? AppColors.borderDark
                                              : AppColors.borderLight)),
                              child: Text(s[1],
                                  style: TextStyle(
                                      color: _status == s[0]
                                          ? Colors.white
                                          : AppColors.text2Light,
                                      fontWeight: _status == s[0]
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      fontSize: 13))))),
              ])),
          FieldRow(
              label: 'Notes',
              child: TextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Details...'))),
          const SizedBox(height: 8),
          OrangeButton(
              label: widget.existing != null
                  ? 'Update Adventure'
                  : 'Save Adventure',
              fullWidth: true,
              onPressed: () async {
                if (_titleCtrl.text.isEmpty) return;
                final model = AdventureModel(
                    id: widget.existing?.id ?? const Uuid().v4(),
                    userId: widget.uid,
                    title: _titleCtrl.text.trim(),
                    type: _type,
                    status: _status,
                    location: _locationCtrl.text.isEmpty
                        ? null
                        : _locationCtrl.text.trim(),
                    notes:
                        _notesCtrl.text.isEmpty ? null : _notesCtrl.text.trim(),
                    date: _date,
                    createdAt: widget.existing?.createdAt ?? DateTime.now());
                await context.read<AdventureProvider>().save(model);
                if (mounted) Navigator.pop(context);
              }),
        ])),
      ),
    );
  }

  Widget _handle() => Container(
      width: 38,
      height: 4,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
          color: Colors.grey[300], borderRadius: BorderRadius.circular(2)));
}
