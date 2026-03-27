// lib/models/trip_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String id;
  final String userId;
  final String name;
  final String location;
  final DateTime? startDate;
  final DateTime? endDate;
  final double budget;
  final String? notes;
  final String cover;
  final DateTime createdAt;

  TripModel({
    required this.id, required this.userId, required this.name,
    required this.location, this.startDate, this.endDate,
    this.budget = 50000, this.notes, this.cover = '🗺️',
    required this.createdAt,
  });

  factory TripModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return TripModel(
      id: doc.id, userId: d['userId'] ?? '', name: d['name'] ?? '',
      location: d['location'] ?? '', budget: (d['budget'] ?? 50000).toDouble(),
      startDate: (d['startDate'] as Timestamp?)?.toDate(),
      endDate: (d['endDate'] as Timestamp?)?.toDate(),
      notes: d['notes'], cover: d['cover'] ?? '🗺️',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'name': name, 'location': location,
    'budget': budget, 'notes': notes, 'cover': cover,
    'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
    'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  int get days => startDate != null && endDate != null
      ? endDate!.difference(startDate!).inDays : 0;
}
