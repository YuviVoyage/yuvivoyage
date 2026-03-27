import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import '../models/models.dart';
import '../models/user_model.dart';
import '../models/country_model.dart';

final _uuid = Uuid();

// ─────────────────────────────────────────────────────────────
// 🔐 AUTH PROVIDER
// ─────────────────────────────────────────────────────────────
class AuthProvider extends ChangeNotifier {
  final FirebaseService _fb;
  final AuthService _auth;
  final LocalStorageService _local;

  bool _pinVerified = false;
  bool _loading = false;
  UserModel? _user;
  String? _error;

  AuthProvider(this._fb, this._auth, this._local);

  bool get pinVerified => _pinVerified;
  bool get loading => _loading;
  UserModel? get user => _user;
  String? get error => _error;
  bool get isLoggedIn => _fb.currentUser != null;
  String? get uid => _fb.uid;

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setError(String? e) {
    _error = e;
    notifyListeners();
  }

  Future<void> init() async {
    debugPrint('[AuthProvider] init start');
    _setLoading(true);
    final firebaseUser = _fb.currentUser;

    if (firebaseUser != null) {
      _user = await _fb.getUser(firebaseUser.uid);
    }

    // Load PIN verification status from storage
    _pinVerified = _local.isPinVerified();

    _setLoading(false);
    debugPrint('[AuthProvider] init done loggedIn=$isLoggedIn pinVerified=$_pinVerified');
  }

  Future<bool> signInAnonymously() async {
    try {
      debugPrint('[AuthProvider] signInAnonymously start');
      _setLoading(true);

      final cred = await _fb.signInAnonymously();
      final uid = cred.user!.uid;

      _user = await _fb.getUser(uid);

      if (_user == null) {
        _user = UserModel(
          uid: uid,
          name: 'Yuvraj Singh',
          createdAt: DateTime.now(),
        );
        await _fb.saveUser(_user!);
      }

      await _local.cacheUid(uid);

      notifyListeners();
      debugPrint('[AuthProvider] signInAnonymously success uid=$uid');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[AuthProvider] signInAnonymously error $e');
      return false;
    } finally {
      _setLoading(false);
      debugPrint('[AuthProvider] signInAnonymously end');
    }
  }

  Future<bool> hasPin() => _auth.hasPin();

  Future<void> setPin(String pin) async {
    await _auth.setPin(pin);
    _pinVerified = true;
    await _local.setPinVerified(true);
    notifyListeners();
  }

  Future<bool> verifyPin(String pin) async {
    final ok = await _auth.verifyPin(pin);
    if (ok) {
      _pinVerified = true;
      await _local.setPinVerified(true);
      notifyListeners();
    }
    return ok;
  }

  Future<void> verifyBiometric() async {
    _pinVerified = true;
    await _local.setPinVerified(true);
    notifyListeners();
  }

  void lockApp() {
    _pinVerified = false;
    _local.setPinVerified(false);
    notifyListeners();
  }

  Future<void> clearPin() => _auth.clearPin();

  Future<void> updateProfile(UserModel updated) async {
    _user = updated;
    await _fb.saveUser(updated);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _fb.signOut();
    await _local.clearCache();

    _user = null;
    _pinVerified = false;

    notifyListeners();
  }
}

// ─────────────────────────────────────────────────────────────
// 🎨 THEME PROVIDER
// ─────────────────────────────────────────────────────────────
class ThemeProvider extends ChangeNotifier {
  final LocalStorageService _local;
  String _mode;

  ThemeProvider(this._local) : _mode = _local.getTheme();

  String get mode => _mode;

  ThemeMode get themeMode {
    switch (_mode) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setMode(String mode) async {
    _mode = mode;
    await _local.setTheme(mode);
    notifyListeners();
  }
}

// ─────────────────────────────────────────────────────────────
// 🌍 COUNTRY PROVIDER
// ─────────────────────────────────────────────────────────────
class CountryProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<CountryModel> _countries = [];
  bool _loading = false;

  CountryProvider(this._fb);

  List<CountryModel> get countries => _countries;
  bool get loading => _loading;

  void listen(String userId) {
    _fb.countriesStream(userId).listen((list) {
      _countries = list;
      notifyListeners();
    });
  }

  int get visitedCount =>
      _countries.where((c) => c.status == CountryStatus.visited).length;

  int get plannedCount =>
      _countries.where((c) => c.status == CountryStatus.planned).length;

  CountryStatus getStatus(String name) {
    final found = _countries.where((c) => c.name == name);
    if (found.isEmpty) return CountryStatus.none;
    return found.first.status;
  }

  Future<void> toggle(
      String userId, Map<String, String> base, CountryStatus status) async {
    final existing = _countries.where((c) => c.name == base['name']).toList();

    final newStatus = existing.isNotEmpty && existing.first.status == status
        ? CountryStatus.none
        : status;

    if (existing.isNotEmpty) {
      await _fb.saveCountry(existing.first.copyWith(status: newStatus));
    } else {
      final model = CountryModel(
        id: _uuid.v4(),
        userId: userId,
        name: base['name']!,
        region: base['region']!,
        continent: base['continent']!,
        flag: base['flag']!,
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      await _fb.saveCountry(model);
    }
  }

  Future<void> addCustom({
    required String userId,
    required String name,
    required String region,
    required String continent,
    required String flag,
    String? customFlagUrl,
  }) async {
    final model = CountryModel(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      region: region,
      continent: continent,
      flag: flag,
      isCustom: true,
      customFlagUrl: customFlagUrl,
      updatedAt: DateTime.now(),
    );

    await _fb.saveCountry(model);
  }
}

// ─────────────────────────────────────────────────────────────
// 📓 DIARY PROVIDER
// ─────────────────────────────────────────────────────────────
class DiaryProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<DiaryModel> _entries = [];

