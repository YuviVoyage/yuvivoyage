// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../app_routes.dart';
import '../core/theme/app_theme.dart';
import '../app_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    final auth = context.read<AuthProvider>();
    if (auth.uid == null) return;
    final uid = auth.uid!;
    context.read<CountryProvider>().listen(uid);
    context.read<DiaryProvider>().listen(uid);
    context.read<AdventureProvider>().listen(uid);
    context.read<PeopleProvider>().listen(uid);
    context.read<DocumentProvider>().listen(uid);
    context.read<WalletProvider>().listen(uid);
    context.read<PlannerProvider>().listen(uid);
    context.read<VaultProvider>().listen(uid);
    context.read<EmergencyProvider>().listen(uid);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final countries = context.watch<CountryProvider>();
    final diary = context.watch<DiaryProvider>();
    final adventures = context.watch<AdventureProvider>();
    final people = context.watch<PeopleProvider>();
    final wallet = context.watch<WalletProvider>();
    final profile = auth.user;

    final totalCountries =
        197 + (countries.countries.where((c) => c.isCustom).length);
    final pct = countries.visitedCount / totalCountries;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Row(children: [
                              const Text('✈️ ', style: TextStyle(fontSize: 22)),
                              Text('YuviVoyage',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.8,
                                    color: isDark
                                        ? AppColors.textDark
                                        : AppColors.textLight,
                                  )),
                            ]),
                          ])),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.profile),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: profile?.avatarUrl != null
                              ? ClipOval(
                                  child: Image.network(profile!.avatarUrl!,
                                      fit: BoxFit.cover))
                              : Center(
                                  child: Text(profile?.avatar ?? '👑',
                                      style: const TextStyle(fontSize: 20))),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 18),

                    // Donut card
                    AppCard(
                        child: Row(children: [
                      // Simple donut
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CustomPaint(
                          painter: _DonutPainter(pct, isDark),
                          child: Center(
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                Text('${countries.visitedCount}',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: isDark
                                            ? AppColors.textDark
                                            : AppColors.textLight)),
                                Text('/$totalCountries',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AppColors.text2Light)),
                                const Text('COUNTRIES',
                                    style: TextStyle(
                                        fontSize: 7,
                                        color: AppColors.text2Light,
                                        fontWeight: FontWeight.w700)),
                              ])),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(children: [
                        _statRow('✅', 'Visited:',
                            countries.visitedCount.toString(), AppColors.green),
                        const SizedBox(height: 10),
                        _statRow(
                            '📅',
                            'Planned:',
                            countries.plannedCount.toString(),
                            AppColors.accent),
                        const SizedBox(height: 10),
                        _statRow(
                            '🕐',
                            'Unexplored:',
                            '${totalCountries - countries.visitedCount - countries.plannedCount}',
                            AppColors.text2Light),
                      ])),
                    ])),
                    const SizedBox(height: 12),

                    // Stats grid
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      crossAxisSpacing: 9,
                      mainAxisSpacing: 9,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.4,
                      children: [
                        _statCard(context, '✈️', 'Visited',
                            '${countries.visitedCount}', AppRoutes.countries),
                        _statCard(context, '🌍', 'World %',
                            '${(pct * 100).round()}%', AppRoutes.countries),
                        _statCard(
                            context,
                            '🏔️',
                            'Adventures',
                            '${adventures.adventures.where((a) => a.status == "done").length}',
                            AppRoutes.adventures),
                        _statCard(context, '📔', 'Diary',
                            '${diary.entries.length}', AppRoutes.diary),
                        _statCard(context, '🤝', 'People',
                            '${people.people.length}', AppRoutes.people),
                        _statCard(context, '💰', 'Spent',
                            '₹${_fmt(wallet.totalSpent)}', AppRoutes.wallet),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Quick Access
                    Text('Quick Access',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color:
                              isDark ? AppColors.textDark : AppColors.textLight,
                        )),
                    const SizedBox(height: 10),
                  ]),
            )),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                  delegate: SliverChildListDelegate([
                ..._quickItems.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        onTap: () => context.push(item['route'] as String),
                        child: Row(children: [
                          IconBox(
                              icon: item['icon'] as String,
                              bgColor: item['color'] as Color,
                              size: 44),
                          const SizedBox(width: 14),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(item['label'] as String,
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textDark
                                            : AppColors.textLight)),
                                Text(item['sub'] as String,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.text2Light)),
                              ])),
                          Icon(Icons.chevron_right,
                              color: isDark
                                  ? AppColors.text3Dark
                                  : AppColors.text3Light),
                        ]),
                      ),
                    )),
              ])),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, isDark),
    );
  }

  Widget _statRow(String icon, String label, String value, Color color) =>
      Row(children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.text2Light))),
        Text(value,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: color)),
      ]);

  Widget _statCard(
      BuildContext ctx, String icon, String label, String value, String route) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    return AppCard(
      onTap: () => context.push(route),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.text2Dark : AppColors.text2Light)),
        const SizedBox(height: 4),
        Row(children: [
          Text(icon, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 4),
          Flexible(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.accent),
                  overflow: TextOverflow.ellipsis)),
        ]),
      ]),
    );
  }

  String _fmt(double v) =>
      v > 999 ? '${(v / 1000).round()}k' : v.toInt().toString();

  Widget _buildBottomNav(BuildContext context, bool isDark) {
    final items = [
      {'icon': '🏠', 'label': 'Home'},
      {'icon': '🌍', 'label': 'Countries'},
      {'icon': '🏔️', 'label': 'Adventures'},
      {'icon': '📔', 'label': 'Diary'},
      {'icon': '☰', 'label': 'More'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.bgDark.withOpacity(0.95)
            : Colors.white.withOpacity(0.94),
        border: Border(
            top: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 58,
          child: Row(
              children: List.generate(items.length, (i) {
            final active = _navIndex == i;
            return Expanded(
                child: GestureDetector(
              onTap: () {
                setState(() => _navIndex = i);
                switch (i) {
                  case 1:
                    context.push(AppRoutes.countries);
                    break;
                  case 2:
                    context.push(AppRoutes.adventures);
                    break;
                  case 3:
                    context.push(AppRoutes.diary);
                    break;
                  case 4:
                    _showMoreSheet(context);
                    break;
                }
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? AppColors.accentLight : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(items[i]['icon'] as String,
                          style: TextStyle(
                              fontSize: 20,
                              shadows: active
                                  ? [
                                      Shadow(
                                          color:
                                              AppColors.accent.withOpacity(0.3),
                                          blurRadius: 4)
                                    ]
                                  : null)),
                      Text(items[i]['label'] as String,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight:
                                  active ? FontWeight.w800 : FontWeight.w500,
                              color: active
                                  ? AppColors.accent
                                  : AppColors.text2Light)),
                    ]),
              ),
            ));
          })),
        ),
      ),
    );
  }

  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final moreItems = [
          {'icon': '🤝', 'label': 'People Met', 'route': AppRoutes.people},
          {'icon': '💰', 'label': 'Wallet', 'route': AppRoutes.wallet},
          {'icon': '🎒', 'label': 'My Gear', 'route': '/gear'},
          {'icon': '🏛️', 'label': '7 Wonders', 'route': '/wonders'},
          {'icon': '▶️', 'label': 'YouTube', 'route': AppRoutes.vault},
          {'icon': '🆘', 'label': 'Emergency', 'route': AppRoutes.emergency},
          {'icon': '👤', 'label': 'Profile', 'route': AppRoutes.profile},
        ];
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 14),
            Text('MORE FEATURES',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color:
                        isDark ? AppColors.text2Dark : AppColors.text2Light)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.2,
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
              ),
              itemCount: moreItems.length,
              itemBuilder: (ctx, i) {
                final item = moreItems[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(item['route'] as String);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.bgDark : AppColors.bgLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                    ),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item['icon'] as String,
                              style: const TextStyle(fontSize: 24)),
                          const SizedBox(height: 5),
                          Text(item['label'] as String,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textDark
                                      : AppColors.textLight),
                              textAlign: TextAlign.center),
                        ]),
                  ),
                );
              },
            ),
          ]),
        );
      },
    );
  }

  static final _quickItems = [
    {
      'icon': '🌐',
      'label': 'Countries',
      'sub': 'Track footprints',
      'route': AppRoutes.countries,
      'color': AppColors.accentLight
    },
    {
      'icon': '🏔️',
      'label': 'Adventures',
      'sub': 'Memorable trips',
      'route': AppRoutes.adventures,
      'color': AppColors.blueLight
    },
    {
      'icon': '📔',
      'label': 'Diary',
      'sub': 'Journal thoughts',
      'route': AppRoutes.diary,
      'color': AppColors.purpleLight
    },
    {
      'icon': '🤝',
      'label': 'People Met',
      'sub': 'Connections',
      'route': AppRoutes.people,
      'color': AppColors.greenLight
    },
    {
      'icon': '',
      'label': 'Travel Wallet',
      'sub': 'Expenses & budget',
      'route': AppRoutes.wallet,
      'color': AppColors.greenLight
    },
    {
      'icon': '▶️',
      'label': 'YouTube',
      'sub': 'Hidden vault',
      'route': AppRoutes.vault,
      'color': AppColors.redLight
    },
    {
      'icon': '🆘',
      'label': 'Emergency',
      'sub': 'Local contacts',
      'route': AppRoutes.emergency,
      'color': AppColors.redLight
    },
  ];
}

class _DonutPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  _DonutPainter(this.progress, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2, r = size.width * 0.38;
    final trackPaint = Paint()
      ..color = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    final progressPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF9500), Color(0xFFFF4500)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(cx, cy), r, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -3.14159 / 2,
      2 * 3.14159 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.progress != progress;
}
