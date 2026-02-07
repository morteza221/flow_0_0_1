class UserModel {
  final int id;
  final String name;
  final String username;
  final String email;
  final String image;
  final String token;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.image,
    required this.token,
  });
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "username": username,
      "email": email,
      "image": image,
      "token": token,
    };
  }

  UserModel withCopy({
    int? id,
    String? name,
    String? username,
    String? email,
    String? image,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      image: image ?? this.image,
      token: token ?? this.token,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'].toString(),
      username: json['username'].toString(),
      email: json['email'].toString(),
      image: json['image'].toString(),
      token: json["token"].toString(),
    );
  }
}
