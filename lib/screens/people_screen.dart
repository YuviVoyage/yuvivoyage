// lib/screens/people/people_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../../models/models.dart';
import '../../services/firebase_service.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});
  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final _search = TextEditingController();
  String _srch = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PeopleProvider>();
    final auth = context.read<AuthProvider>();
    final list = provider.people
        .where((p) =>
            _srch.isEmpty ||
            p.name.toLowerCase().contains(_srch.toLowerCase()) ||
            (p.where?.toLowerCase().contains(_srch.toLowerCase()) ?? false))
        .toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
          title: const Text('People Met'),
          leading: IconButton(
              icon: const Icon(Icons.chevron_left, color: AppColors.accent),
              onPressed: () => Navigator.pop(context))),
      floatingActionButton:
          GradientFAB(onPressed: () => _showForm(context, auth.uid!, null)),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: AppSearchBar(
                controller: _search,
                placeholder: 'Search by name, place...',
                onClear: () => setState(() => _srch = ''))),
        Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    '${list.length} ${list.length == 1 ? "person" : "people"}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.text2Light)))),
        Expanded(
            child: list.isEmpty
                ? EmptyStateWidget(
                    icon: '🤝',
                    title: 'No people yet',
                    subtitle: 'Log the amazing people you meet.',
                    ctaLabel: '+ Add Person',
                    onCta: () => _showForm(context, auth.uid!, null))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) => _PersonCard(
                          person: list[i],
                          isDark: isDark,
                          onTap: () => _showDetail(context, list[i]),
                          onEdit: () => _showForm(context, auth.uid!, list[i]),
                          onDelete: () async {
                            final ok = await showConfirmDialog(
                                context, 'Remove this person?');
                            if (ok == true)
                              context.read<PeopleProvider>().delete(list[i].id);
                          },
                        ))),
      ]),
    );
  }

  void _showDetail(BuildContext context, PersonModel p) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88),
        decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(26))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          // Avatar + info
          Row(children: [
            _avatarWidget(p, 72, 22),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(p.name,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: isDark
                              ? AppColors.textDark
                              : AppColors.textLight)),
                  if (p.category != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: TagChip(label: p.category!)),
                  if (p.nationality != null)
                    Text(p.nationality!,
                        style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700)),
                  if (p.profession != null)
                    Text(p.profession!,
                        style: const TextStyle(
                            color: AppColors.text2Light, fontSize: 13)),
                ])),
          ]),
          const SizedBox(height: 14),
          if (p.where != null || p.when != null)
            AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  if (p.where != null) _metInfo('MET AT', p.where!),
                  if (p.where != null && p.when != null)
                    const SizedBox(width: 20),
                  if (p.when != null)
                    _metInfo('WHEN',
                        '${p.when!.day}/${p.when!.month}/${p.when!.year}'),
                ])),
          const SizedBox(height: 10),
          if (p.trips != null && p.trips!.isNotEmpty)
            AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel(text: '🗺️ Trips Together'),
                      Text(p.trips!,
                          style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.textLight)),
                    ])),
          if (p.trips != null) const SizedBox(height: 10),
          // Socials — clickable
          const SectionLabel(text: 'Social & Contact'),
          Expanded(
              child: SingleChildScrollView(
                  child: Column(children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in SocialPlatforms.all)
                if (p.socials[s['key']] != null &&
                    p.socials[s['key']]!.isNotEmpty)
                  GestureDetector(
                    onTap: () async {
                      final val = p.socials[s['key']]!;
                      final urlStr = '${s['urlPrefix']}$val';
                      final uri = Uri.parse(urlStr);
                      if (await canLaunchUrl(uri)) launchUrl(uri);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                          color: Color(s['color'] as int).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(s['icon'] as String,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s['label'] as String,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.text2Light,
                                      fontWeight: FontWeight.w700)),
                              Text(p.socials[s['key']]!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(s['color'] as int))),
                            ]),
                      ]),
                    ),
                  ),
            ]),
            if (p.notes != null && p.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel(text: '💬 Notes'),
                        Text(p.notes!,
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.textLight)),
                      ])),
            ],
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                  child: GhostButton(
                      label: '✏️ Edit',
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showForm(
                            context, context.read<AuthProvider>().uid!, p);
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: DangerButton(
                      label: '🗑️ Delete',
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final ok = await showConfirmDialog(
                            context, 'Remove this person?');
                        if (ok == true)
                          context.read<PeopleProvider>().delete(p.id);
                      })),
            ]),
          ]))),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, String uid, PersonModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PersonForm(uid: uid, existing: existing),
    );
  }

  Widget _metInfo(String label, String value) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 10,
                color: AppColors.text2Light,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]);

  Widget _avatarWidget(PersonModel p, double size, double fontSize) =>
      Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(size / 3)),
          child: p.avatarUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(size / 3),
                  child: Image.network(p.avatarUrl!, fit: BoxFit.cover))
              : Center(
                  child: Text(p.avatar, style: TextStyle(fontSize: fontSize))));
}

