class User {
  final String id;
  final String email;
  final String fullName;
  final String? profilePhoto;
  final String userType;
  final String? phone;
  final String? createdAt;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    this.profilePhoto,
    required this.userType,
    this.phone,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String parseId(dynamic id) {
      if (id == null) return '';
      if (id is Map && id.containsKey('\$oid')) return id['\$oid'].toString();
      return id.toString();
    }
    
    return User(
      id: parseId(json['id'] ?? json['_id']),
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      profilePhoto: json['profile_photo'],
      userType: json['user_type'] ?? 'member',
      phone: json['phone'] ?? json['user_phone'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'profile_photo': profilePhoto,
      'user_type': userType,
      'phone': phone,
      'created_at': createdAt,
    };
  }
}
