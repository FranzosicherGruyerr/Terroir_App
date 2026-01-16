class ProfileModel {
  final String id;
  final String username;
  final String address;

  const ProfileModel({
    required this.id,
    required this.username,
    required this.address,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      username: map['username'] as String,
      address: map['address'] as String? ?? '',
    );
  }
}
