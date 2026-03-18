class User {
  final String id;
  final String email;
  final String role;
  final bool isActive;
  final Profile? profile;

  User({required this.id, required this.email, required this.role, this.isActive = true, this.profile});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      role: json['role'],
      isActive: json['isActive'] ?? true,
      profile: json['profile'] != null ? Profile.fromJson(json['profile']) : null,
    );
  }
}

class Profile {
  final String? fullName;
  final String? studentId;
  final String? phoneNumber;
  final String? avatarUrl;

  Profile({this.fullName, this.studentId, this.phoneNumber, this.avatarUrl});

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      fullName: json['fullName'],
      studentId: json['studentId'],
      phoneNumber: json['phoneNumber'],
      avatarUrl: json['avatarUrl'],
    );
  }
}

class AuthResponse {
  final String token;
  final User user;

  AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      user: User(
        id: json['user']['id'],
        email: json['user']['email'],
        role: json['user']['role'],
        profile: Profile(fullName: json['user']['fullName']),
      ),
    );
  }
}