class _PersonCard extends StatelessWidget {
  final PersonModel person;
  final bool isDark;
  final VoidCallback onTap, onEdit, onDelete;
  const _PersonCard(
      {required this.person,
      required this.isDark,
      required this.onTap,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
          onTap: onTap,
          child: Row(children: [
            _avatar(),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Expanded(
                        child: Text(person.name,
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.textDark
                                    : AppColors.textLight))),
                    if (person.category != null)
                      TagChip(label: person.category!),
                  ]),
                  if (person.nationality != null || person.profession != null)
                    Text(
                        '${person.nationality ?? ''}${person.profession != null ? ' · ${person.profession}' : ''}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Row(children: [
                    if (person.where != null)
                      Text('📍 ${person.where}',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.text2Light)),
                    if (person.when != null)
                      Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                              '📅 ${person.when!.day}/${person.when!.month}/${person.when!.year}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.text2Light))),
                  ]),
                ])),
            Row(children: [
              for (final s in SocialPlatforms.all.take(4))
                if (person.socials[s['key']] != null &&
                    person.socials[s['key']]!.isNotEmpty)
                  Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(s['icon'] as String,
                          style: const TextStyle(fontSize: 16))),
            ]),
          ])),
    );
  }

  Widget _avatar() => Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(16)),
      child: person.avatarUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(person.avatarUrl!, fit: BoxFit.cover))
          : Center(
              child:
                  Text(person.avatar, style: const TextStyle(fontSize: 22))));
}

