/// Model representing user.
class User {
  final int id;
  final String email;
  
  // Premium details.
  final DateTime? premiumUntil;
  final bool hasPremium;
  final double premiumPrice;

  User({
    required this.id, required this.email, this.premiumUntil, required this.hasPremium, required this.premiumPrice
  });

  /// Creates instance of [User] from json API responses.
  factory User.fromJson(Map<String, dynamic> json) {
    DateTime? premiumUntil = json["premium_until"] != null 
      ? DateTime.parse(json["premium_until"]) 
      : null;
    return User(
      id: json["id"],
      email: json["email"],
      hasPremium: json["has_premium"],
      premiumUntil: premiumUntil,
      premiumPrice: (json["premium_price"] as num).toDouble()
    );
  }

  /// Returns a modified copy of this user.
  User copyWith({String? email, DateTime? premiumUntil, bool? hasPremium}) {
    return User(
      id: id,
      email: email ?? this.email,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      hasPremium: hasPremium ?? this.hasPremium,
      premiumPrice: premiumPrice
    );
  }
}