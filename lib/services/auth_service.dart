import 'package:skillpath/models/user.dart';
import 'package:skillpath/services/api_client.dart';
import 'package:skillpath/services/token_storage.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _api = ApiClient.instance();
  final TokenStorage _storage = TokenStorage();

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<void> initialize() async {
    await _api.init();
    final storedUser = await _storage.readUser();
    if (storedUser != null) {
      _currentUser = User.fromMap(storedUser);
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      final response = await _api.post('/auth/login', body: {
        'username': username,
        'password': password,
      });
      final token = response['token'] as String?;
      final userMap = response['user'] as Map<String, dynamic>?;

      if (token == null || userMap == null) {
        return false;
      }

      final user = User.fromMap(userMap);
      _currentUser = user;
      await _api.setToken(token);
      await _storage.saveUser(user.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> registerContractor({
    required String username,
    required String password,
    required String name,
    required String email,
  }) async {
    await _api.post('/auth/register', body: {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'password_confirmation': password,
    });
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {
      // ignore network errors while logging out
    }
    await _api.clearToken();
    await _storage.clearUser();
    _currentUser = null;
  }

  bool get isLoggedIn => _currentUser != null;
  bool get isTrainer => _currentUser?.role == UserRole.trainer;
  bool get isContractor => _currentUser?.role == UserRole.contractor;
  bool get isExamCreator => _currentUser?.role == UserRole.examCreator;
}
