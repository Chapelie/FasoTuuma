class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.email,
    required this.location,
    required this.photoUrl,
    required this.isArtisan,
  });

  final int id;
  final String firstname;
  final String lastname;
  final String phone;
  final String email;
  final String location;
  final String photoUrl;
  final bool isArtisan;

  String get name => '$firstname $lastname'.trim();

  UserProfile copyWith({
    String? firstname,
    String? lastname,
    String? phone,
    String? email,
    String? location,
    String? photoUrl,
    bool? isArtisan,
  }) =>
      UserProfile(
        id: id,
        firstname: firstname ?? this.firstname,
        lastname: lastname ?? this.lastname,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        location: location ?? this.location,
        photoUrl: photoUrl ?? this.photoUrl,
        isArtisan: isArtisan ?? this.isArtisan,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'firstname': firstname,
        'lastname': lastname,
        'phone': phone,
        'email': email,
        'city': location,
        'photo_url': photoUrl,
        'is_artisan': isArtisan ? 1 : 0,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
        id: map['id'] as int,
        firstname: map['firstname'] as String? ?? '',
        lastname: map['lastname'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        email: map['email'] as String? ?? '',
        location: map['city'] as String? ?? 'Ouagadougou',
        photoUrl: map['photo_url'] as String? ?? '',
        isArtisan: (map['is_artisan'] as int? ?? 0) == 1,
      );
}
