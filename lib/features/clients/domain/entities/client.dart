class Client {
  final String id;
  final String initials;
  final String name;
  final String email;
  final String phone;
  final String? avatar;
  final String lastVisit;
  final int totalVisits;

  const Client({
    required this.id,
    required this.initials,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar,
    required this.lastVisit,
    required this.totalVisits,
  });
} 