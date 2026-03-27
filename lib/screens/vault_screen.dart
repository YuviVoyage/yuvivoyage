// lib/screens/vault/vault_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../app_widgets.dart';
import '../../models/models.dart';
import '../../services/firebase_service.dart';
import '../../core/constants/app_constants.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});
  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<VaultProvider>();
    final auth = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
          title: const Text('YouTube / Vault'),
          leading: IconButton(
              icon: const Icon(Icons.chevron_left, color: AppColors.accent),
              onPressed: () => Navigator.pop(context))),
      floatingActionButton:
          GradientFAB(onPressed: () => _showForm(context, auth.uid!, null)),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Text('🔒 Hidden Vault',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textDark : AppColors.textLight)),
            const SizedBox(height: 12),
            if (provider.items.isEmpty)
              EmptyStateWidget(
                  icon: '🔒',
                  title: 'Vault is empty',
                  subtitle: 'Add private videos, setups and files.',
                  ctaLabel: '+ Add Item',
                  onCta: () => _showForm(context, auth.uid!, null))
            else
              GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10),
                  itemCount: provider.items.length,
                  itemBuilder: (ctx, i) {
                    final item = provider.items[i];
                    return AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(children: [
                          // Thumbnail
                          ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(18)),
                              child: item.mediaUrl != null
                                  ? SizedBox(
                                      height: 110,
                                      width: double.infinity,
                                      child: item.mediaUrl!.contains('.mp4') ||
                                              item.mediaUrl!.contains('video')
                                          ? Container(
                                              color: AppColors.bgLight,
                                              child: const Center(
                                                  child: Text('🎬',
                                                      style: TextStyle(
                                                          fontSize: 36))))
                                          : item.mediaUrl!.endsWith('.pdf')
                                              ? Container(
                                                  color: AppColors.redLight,
                                                  child: const Center(
                                                      child: Text('📄',
                                                          style: TextStyle(
                                                              fontSize: 36))))
                                              : Image.network(item.mediaUrl!,
                                                  height: 110,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover))
                                  : Container(
                                      height: 80,
                                      color: AppColors.accentLight,
                                      child: const Center(
                                          child: Text('🔒',
                                              style:
                                                  TextStyle(fontSize: 30))))),
                          Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.textDark
                                                : AppColors.textLight),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    TagChip(
                                        label: item.type == 'setup'
                                            ? '⚙️ Setup'
                                            : item.type == 'file'
                                                ? '📄 File'
                                                : '🎬 Video',
                                        color: item.type == 'setup'
                                            ? AppColors.accent
                                            : AppColors.blue,
                                        bgColor: item.type == 'setup'
                                            ? AppColors.accentLight
                                            : AppColors.blueLight),
                                    const SizedBox(height: 6),
                                    Row(children: [
                                      if (item.mediaUrl != null) ...[
                                        _iconBtn('👁️', AppColors.accentLight,
                                            AppColors.accent, () async {
                                          final uri = Uri.parse(item.mediaUrl!);
                                          if (await canLaunchUrl(uri))
                                            launchUrl(uri);
                                        }),
                                        const SizedBox(width: 4),
                                        _iconBtn('⬇️', AppColors.blueLight,
                                            AppColors.blue, () async {
                                          final uri = Uri.parse(item.mediaUrl!);
                                          if (await canLaunchUrl(uri))
                                            launchUrl(uri);
                                        }),
                                        const SizedBox(width: 4),
                                      ],
                                      _iconBtn(
                                          '✏️',
                                          isDark
                                              ? AppColors.bgDark
                                              : AppColors.bgLight,
                                          AppColors.text2Light,
                                          () => _showForm(
                                              context, auth.uid!, item)),
                                      const SizedBox(width: 4),
                                      _iconBtn('🗑️', AppColors.redLight,
                                          AppColors.red, () async {
                                        final ok = await showConfirmDialog(
                                            context, 'Remove this item?');
                                        if (ok == true)
                                          context
                                              .read<VaultProvider>()
                                              .delete(item.id);
                                      }),
                                    ]),
                                  ])),
                        ]));
                  }),
          ]),
    );
  }

  Widget _iconBtn(String icon, Color bg, Color color, VoidCallback onTap) =>
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(7)),
              child: Text(icon, style: const TextStyle(fontSize: 12))));

  void _showForm(BuildContext context, String uid, VaultModel? existing) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => _VaultForm(uid: uid, existing: existing));
  }
}

