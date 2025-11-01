class AppUser {
  final String email;
  final String name;
  final String photoPath;
  final bool isSubscribed;
  final bool isAdmin;

  AppUser({
    required this.email,
    required this.name,
    required this.photoPath,
    required this.isSubscribed,
    this.isAdmin = false,
  });

  AppUser copyWith({
    String? email,
    String? name,
    String? photoPath,
    bool? isSubscribed,
    bool? isAdmin,
  }) {
    return AppUser(
      email: email ?? this.email,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'photoPath': photoPath,
    'isSubscribed': isSubscribed ? 1 : 0, // ✅ simpan sebagai int
    'isAdmin': isAdmin ? 1 : 0, // ✅ simpan sebagai int
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    email: map['email'] ?? '',
    name: map['name'] ?? '',
    photoPath: map['photoPath'] ?? '',
    isSubscribed: (map['isSubscribed'] == 1 || map['isSubscribed'] == true),
    isAdmin: (map['isAdmin'] == 1 || map['isAdmin'] == true),
  );
}
