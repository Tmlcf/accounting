class UserModel {
  final String id;
  final String fname;
  final String lname;
  final String email;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.fname,
    required this.lname,
    required this.email,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fname: json['fname'] as String,
      lname: json['lname'] as String,
      email: json['email'] as String,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fname': fname,
      'lname': lname,
      'email': email,
      'created_at': createdAt,
    };
  }
}
