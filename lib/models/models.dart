// lib/models/diary_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class DiaryModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final String? location;
  final String? tag;
  final String? mood;
  final String? thumbEmoji;
  final String? thumbMediaUrl;
  final bool favorite;
  final DateTime date;
  final DateTime createdAt;

  DiaryModel({
    required this.id, required this.userId, required this.title,
    this.content = '', this.location, this.tag, this.mood,
    this.thumbEmoji, this.thumbMediaUrl, this.favorite = false,
    required this.date, required this.createdAt,
  });

  factory DiaryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return DiaryModel(
      id: doc.id, userId: d['userId'] ?? '', title: d['title'] ?? '',
      content: d['content'] ?? '', location: d['location'], tag: d['tag'],
      mood: d['mood'], thumbEmoji: d['thumbEmoji'],
      thumbMediaUrl: d['thumbMediaUrl'], favorite: d['favorite'] ?? false,
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'title': title, 'content': content,
    'location': location, 'tag': tag, 'mood': mood,
    'thumbEmoji': thumbEmoji, 'thumbMediaUrl': thumbMediaUrl,
    'favorite': favorite,
    'date': Timestamp.fromDate(date), 'createdAt': Timestamp.fromDate(createdAt),
  };

  DiaryModel copyWith({bool? favorite, String? thumbMediaUrl}) => DiaryModel(
    id: id, userId: userId, title: title, content: content,
    location: location, tag: tag, mood: mood,
    thumbEmoji: thumbEmoji, date: date, createdAt: createdAt,
    favorite: favorite ?? this.favorite,
    thumbMediaUrl: thumbMediaUrl ?? this.thumbMediaUrl,
  );
}

// lib/models/adventure_model.dart

class AdventureModel {
  final String id;
  final String userId;
  final String title;
  final String type;
  final String status; // 'todo' | 'done'
  final String? location;
  final String? notes;
  final DateTime? date;
  final DateTime createdAt;

  AdventureModel({
    required this.id, required this.userId, required this.title,
    required this.type, this.status = 'todo', this.location,
    this.notes, this.date, required this.createdAt,
  });

