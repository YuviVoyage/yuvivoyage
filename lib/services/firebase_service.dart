// lib/services/firebase_service.dart
import '../models/user_model.dart';
import '../models/country_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../core/constants/app_constants.dart';
import '../models/models.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ── Auth ────────────────────────────────────────────────────────────────────
  User? get currentUser => _auth.currentUser;
  String? get uid => _auth.currentUser?.uid;

  Future<UserCredential> signInAnonymously() => _auth.signInAnonymously();

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> createAccount(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── User ────────────────────────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) => _db
      .collection(AppConstants.usersCol)
      .doc(user.uid)
      .set(user.toFirestore());

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(AppConstants.usersCol).doc(uid).get();
    return doc.exists ? UserModel.fromFirestore(doc) : null;
  }

  // ── Countries ────────────────────────────────────────────────────────────────
  Stream<List<CountryModel>> countriesStream(String userId) => _db
      .collection(AppConstants.countriesCol)
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs.map(CountryModel.fromFirestore).toList());

  Future<void> saveCountry(CountryModel c) =>
      _db.collection(AppConstants.countriesCol).doc(c.id).set(c.toFirestore());

  Future<void> deleteCountry(String id) =>
      _db.collection(AppConstants.countriesCol).doc(id).delete();

  // ── Diary ────────────────────────────────────────────────────────────────────
  Stream<List<DiaryModel>> diaryStream(String userId) => _db
      .collection(AppConstants.diaryCol)
      .where('userId', isEqualTo: userId)
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map(DiaryModel.fromFirestore).toList());

  Future<void> saveDiary(DiaryModel d) =>
      _db.collection(AppConstants.diaryCol).doc(d.id).set(d.toFirestore());

  Future<void> deleteDiary(String id) =>
      _db.collection(AppConstants.diaryCol).doc(id).delete();

  // ── Adventures ────────────────────────────────────────────────────────────────
  Stream<List<AdventureModel>> adventuresStream(String userId) => _db
      .collection(AppConstants.adventuresCol)
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(AdventureModel.fromFirestore).toList());

  Future<void> saveAdventure(AdventureModel a) =>
      _db.collection(AppConstants.adventuresCol).doc(a.id).set(a.toFirestore());

  Future<void> deleteAdventure(String id) =>
      _db.collection(AppConstants.adventuresCol).doc(id).delete();

  // ── People ────────────────────────────────────────────────────────────────────
  Stream<List<PersonModel>> peopleStream(String userId) => _db
      .collection(AppConstants.peopleCol)
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(PersonModel.fromFirestore).toList());

  Future<void> savePerson(PersonModel p) =>
      _db.collection(AppConstants.peopleCol).doc(p.id).set(p.toFirestore());

  Future<void> deletePerson(String id) =>
      _db.collection(AppConstants.peopleCol).doc(id).delete();

  // ── Documents ────────────────────────────────────────────────────────────────
  Stream<List<DocumentModel>> documentsStream(String userId) => _db
      .collection(AppConstants.documentsCol)
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(DocumentModel.fromFirestore).toList());

  Future<void> saveDocument(DocumentModel d) =>
      _db.collection(AppConstants.documentsCol).doc(d.id).set(d.toFirestore());

  Future<void> deleteDocument(String id) =>
      _db.collection(AppConstants.documentsCol).doc(id).delete();

  // ── Expenses ────────────────────────────────────────────────────────────────
  Stream<List<ExpenseModel>> expensesStream(String userId) => _db
      .collection(AppConstants.expensesCol)
      .where('userId', isEqualTo: userId)
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map(ExpenseModel.fromFirestore).toList());

  Future<void> saveExpense(ExpenseModel e) =>
      _db.collection(AppConstants.expensesCol).doc(e.id).set(e.toFirestore());

  Future<void> deleteExpense(String id) =>
      _db.collection(AppConstants.expensesCol).doc(id).delete();

  // ── Planner ────────────────────────────────────────────────────────────────
  Stream<List<PlannerModel>> plannerStream(String userId) => _db
      .collection(AppConstants.plannerCol)
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs.map(PlannerModel.fromFirestore).toList());

  Future<void> savePlan(PlannerModel p) =>
      _db.collection(AppConstants.plannerCol).doc(p.id).set(p.toFirestore());

  Future<void> deletePlan(String id) =>
      _db.collection(AppConstants.plannerCol).doc(id).delete();

  // ── Vault ────────────────────────────────────────────────────────────────────
  Stream<List<VaultModel>> vaultStream(String userId) => _db
      .collection(AppConstants.vaultCol)
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(VaultModel.fromFirestore).toList());

  Future<void> saveVaultItem(VaultModel v) =>
      _db.collection(AppConstants.vaultCol).doc(v.id).set(v.toFirestore());

  Future<void> deleteVaultItem(String id) =>
      _db.collection(AppConstants.vaultCol).doc(id).delete();

  // ── Emergency ────────────────────────────────────────────────────────────────
  Stream<List<EmergencyModel>> emergencyStream(String userId) => _db
      .collection(AppConstants.emergencyCol)
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs.map(EmergencyModel.fromFirestore).toList());

  Future<void> saveEmergency(EmergencyModel e) =>
      _db.collection(AppConstants.emergencyCol).doc(e.id).set(e.toFirestore());

  Future<void> deleteEmergency(String id) =>
      _db.collection(AppConstants.emergencyCol).doc(id).delete();

  // ── Wonders ────────────────────────────────────────────────────────────────
  Future<Map<String, bool>> getWonders(String userId) async {
    final doc = await _db.collection(AppConstants.wondersCol).doc(userId).get();
    if (!doc.exists) return {};
    return Map<String, bool>.from(doc.data() ?? {});
  }

  Future<void> saveWonders(String userId, Map<String, bool> data) =>
      _db.collection(AppConstants.wondersCol).doc(userId).set(data);

  // ── Wallet Budget ────────────────────────────────────────────────────────────
  Future<double> getBudget(String userId) async {
    final doc = await _db
        .collection(AppConstants.usersCol)
        .doc(userId)
        .collection('settings')
        .doc('wallet')
        .get();
    return (doc.data()?['budget'] ?? 50000).toDouble();
  }

  Future<void> saveBudget(String userId, double budget) => _db
      .collection(AppConstants.usersCol)
      .doc(userId)
      .collection('settings')
      .doc('wallet')
      .set({'budget': budget});

  // ── Storage ────────────────────────────────────────────────────────────────
  Future<String> uploadFile({
    required File file,
    required String path,
    required String filename,
  }) async {
    final ref = _storage.ref().child('$path/$filename');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
  }

  // ── Current Trip ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getCurrentTrip(String userId) async {
    final doc = await _db
        .collection(AppConstants.usersCol)
        .doc(userId)
        .collection('settings')
        .doc('currentTrip')
        .get();
    return doc.data();
  }

  Future<void> saveCurrentTrip(String userId, Map<String, dynamic> trip) => _db
      .collection(AppConstants.usersCol)
      .doc(userId)
      .collection('settings')
      .doc('currentTrip')
      .set(trip);
}
