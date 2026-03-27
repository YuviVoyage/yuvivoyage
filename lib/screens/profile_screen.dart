// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../providers/app_provider.dart';
import '../services/firebase_service.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../models/user_model.dart';
import '../app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  final _nameCtrl = TextEditingController();
  final _handleCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _selectedAvatar = '👑';
  File? _newAvatarFile;
  bool _saving = false;

  final _avatars = [
    '👑',
    '✈️',
    '🌍',
    '🏕️',
    '🎒',
    '🧗',
    '🏄',
    '🚀',
    '🦁',
    '🌊',
    '🏔️',
    '🌴'
  ];

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().user;
    if (profile != null) {
      _nameCtrl.text = profile.name;
      _handleCtrl.text = profile.handle;
      _bioCtrl.text = profile.bio;
      _selectedAvatar = profile.avatar;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _handleCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final img =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _newAvatarFile = File(img.path));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();
    final fb = FirebaseService();
    String? avatarUrl = auth.user?.avatarUrl;

    if (_newAvatarFile != null) {
      avatarUrl = await fb.uploadFile(
        file: _newAvatarFile!,
        path: AppConstants.avatarPath,
        filename: '${auth.uid}_${const Uuid().v4()}.jpg',
      );
    }

    final updated = UserModel(
      uid: auth.uid!,
      name: _nameCtrl.text.trim(),
      handle: _handleCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      avatar: _selectedAvatar,
      avatarUrl: avatarUrl,
      createdAt: auth.user!.createdAt,
    );
    await auth.updateProfile(updated);
    setState(() {
      _saving = false;
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final countries = context.watch<CountryProvider>();
    final adventures = context.watch<AdventureProvider>();
    final profile = auth.user;
    final visited = countries.visitedCount;
    final totalC = BaseCountries.all.length;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.accent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        child: Column(children: [
          // Avatar
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _editing ? _pickAvatar : null,
            child: Stack(children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    )
                  ],
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipOval(
                    child: _newAvatarFile != null
                        ? Image.file(_newAvatarFile!, fit: BoxFit.cover)
                        : profile?.avatarUrl != null
                            ? Image.network(profile!.avatarUrl!,
                                fit: BoxFit.cover)
                            : Center(
                                child: Text(profile?.avatar ?? '👑',
                                    style: const TextStyle(fontSize: 42)))),
              ),
              if (_editing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 14),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 14),

          if (!_editing) ...[
            Text(profile?.name ?? '',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: isDark ? AppColors.textDark : AppColors.textLight)),
            Text(profile?.handle ?? '',
                style:
                    const TextStyle(fontSize: 13, color: AppColors.text2Light)),
            const SizedBox(height: 8),
            Text(profile?.bio ?? '',
                style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                    height: 1.6),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            // Stats
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _miniStat('$visited', 'Countries'),
              const SizedBox(width: 14),
              _miniStat('${(visited / totalC * 100).round()}%', 'World'),
              const SizedBox(width: 14),
              _miniStat(
                  '${adventures.adventures.where((a) => a.status == "done").length}',
                  'Adventures'),
            ]),
            const SizedBox(height: 18),
            OrangeButton(
                label: '✏️ Edit Profile',
                onPressed: () => setState(() => _editing = true)),
          ] else ...[
            // Edit form
            FieldRow(
                label: 'Display Name',
                child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(hintText: 'Your name'))),
            FieldRow(
                label: 'Handle',
                child: TextField(
                    controller: _handleCtrl,
                    decoration: const InputDecoration(hintText: '@username'))),
            FieldRow(
                label: 'Bio',
                child: TextField(
                    controller: _bioCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'Your travel story...'))),
            SectionLabel(text: 'Avatar Emoji'),
            Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _avatars
                    .map((av) => GestureDetector(
                          onTap: () => setState(() {
                            _selectedAvatar = av;
                            _newAvatarFile = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _selectedAvatar == av &&
                                      _newAvatarFile == null
                                  ? AppColors.accentLight
                                  : (isDark
                                      ? AppColors.bgDark
                                      : AppColors.bgLight),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: _selectedAvatar == av &&
                                          _newAvatarFile == null
                                      ? AppColors.accent
                                      : (isDark
                                          ? AppColors.borderDark
                                          : AppColors.borderLight)),
                            ),
                            child: Center(
                                child: Text(av,
                                    style: const TextStyle(fontSize: 22))),
                          ),
                        ))
                    .toList()),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickAvatar,
              child: UploadCardWidget(
                label: 'Upload from Gallery',
                previewUrl: _newAvatarFile?.path,
                onTap: _pickAvatar,
                note: 'PNG/JPG',
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: GhostButton(
                      label: 'Cancel',
                      onPressed: () => setState(() {
                            _editing = false;
                            _newAvatarFile = null;
                          }))),
              const SizedBox(width: 10),
              Expanded(
                  child: OrangeButton(
                      label: 'Save Profile',
                      isLoading: _saving,
                      onPressed: _save)),
            ]),
          ],

          const SizedBox(height: 24),
          // Theme
          AppCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SectionLabel(text: 'Appearance'),
                Row(children: [
                  for (final m in [
                    ['system', '🌐', 'System'],
                    ['light', '☀️', 'Light'],
                    ['dark', '🌙', 'Dark']
                  ])
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GestureDetector(
                        onTap: () => themeProvider.setMode(m[0]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: themeProvider.mode == m[0]
                                ? AppColors.accentLight
                                : (isDark
                                    ? AppColors.bgDark
                                    : AppColors.bgLight),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: themeProvider.mode == m[0]
                                    ? AppColors.accent
                                    : (isDark
                                        ? AppColors.borderDark
                                        : AppColors.borderLight)),
                          ),
                          child: Column(children: [
                            Text(m[1], style: const TextStyle(fontSize: 16)),
                            Text(m[2],
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: themeProvider.mode == m[0]
                                        ? AppColors.accent
                                        : AppColors.text2Light)),
                          ]),
                        ),
                      ),
                    )),
                ]),
              ])),
          const SizedBox(height: 10),

          // Menu items
          AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _menuItem('☁️', 'Sync Status', 'Connected to Firebase', () {}),
                _divider(),
                _menuItem('🔑', 'Reset PIN', 'Clear PIN lock', () async {
                  await auth.clearPin();
                  if (mounted) context.go(AppRoutes.pin);
                }),
                _divider(),
                _menuItem('ℹ️', 'About YuviVoyage',
                    'v7.0 · Built for Yuvraj Singh', null),
              ])),
          const SizedBox(height: 10),

          // Lock
          AppCard(
              onTap: () {
                auth.lockApp();
                context.go(AppRoutes.pin);
              },
              child: const Row(children: [
                Text('🔒', style: TextStyle(fontSize: 20)),
                SizedBox(width: 14),
                Text('Lock App',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.red)),
              ])),
          const SizedBox(height: 16),
          Text('YuviVoyage v7.0 · Made with ❤️ for Yuvraj',
              style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.text3Dark : AppColors.text3Light)),
        ]),
      ),
    );
  }

  Widget _miniStat(String value, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.bgDark
              : AppColors.bgLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accent)),
          Text(label,
              style:
                  const TextStyle(fontSize: 10, color: AppColors.text2Light)),
        ]),
      );

  Widget _menuItem(String icon, String label, String sub, VoidCallback? onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(icon, style: const TextStyle(fontSize: 16))),
      ),
      title: Text(label,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textDark : AppColors.textLight)),
      subtitle: Text(sub,
          style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.text2Dark : AppColors.text2Light)),
      trailing: onTap != null
          ? Icon(Icons.chevron_right,
              color: isDark ? AppColors.text3Dark : AppColors.text3Light)
          : null,
    );
  }

  Widget _divider() => Divider(
      height: 1,
      indent: 66,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.borderDark
          : AppColors.borderLight);
}

// ── Stub screens (full implementation pattern shown) ─────────────────────────────
// lib/screens/adventures/adventures_screen.dart
// lib/screens/diary/diary_screen.dart
// lib/screens/people/people_screen.dart
// lib/screens/documents/documents_screen.dart
// lib/screens/vault/vault_screen.dart
// lib/screens/emergency/emergency_screen.dart
// lib/screens/wallet/wallet_screen.dart
// lib/screens/planner/planner_screen.dart
// lib/screens/trip/trip_hub_screen.dart
// These all follow the same pattern: Scaffold + AppBar + StreamBuilder/Consumer + FAB
