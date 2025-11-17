import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;

  const UserModel({required this.id, required this.email});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(id: json['id'] as String, email: json['email'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email};
  }

  UserModel copyWith({String? id, String? email}) {
    return UserModel(id: id ?? this.id, email: email ?? this.email);
  }

  @override
  List<Object> get props => [id, email];
}
