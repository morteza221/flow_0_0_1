class SearchMemberModel {
  final int id;
  final String name;
  final String username;
  final String email;
  final String image;

  SearchMemberModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.image,
  });
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "username": username,
      "email": email,
      "image": image,
    };
  }

  SearchMemberModel withCopy({
    int? id,
    String? name,
    String? username,
    String? email,
    String? image,
  }) {
    return SearchMemberModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      image: image ?? this.image,
    );
  }

  factory SearchMemberModel.fromJson(Map<String, dynamic> json) {
    return SearchMemberModel(
      id: json['id'],
      name: json['name'].toString(),
      username: json['username'].toString(),
      email: json['email'].toString(),
      image: json['image'].toString(),
    );
  }
}