class _PersonForm extends StatefulWidget {
  final String uid;
  final PersonModel? existing;
  const _PersonForm({required this.uid, this.existing});
  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  final _nameCtrl = TextEditingController();
  final _natCtrl = TextEditingController();
  final _profCtrl = TextEditingController();
  final _whereCtrl = TextEditingController();
  final _tripsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final Map<String, TextEditingController> _socialCtrls = {};
  String _avatar = '👤';
  String? _category;
  DateTime? _when;
  File? _avatarFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final s in SocialPlatforms.all) {
      _socialCtrls[s['key'] as String] = TextEditingController();
    }
    if (widget.existing != null) {
      final e = widget.existing!;
      _nameCtrl.text = e.name;
      _natCtrl.text = e.nationality ?? '';
      _profCtrl.text = e.profession ?? '';
      _whereCtrl.text = e.where ?? '';
      _tripsCtrl.text = e.trips ?? '';
      _notesCtrl.text = e.notes ?? '';
      _avatar = e.avatar;
      _category = e.category;
      _when = e.when;
      for (final s in SocialPlatforms.all) {
        _socialCtrls[s['key']]?.text = e.socials[s['key']] ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _natCtrl.dispose();
    _profCtrl.dispose();
    _whereCtrl.dispose();
    _tripsCtrl.dispose();
    _notesCtrl.dispose();
    for (final c in _socialCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final personAvatars = [
      '👤',
      '👨',
      '👩',
      '🧑',
      '👴',
      '👵',
      '🧔',
      '🧕',
      '🧒'
    ];
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(26))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          Text(widget.existing != null ? 'Edit Person' : 'Add Person',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Expanded(
              child: SingleChildScrollView(
                  child: Column(children: [
            FieldRow(
                label: 'Name',
                child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(hintText: 'Full name'))),
            FieldRow(
                label: 'Category',
                child: SizedBox(
                    height: 34,
                    child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemCount: PersonCategories.all.length,
                        itemBuilder: (ctx, i) {
                          final c = PersonCategories.all[i];
                          final active = _category == c;
                          return GestureDetector(
                              onTap: () =>
                                  setState(() => _category = active ? null : c),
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
                                  child: Text(c,
                                      style: TextStyle(
                                          color: active
                                              ? Colors.white
                                              : (isDark
                                                  ? AppColors.text2Dark
                                                  : AppColors.text2Light),
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 12))));
                        }))),
            // Avatar
            FieldRow(
                label: 'Avatar',
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: personAvatars
                              .map((av) => GestureDetector(
                                  onTap: () => setState(() {
                                        _avatar = av;
                                        _avatarFile = null;
                                      }),
                                  child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 130),
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: _avatar == av &&
                                                  _avatarFile == null
                                              ? AppColors.accentLight
                                              : (isDark
                                                  ? AppColors.bgDark
                                                  : AppColors.bgLight),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: _avatar == av &&
                                                      _avatarFile == null
                                                  ? AppColors.accent
                                                  : (isDark
                                                      ? AppColors.borderDark
                                                      : AppColors
                                                          .borderLight))),
                                      child: Center(
                                          child: Text(av,
                                              style: const TextStyle(
                                                  fontSize: 22))))))
                              .toList()),
                      const SizedBox(height: 8),
                      UploadCardWidget(
                          label: 'Upload from Gallery/Camera',
                          previewUrl: _avatarFile?.path,
                          onTap: () async {
                            final img = await ImagePicker()
                                .pickImage(source: ImageSource.gallery);
                            if (img != null)
                              setState(() => _avatarFile = File(img.path));
                          },
                          note: 'PNG/JPG'),
                    ])),
            Row(children: [
              Expanded(
                  child: FieldRow(
                      label: 'Nationality',
                      child: TextField(
                          controller: _natCtrl,
                          decoration:
                              const InputDecoration(hintText: 'Country')))),
              const SizedBox(width: 10),
              Expanded(
                  child: FieldRow(
                      label: 'Profession',
                      child: TextField(
                          controller: _profCtrl,
                          decoration: const InputDecoration(hintText: 'Job')))),
            ]),
            Row(children: [
              Expanded(
                  child: FieldRow(
                      label: 'Where Met',
                      child: TextField(
                          controller: _whereCtrl,
                          decoration:
                              const InputDecoration(hintText: 'City')))),
              const SizedBox(width: 10),
              Expanded(
                  child: FieldRow(
                      label: 'When',
                      child: GestureDetector(
                          onTap: () async {
                            final d = await showDatePicker(
                                context: context,
                                initialDate: _when ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2099));
                            if (d != null) setState(() => _when = d);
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
                                  _when != null
                                      ? '${_when!.day}/${_when!.month}/${_when!.year}'
                                      : 'Pick date',
                                  style: TextStyle(
                                      color: _when != null
                                          ? (isDark
                                              ? AppColors.textDark
                                              : AppColors.textLight)
                                          : AppColors.text3Light)))))),
            ]),
            FieldRow(
                label: '🗺️ Trips Together',
                child: TextField(
                    controller: _tripsCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        hintText: 'Manali 2024, Goa 2023...'))),
            const Divider(),
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('📱 SOCIAL & CONTACT',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: AppColors.text2Light))),
            GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8),
                itemCount: SocialPlatforms.all.length,
                itemBuilder: (ctx, i) {
                  final s = SocialPlatforms.all[i];
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s['icon']} ${s['label']}',
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.text2Light,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        TextField(
                            controller: _socialCtrls[s['key']],
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                                hintText: s['key'] == 'email'
                                    ? 'email@'
                                    : '@username')),
                      ]);
                }),
            const SizedBox(height: 12),
            FieldRow(
                label: '💬 Notes',
                child: TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'Their story, memories...'))),
            OrangeButton(
                label: _saving
                    ? 'Saving...'
                    : (widget.existing != null
                        ? 'Update Person'
                        : 'Save Person'),
                fullWidth: true,
                isLoading: _saving,
                onPressed: () async {
                  if (_nameCtrl.text.isEmpty) return;
                  setState(() => _saving = true);
                  String? avatarUrl = widget.existing?.avatarUrl;
                  if (_avatarFile != null) {
                    avatarUrl = await FirebaseService().uploadFile(
                        file: _avatarFile!,
                        path: AppConstants.peoplePhotosPath,
                        filename: '${widget.uid}_${const Uuid().v4()}.jpg');
                  }
                  final socials = <String, String>{};
                  for (final s in SocialPlatforms.all) {
                    final val = _socialCtrls[s['key']]?.text.trim() ?? '';
                    if (val.isNotEmpty) socials[s['key'] as String] = val;
                  }
                  final model = PersonModel(
                      id: widget.existing?.id ?? const Uuid().v4(),
                      userId: widget.uid,
                      name: _nameCtrl.text.trim(),
                      category: _category,
                      nationality:
                          _natCtrl.text.isEmpty ? null : _natCtrl.text.trim(),
                      profession:
                          _profCtrl.text.isEmpty ? null : _profCtrl.text.trim(),
                      where: _whereCtrl.text.isEmpty
                          ? null
                          : _whereCtrl.text.trim(),
                      when: _when,
                      avatar: _avatar,
                      avatarUrl: avatarUrl,
                      notes: _notesCtrl.text.isEmpty
                          ? null
                          : _notesCtrl.text.trim(),
                      trips: _tripsCtrl.text.isEmpty
                          ? null
                          : _tripsCtrl.text.trim(),
                      socials: socials,
                      createdAt: widget.existing?.createdAt ?? DateTime.now());
                  await context.read<PeopleProvider>().save(model);
                  setState(() => _saving = false);
                  if (mounted) Navigator.pop(context);
                }),
          ]))),
        ]),
      ),
    );
  }
}