class _VaultForm extends StatefulWidget {
  final String uid;
  final VaultModel? existing;
  const _VaultForm({required this.uid, this.existing});
  @override
  State<_VaultForm> createState() => _VaultFormState();
}

class _VaultFormState extends State<_VaultForm> {
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _type = 'video';
  DateTime? _date;
  String? _mediaUrl, _mediaName;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _notesCtrl.text = e.notes ?? '';
      _type = e.type;
      _date = e.date;
      _mediaUrl = e.mediaUrl;
      _mediaName = e.mediaName;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.path != null) {
      setState(() => _saving = true);
      final file = File(result.files.single.path!);
      final ext = result.files.single.extension ?? 'bin';
      final url = await FirebaseService().uploadFile(
          file: file,
          path: AppConstants.vaultFilesPath,
          filename: '${widget.uid}_${const Uuid().v4()}.$ext');
      setState(() {
        _mediaUrl = url;
        _mediaName = result.files.single.name;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85),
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
          Text('Hidden Content',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Expanded(
              child: SingleChildScrollView(
                  child: Column(children: [
            FieldRow(
                label: 'Title',
                child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                        hintText: 'Video / Setup / File title'))),
            FieldRow(
                label: 'Type',
                child: Row(children: [
                  for (final t in [
                    ['video', '🎬 Video'],
                    ['setup', '⚙️ Setup'],
                    ['file', '📄 File']
                  ])
                    Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                            onTap: () => setState(() => _type = t[0]),
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 130),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                    color: _type == t[0]
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                    border: _type == t[0]
                                        ? null
                                        : Border.all(
                                            color: isDark
                                                ? AppColors.borderDark
                                                : AppColors.borderLight)),
                                child: Text(t[1],
                                    style: TextStyle(
                                        color: _type == t[0]
                                            ? Colors.white
                                            : AppColors.text2Light,
                                        fontWeight: _type == t[0]
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 13))))),
                ])),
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
                                : 'Pick date (optional)',
                            style: TextStyle(
                                color: _date != null
                                    ? (isDark
                                        ? AppColors.textDark
                                        : AppColors.textLight)
                                    : AppColors.text3Light))))),
            UploadCardWidget(
              label: 'Attach Photo / Video / File',
              previewUrl: _mediaUrl,
              onTap: _pickMedia,
              note: 'Image, video, or any file',
              onView: _mediaUrl != null
                  ? () async {
                      final uri = Uri.parse(_mediaUrl!);
                      if (await canLaunchUrl(uri)) launchUrl(uri);
                    }
                  : null,
              onDownload: _mediaUrl != null
                  ? () async {
                      final uri = Uri.parse(_mediaUrl!);
                      if (await canLaunchUrl(uri)) launchUrl(uri);
                    }
                  : null,
            ),
            FieldRow(
                label: 'Notes',
                child: TextField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'Details...'))),
            OrangeButton(
                label: _saving
                    ? 'Uploading...'
                    : (widget.existing != null ? 'Update' : 'Save'),
                fullWidth: true,
                isLoading: _saving,
                onPressed: () async {
                  if (_titleCtrl.text.isEmpty) return;
                  final model = VaultModel(
                      id: widget.existing?.id ?? const Uuid().v4(),
                      userId: widget.uid,
                      title: _titleCtrl.text.trim(),
                      type: _type,
                      mediaUrl: _mediaUrl,
                      mediaName: _mediaName,
                      notes: _notesCtrl.text.isEmpty
                          ? null
                          : _notesCtrl.text.trim(),
                      date: _date,
                      createdAt: widget.existing?.createdAt ?? DateTime.now());
                  await context.read<VaultProvider>().save(model);
                  if (mounted) Navigator.pop(context);
                }),
          ]))),
        ]),
      ),
    );
  }
}
