import 'package:equatable/equatable.dart';

/// The logged in user. Only data: no Firebase, no screen code.
///
/// We do not save it with Hive. Firebase keeps the login on the phone.
class AppUser extends Equatable {
  const AppUser({this.id, this.email});

  final String? id;
  final String? email;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id']?.toString(),
        email: json['email']?.toString(),
      );

  Map<String, dynamic> toJson() => {'id': id, 'email': email};

  AppUser copyWith({String? id, String? email}) =>
      AppUser(id: id ?? this.id, email: email ?? this.email);

  @override
  List<Object?> get props => [id, email];

  @override
  String toString() => 'AppUser(id: $id)';
}
