class User {
  final String id;
  final String email;
  final String role; // consumer, producer, delivery

  User({required this.id, required this.email, required this.role});
}