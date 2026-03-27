// lib/screens/countries/countries_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../app_widgets.dart';
import '../../models/country_model.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  final _search = TextEditingController();
  String _region = 'All';
  String _statusFilter = 'All';
  String _srch = '';

  // Add country form
  final _nameCtrl = TextEditingController();
  final _flagCtrl = TextEditingController();
  String _newRegion = '';

  @override
  void dispose() {
    _search.dispose();
    _nameCtrl.dispose();
    _flagCtrl.dispose();
    super.dispose();
  }

  List<Map<String, String>> get _filteredBase {
    final providers = context.read<CountryProvider>();
    final custom = providers.countries.where((c) => c.isCustom).toList();

    // Merge base + custom as maps
    final all = <Map<String, String>>[
      ...BaseCountries.all,
      ...custom.map((c) => {
            'name': c.name,
            'region': c.region,
            'continent': c.continent,
            'flag': c.flag
          }),
    ];

    return all.where((c) {
      if (_region != 'All' && c['region'] != _region) return false;
      if (_statusFilter != 'All') {
        final s = providers.getStatus(c['name']!);
        if (_statusFilter == 'Visited ✅' && s != CountryStatus.visited)
          return false;
        if (_statusFilter == 'Planned 📌' && s != CountryStatus.planned)
          return false;
        if (_statusFilter == 'Remaining' && s != CountryStatus.none)
          return false;
      }
      if (_srch.isNotEmpty &&
          !c['name']!.toLowerCase().contains(_srch.toLowerCase())) return false;
      return true;
    }).toList()
      ..sort((a, b) => a['name']!.compareTo(b['name']!));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<CountryProvider>();
    final auth = context.read<AuthProvider>();
    final filtered = _filteredBase;
    final totalC = BaseCountries.all.length +
        provider.countries.where((c) => c.isCustom).length;
    final pct = provider.visitedCount / totalC;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Countries'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.accent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Column(children: [
              // Progress
              Text(
                  '${provider.visitedCount} visited · ${provider.plannedCount} planned · ${totalC - provider.visitedCount - provider.plannedCount} remaining',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.text2Light)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 4,
                  backgroundColor: isDark
                      ? const Color(0xFF3A3A3C)
                      : const Color(0xFFE5E5EA),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
              const SizedBox(height: 12),
              // Search
              AppSearchBar(
                controller: _search,
                placeholder: 'Search country...',
                onClear: () => setState(() => _srch = ''),
              ),
              const SizedBox(height: 4),
            ])),

        // Region filter row
        SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemCount: ['All', ...RegionConstants.allRegions].length,
              itemBuilder: (ctx, i) {
                final r = ['All', ...RegionConstants.allRegions][i];
                final active = _region == r;
                return GestureDetector(
                  onTap: () => setState(() => _region = r),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: active
                          ? null
                          : Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                    ),
                    child: Text(r,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : (isDark
                                  ? AppColors.text2Dark
                                  : AppColors.text2Light),
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w600,
                          fontSize: 13,
                        )),
                  ),
                );
              },
            )),
        const SizedBox(height: 6),

        // Status filter row
        SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemCount: ['All', 'Visited ✅', 'Planned 📌', 'Remaining'].length,
              itemBuilder: (ctx, i) {
                final s = ['All', 'Visited ✅', 'Planned 📌', 'Remaining'][i];
                final active = _statusFilter == s;
                final color = s == 'Visited ✅'
                    ? AppColors.green
                    : s == 'Planned 📌'
                        ? AppColors.accent
                        : AppColors.text2Light;
                return GestureDetector(
                  onTap: () => setState(() => _statusFilter = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? color : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: active
                          ? null
                          : Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                    ),
                    child: Text(s,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : (isDark
                                  ? AppColors.text2Dark
                                  : AppColors.text2Light),
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w600,
                          fontSize: 13,
                        )),
                  ),
                );
              },
            )),
        const SizedBox(height: 10),

        // List
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateWidget(
                  icon: '🌍',
                  title: 'No countries found',
                  subtitle: 'Try a different filter')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final c = filtered[i];
                    final status = provider.getStatus(c['name']!);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        child: Row(children: [
                          Text(c['flag'] ?? '🏳️',
                              style: const TextStyle(fontSize: 26)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(c['name']!,
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textDark
                                            : AppColors.textLight)),
                                Text('${c['region']}, ${c['continent']}',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.text2Dark
                                            : AppColors.text2Light)),
                              ])),
                          Row(children: [
                            _toggleBtn(
                              active: status == CountryStatus.visited,
                              icon: '✓',
                              activeColor: AppColors.green,
                              onTap: () => provider.toggle(
                                  auth.uid!, c, CountryStatus.visited),
                            ),
                            const SizedBox(width: 7),
                            _toggleBtn(
                              active: status == CountryStatus.planned,
                              icon: '📌',
                              activeColor: AppColors.accent,
                              onTap: () => provider.toggle(
                                  auth.uid!, c, CountryStatus.planned),
                            ),
                          ]),
                        ]),
                      ),
                    );
                  },
                ),
        ),

        // Bottom add button — subtle text button
        Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 12, top: 6),
          child: GestureDetector(
            onTap: () => _showAddCountrySheet(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                    color:
                        isDark ? AppColors.borderDark : AppColors.borderLight),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('+ Add Country',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                  )),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _toggleBtn(
      {required bool active,
      required String icon,
      required Color activeColor,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active ? activeColor.withOpacity(0.12) : AppColors.bgLight,
          borderRadius: BorderRadius.circular(11),
          border:
              Border.all(color: active ? activeColor : AppColors.borderLight),
        ),
        child: Center(
            child: Text(icon,
                style: TextStyle(
                    color: active ? activeColor : AppColors.text3Light,
                    fontSize: 15))),
      ),
    );
  }

  void _showAddCountrySheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 14),
            const Text('Add Country',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            FieldRow(
                label: 'Country Name',
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(hintText: 'e.g. Abkhazia'),
                )),
            FieldRow(
                label: 'Region',
                child: DropdownButtonFormField<String>(
                  initialValue: _newRegion.isEmpty ? null : _newRegion,
                  hint: const Text('Select region'),
                  items: RegionConstants.allRegions
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setState(() => _newRegion = v ?? ''),
                  decoration: const InputDecoration(),
                )),
            FieldRow(
                label: 'Flag Emoji',
                child: TextField(
                  controller: _flagCtrl,
                  decoration: const InputDecoration(hintText: '🏳️'),
                )),
            const SizedBox(height: 8),
            OrangeButton(
              label: 'Save Country',
              fullWidth: true,
              onPressed: () async {
                if (_nameCtrl.text.isEmpty || _newRegion.isEmpty) return;
                final auth = context.read<AuthProvider>();
                await context.read<CountryProvider>().addCustom(
                      userId: auth.uid!,
                      name: _nameCtrl.text.trim(),
                      region: _newRegion,
                      continent:
                          RegionConstants.regionToContinent[_newRegion] ??
                              'Asia',
                      flag: _flagCtrl.text.isEmpty
                          ? '🏳️'
                          : _flagCtrl.text.trim(),
                    );
                _nameCtrl.clear();
                _flagCtrl.clear();
                if (mounted) Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            Text('Custom countries are permanent and cannot be deleted.',
                style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.text2Dark : AppColors.text2Light),
                textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
