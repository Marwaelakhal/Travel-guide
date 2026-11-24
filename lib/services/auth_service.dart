/// The signed-in person. Same shape will be saved in the database later
/// (collection "users", document id = [id]).
class AppUser {
  final String id;
  final String name;
  final String email;
  final bool isGuest;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.isGuest = false,
  });

  String get firstName => name.trim().split(" ").first;
  String get initial =>
      name.trim().isEmpty ? "?" : name.trim()[0].toUpperCase();

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j["id"] as String,
    name: j["name"] as String? ?? "",
    email: j["email"] as String? ?? "",
    isGuest: j["isGuest"] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "isGuest": isGuest,
  };
}