  factory AdventureModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AdventureModel(
      id: doc.id, userId: d['userId'] ?? '', title: d['title'] ?? '',
      type: d['type'] ?? 'other', status: d['status'] ?? 'todo',
      location: d['location'], notes: d['notes'],
      date: (d['date'] as Timestamp?)?.toDate(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'title': title, 'type': type, 'status': status,
    'location': location, 'notes': notes,
    'date': date != null ? Timestamp.fromDate(date!) : null,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  AdventureModel copyWith({String? status}) => AdventureModel(
    id: id, userId: userId, title: title, type: type,
    location: location, notes: notes, date: date, createdAt: createdAt,
    status: status ?? this.status,
  );
}

// lib/models/person_model.dart

class PersonModel {
  final String id;
  final String userId;
  final String name;
  final String? category;
  final String? nationality;
  final String? profession;
  final String? where;
  final DateTime? when;
  final String avatar;
  final String? avatarUrl;
  final String? notes;
  final String? trips;
  final Map<String, String> socials;
  final DateTime createdAt;

  PersonModel({
    required this.id, required this.userId, required this.name,
    this.category, this.nationality, this.profession,
    this.where, this.when, this.avatar = '👤', this.avatarUrl,
    this.notes, this.trips, this.socials = const {}, required this.createdAt,
  });

  factory PersonModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return PersonModel(
      id: doc.id, userId: d['userId'] ?? '', name: d['name'] ?? '',
      category: d['category'], nationality: d['nationality'],
      profession: d['profession'], where: d['where'],
      when: (d['when'] as Timestamp?)?.toDate(),
      avatar: d['avatar'] ?? '👤', avatarUrl: d['avatarUrl'],
      notes: d['notes'], trips: d['trips'],
      socials: Map<String, String>.from(d['socials'] ?? {}),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'name': name, 'category': category,
    'nationality': nationality, 'profession': profession,
    'where': where, 'when': when != null ? Timestamp.fromDate(when!) : null,
    'avatar': avatar, 'avatarUrl': avatarUrl, 'notes': notes,
    'trips': trips, 'socials': socials, 'createdAt': Timestamp.fromDate(createdAt),
  };
}

// lib/models/document_model.dart

class DocumentModel {
  final String id;
  final String userId;
  final String name;
  final String category;
  final String? number;
  final DateTime? expiry;
  final String? fileUrl;
  final String? fileName;
  final String? notes;
  final DateTime createdAt;

  DocumentModel({
    required this.id, required this.userId, required this.name,
    required this.category, this.number, this.expiry,
    this.fileUrl, this.fileName, this.notes, required this.createdAt,
  });

  factory DocumentModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return DocumentModel(
      id: doc.id, userId: d['userId'] ?? '', name: d['name'] ?? '',
      category: d['category'] ?? 'Other', number: d['number'],
      expiry: (d['expiry'] as Timestamp?)?.toDate(),
      fileUrl: d['fileUrl'], fileName: d['fileName'], notes: d['notes'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'name': name, 'category': category,
    'number': number,
    'expiry': expiry != null ? Timestamp.fromDate(expiry!) : null,
    'fileUrl': fileUrl, 'fileName': fileName, 'notes': notes,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  bool get isExpired => expiry != null && expiry!.isBefore(DateTime.now());
  bool get isExpiringSoon => expiry != null && !isExpired &&
      expiry!.difference(DateTime.now()).inDays < 90;
}

// lib/models/expense_model.dart

class ExpenseModel {
  final String id;
  final String userId;
  final String title;
  final String category;
  final double amount;
  final String? location;
  final String? payMethod;
  final String? notes;
  final DateTime date;
  final DateTime createdAt;

  ExpenseModel({
    required this.id, required this.userId, required this.title,
    required this.category, required this.amount, this.location,
    this.payMethod, this.notes, required this.date, required this.createdAt,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id, userId: d['userId'] ?? '', title: d['title'] ?? '',
      category: d['category'] ?? 'misc', amount: (d['amount'] ?? 0).toDouble(),
      location: d['location'], payMethod: d['payMethod'], notes: d['notes'],
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'title': title, 'category': category, 'amount': amount,
    'location': location, 'payMethod': payMethod, 'notes': notes,
    'date': Timestamp.fromDate(date), 'createdAt': Timestamp.fromDate(createdAt),
  };
}

// lib/models/planner_model.dart

class PlannerModel {
  final String id;
  final String userId;
  final String title;
  final String type;
  final String status; // upcoming | reminder | done
  final String? location;
  final String? time;
  final String? notes;
  final bool done;
  final DateTime date;
  final DateTime createdAt;

  PlannerModel({
    required this.id, required this.userId, required this.title,
    required this.type, this.status = 'upcoming', this.location,
    this.time, this.notes, this.done = false,
    required this.date, required this.createdAt,
  });

  factory PlannerModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return PlannerModel(
      id: doc.id, userId: d['userId'] ?? '', title: d['title'] ?? '',
      type: d['type'] ?? 'other', status: d['status'] ?? 'upcoming',
      location: d['location'], time: d['time'], notes: d['notes'],
      done: d['done'] ?? false,
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'title': title, 'type': type, 'status': status,
    'location': location, 'time': time, 'notes': notes, 'done': done,
    'date': Timestamp.fromDate(date), 'createdAt': Timestamp.fromDate(createdAt),
  };

  String get timeSlot {
    if (time == null) return '🌙 Night';
    final h = int.tryParse(time!.split(':')[0]) ?? 0;
    if (h >= 6 && h < 12) return '🌅 Morning';
    if (h >= 12 && h < 17) return '☀️ Afternoon';
    if (h >= 17 && h < 21) return '🌆 Evening';
    return '🌙 Night';
  }

  PlannerModel copyWith({bool? done, String? status}) => PlannerModel(
    id: id, userId: userId, title: title, type: type,
    location: location, time: time, notes: notes, date: date, createdAt: createdAt,
    done: done ?? this.done, status: status ?? this.status,
  );
}

// lib/models/vault_model.dart

class VaultModel {
  final String id;
  final String userId;
  final String title;
  final String type; // video | setup | file
  final String? mediaUrl;
  final String? mediaName;
  final String? notes;
  final DateTime? date;
  final DateTime createdAt;

  VaultModel({
    required this.id, required this.userId, required this.title,
    required this.type, this.mediaUrl, this.mediaName, this.notes,
    this.date, required this.createdAt,
  });

  factory VaultModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return VaultModel(
      id: doc.id, userId: d['userId'] ?? '', title: d['title'] ?? '',
      type: d['type'] ?? 'video', mediaUrl: d['mediaUrl'],
      mediaName: d['mediaName'], notes: d['notes'],
      date: (d['date'] as Timestamp?)?.toDate(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'title': title, 'type': type, 'mediaUrl': mediaUrl,
    'mediaName': mediaName, 'notes': notes,
    'date': date != null ? Timestamp.fromDate(date!) : null,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

// lib/models/emergency_model.dart

class EmergencyModel {
  final String id;
  final String userId;
  final String name;
  final String? relation;
  final String? phone;
  final String? whatsapp;
  final String? email;
  final String icon;
  final DateTime createdAt;

  EmergencyModel({
    required this.id, required this.userId, required this.name,
    this.relation, this.phone, this.whatsapp, this.email,
    this.icon = '👤', required this.createdAt,
  });

  factory EmergencyModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return EmergencyModel(
      id: doc.id, userId: d['userId'] ?? '', name: d['name'] ?? '',
      relation: d['relation'], phone: d['phone'], whatsapp: d['whatsapp'],
      email: d['email'], icon: d['icon'] ?? '👤',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId, 'name': name, 'relation': relation,
    'phone': phone, 'whatsapp': whatsapp, 'email': email,
    'icon': icon, 'createdAt': Timestamp.fromDate(createdAt),
  };
}

// lib/models/wallet_model.dart (budget stored per user)

class WalletSettingsModel {
  final String userId;
  final double budget;

  WalletSettingsModel({required this.userId, required this.budget});

  factory WalletSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return WalletSettingsModel(userId: doc.id, budget: (d['budget'] ?? 50000).toDouble());
  }

  Map<String, dynamic> toFirestore() => {'budget': budget};
}
