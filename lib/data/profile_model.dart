class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final DateTime createdAt;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatarUrl: json['avatar_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
  Map<String , dynamic>toJson(){
    return {
      "id" : id,
      "name" : name,
      "email" : email,
      "avatar_url" : avatarUrl,
      "created_at" : createdAt.toIso8601String()
    };
  }
}
