import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserRole role;
  final String? username;

  const AuthState(this.status, {this.role = UserRole.manager, this.username});
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController();
});

class AuthController extends StateNotifier<AuthState> {
  AuthController() : super(const AuthState(AuthStatus.loading)) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final isAuthed = prefs.getBool('auth_logged_in') ?? false;
    final username = prefs.getString('auth_username');
    final roleName = prefs.getString('auth_role') ?? 'manager';
    final role = roleName == 'driver' ? UserRole.driver : UserRole.manager;
    state = AuthState(
      isAuthed ? AuthStatus.authenticated : AuthStatus.unauthenticated,
      role: role,
      username: username,
    );
  }

  Future<bool> login(String username, String password,
      {UserRole role = UserRole.manager}) async {
    // Mock authentication logic
    if (username == 'sayali' && password == 'sayali2007') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auth_logged_in', true);
      await prefs.setString('auth_username', username);
      await prefs.setString('auth_role', role.name);
      state = AuthState(AuthStatus.authenticated, role: role, username: username);
      return true;
    }
    return false;
  }

  void logout() {
    SharedPreferences.getInstance().then((prefs) async {
      await prefs.setBool('auth_logged_in', false);
      await prefs.remove('auth_username');
      await prefs.remove('auth_role');
    });
    state = const AuthState(AuthStatus.unauthenticated);
  }

  Future<void> setRole(UserRole role) async {
    if (state.status != AuthStatus.authenticated) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_role', role.name);
    state = AuthState(state.status, role: role, username: state.username);
  }
}