  DiaryProvider(this._fb);

  List<DiaryModel> get entries => _entries;

  void listen(String userId) {
    _fb.diaryStream(userId).listen((list) {
      _entries = list;
      notifyListeners();
    });
  }

  Future<void> save(DiaryModel d) => _fb.saveDiary(d);

  Future<void> delete(String id) => _fb.deleteDiary(id);

  Future<void> toggleFavorite(DiaryModel d) =>
      _fb.saveDiary(d.copyWith(favorite: !d.favorite));
}

// ─────────────────────────────────────────────────────────────
// 🧭 ADVENTURE PROVIDER
// ─────────────────────────────────────────────────────────────
class AdventureProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<AdventureModel> _adventures = [];

  AdventureProvider(this._fb);

  List<AdventureModel> get adventures => _adventures;

  void listen(String userId) {
    _fb.adventuresStream(userId).listen((list) {
      _adventures = list;
      notifyListeners();
    });
  }

  Future<void> save(AdventureModel a) => _fb.saveAdventure(a);

  Future<void> delete(String id) => _fb.deleteAdventure(id);

  Future<void> toggle(AdventureModel a) => _fb.saveAdventure(
        a.copyWith(status: a.status == 'done' ? 'todo' : 'done'),
      );
}

// ─────────────────────────────────────────────────────────────
// 👥 PEOPLE PROVIDER
// ─────────────────────────────────────────────────────────────
class PeopleProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<PersonModel> _people = [];

  PeopleProvider(this._fb);

  List<PersonModel> get people => _people;

  void listen(String userId) {
    _fb.peopleStream(userId).listen((list) {
      _people = list;
      notifyListeners();
    });
  }

  Future<void> save(PersonModel p) => _fb.savePerson(p);

  Future<void> delete(String id) => _fb.deletePerson(id);
}

// ─────────────────────────────────────────────────────────────
// 📄 DOCUMENT PROVIDER
// ─────────────────────────────────────────────────────────────
class DocumentProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<DocumentModel> _documents = [];

  DocumentProvider(this._fb);

  List<DocumentModel> get documents => _documents;

  void listen(String userId) {
    _fb.documentsStream(userId).listen((list) {
      _documents = list;
      notifyListeners();
    });
  }

  Future<void> save(DocumentModel d) => _fb.saveDocument(d);

  Future<void> delete(String id) => _fb.deleteDocument(id);
}

// ─────────────────────────────────────────────────────────────
// 💰 WALLET PROVIDER
// ─────────────────────────────────────────────────────────────
class WalletProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<ExpenseModel> _expenses = [];
  double _budget = 50000;

  WalletProvider(this._fb);

  List<ExpenseModel> get expenses => _expenses;
  double get budget => _budget;

  double get totalSpent => _expenses.fold(0, (sum, e) => sum + e.amount);

  double get remaining => _budget - totalSpent;

  void listen(String userId) {
    _fb.expensesStream(userId).listen((list) {
      _expenses = list;
      notifyListeners();
    });

    _fb.getBudget(userId).then((b) {
      _budget = b;
      notifyListeners();
    });
  }

  Future<void> saveExpense(ExpenseModel e) => _fb.saveExpense(e);

  Future<void> deleteExpense(String id) => _fb.deleteExpense(id);

  Future<void> updateBudget(String userId, double budget) async {
    _budget = budget;
    await _fb.saveBudget(userId, budget);
    notifyListeners();
  }

  Map<String, double> get categoryTotals => {};
  List<double> get last7Days => [];
}

// ─────────────────────────────────────────────────────────────
// 📅 PLANNER PROVIDER
// ─────────────────────────────────────────────────────────────
class PlannerProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<PlannerModel> _plans = [];

  PlannerProvider(this._fb);

  List<PlannerModel> get plans => _plans;

  void listen(String userId) {
    _fb.plannerStream(userId).listen((list) {
      _plans = list;
      notifyListeners();
    });
  }

  Future<void> save(PlannerModel p) => _fb.savePlan(p);

  Future<void> delete(String id) => _fb.deletePlan(id);
}

// ─────────────────────────────────────────────────────────────
// 🔐 VAULT PROVIDER
// ─────────────────────────────────────────────────────────────
class VaultProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<VaultModel> _items = [];

  VaultProvider(this._fb);

  List<VaultModel> get items => _items;

  void listen(String userId) {
    _fb.vaultStream(userId).listen((list) {
      _items = list;
      notifyListeners();
    });
  }

  Future<void> save(VaultModel v) => _fb.saveVaultItem(v);

  Future<void> delete(String id) => _fb.deleteVaultItem(id);
}

// ─────────────────────────────────────────────────────────────
// 🚨 EMERGENCY PROVIDER
// ─────────────────────────────────────────────────────────────
class EmergencyProvider extends ChangeNotifier {
  final FirebaseService _fb;

  List<EmergencyModel> _contacts = [];

  EmergencyProvider(this._fb);

  List<EmergencyModel> get contacts => _contacts;

  void listen(String userId) {
    _fb.emergencyStream(userId).listen((list) {
      _contacts = list;
      notifyListeners();
    });
  }

  Future<void> save(EmergencyModel e) => _fb.saveEmergency(e);

  Future<void> delete(String id) => _fb.deleteEmergency(id);
}
