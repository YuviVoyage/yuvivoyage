// lib/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String handle;
  final String bio;
  final String avatar;
  final String? avatarUrl;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    this.handle = '@yuvivoyage',
    this.bio = 'Exploring the world, one country at a time. 🌍✈️',
    this.avatar = '👑',
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      handle: data['handle'] ?? '@yuvivoyage',
      bio: data['bio'] ?? '',
      avatar: data['avatar'] ?? '👑',
      avatarUrl: data['avatarUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'handle': handle,
    'bio': bio,
    'avatar': avatar,
    'avatarUrl': avatarUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  UserModel copyWith({
    String? name, String? handle, String? bio, String? avatar, String? avatarUrl,
  }) => UserModel(
    uid: uid, createdAt: createdAt,
    name: name ?? this.name, handle: handle ?? this.handle,
    bio: bio ?? this.bio, avatar: avatar ?? this.avatar,
    avatarUrl: avatarUrl ?? this.avatarUrl,
  );
}
