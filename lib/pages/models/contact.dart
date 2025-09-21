class Contact {
  final String id;
  final String userId;
  final String name;
  final String? phone;
  final String? email;
  final String? note;
  final DateTime? createdAt;
  final bool? isFavorite;

  Contact({
    required this.id,
    required this.userId,
    required this.name,
    this.phone,
    this.email,
    this.note,
    this.createdAt,
    this.isFavorite,
  });

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      note: map['note'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      isFavorite: map['is_favorite'] as bool? ?? false,
    );
  }
}
