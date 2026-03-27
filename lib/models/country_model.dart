// lib/models/country_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum CountryStatus { none, visited, planned }

class CountryModel {
  final String id;
  final String userId;
  final String name;
  final String region;
  final String continent;
  final String flag;
  final CountryStatus status;
  final bool isCustom;
  final String? customFlagUrl;
  final String? notes;
  final DateTime updatedAt;

  CountryModel({
    required this.id, required this.userId, required this.name,
    required this.region, required this.continent, required this.flag,
    this.status = CountryStatus.none, this.isCustom = false,
    this.customFlagUrl, this.notes, required this.updatedAt,
  });

  factory CountryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CountryModel(
      id: doc.id, userId: d['userId'] ?? '', name: d['name'] ?? '',
      region: d['region'] ?? '', continent: d['continent'] ?? '',
      flag: d['flag'] ?? '🏳️',
      status: CountryStatus.values.firstWhere(
        (e) => e.name == (d['status'] ?? 'none'), orElse: () => CountryStatus.none,
      ),
      isCustom: d['isCustom'] ?? false,
      customFlagUrl: d['customFlagUrl'], notes: d['notes'],
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'name': name, 'region': region,
    'continent': continent, 'flag': flag, 'status': status.name,
    'isCustom': isCustom, 'customFlagUrl': customFlagUrl, 'notes': notes,
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  CountryModel copyWith({CountryStatus? status}) => CountryModel(
    id: id, userId: userId, name: name, region: region,
    continent: continent, flag: flag, isCustom: isCustom,
    customFlagUrl: customFlagUrl, notes: notes,
    status: status ?? this.status, updatedAt: DateTime.now(),
  );
}
