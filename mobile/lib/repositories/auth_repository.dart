import '../models/user.dart';
import '../services/api_client.dart';

class AuthSession {
  final String token;
  final AppUser user;

  AuthSession({required this.token, required this.user});
}

class AuthRepository {
  final ApiClient _client;

  AuthRepository(this._client);

  Future<AuthSession> register(String name, String email, String password) async {
    final json = await _client.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    return _session(json);
  }

  Future<AuthSession> login(String email, String password) async {
    final json = await _client.post('/auth/login', {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    return _session(json);
  }

  Future<AppUser> me() async {
    final json = await _client.get('/auth/me') as Map<String, dynamic>;
    return AppUser.fromJson(json);
  }

  AuthSession _session(Map<String, dynamic> json) {
    return AuthSession(
      token: json['token'] as String,
      user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
