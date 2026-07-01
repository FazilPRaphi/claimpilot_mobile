import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/storage/secure_storage.dart';
import '../../shared/models/api_response.dart';
import '../../shared/models/user_model.dart';

/// The authentication states.
enum AuthStatus { initial, authenticated, unauthenticated }

/// Auth state wrapper.
class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isLoading;

  AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  factory AuthState.initial() => AuthState(status: AuthStatus.initial);
  factory AuthState.loading() => AuthState(status: AuthStatus.initial, isLoading: true);
  factory AuthState.authenticated(UserModel user) =>
      AuthState(status: AuthStatus.authenticated, user: user);
  factory AuthState.unauthenticated({String? error}) =>
      AuthState(status: AuthStatus.unauthenticated, errorMessage: error);

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Provider for managing auth state using modern Riverpod Notifier.
final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});

class AuthNotifier extends Notifier<AuthState> {
  late final SecureStorage _secureStorage;
  late final ApiClient _apiClient;

  @override
  AuthState build() {
    _secureStorage = ref.watch(secureStorageProvider);
    _apiClient = ref.watch(apiClientProvider);
    
    // Asynchronously check auth status after build finishes
    Future.microtask(() => checkAuth());
    
    return AuthState.initial();
  }

  /// Verifies if a stored JWT exists, fetching user details if true.
  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await _secureStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        state = AuthState.unauthenticated();
        return;
      }

      // Fetch user profile from `/users/me`
      final response = await _apiClient.get('/users/me');
      final apiResponse = ApiResponse<UserModel>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => UserModel.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        state = AuthState.authenticated(apiResponse.data!);
      } else {
        await _secureStorage.clearSession();
        state = AuthState.unauthenticated(error: apiResponse.message);
      }
    } catch (e) {
      debugPrint('Auto-login failed: $e');
      await _secureStorage.clearSession();
      state = AuthState.unauthenticated(error: e.toString());
    }
  }

  /// Authenticate the user with email and password.
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _apiClient.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final apiResponse = ApiResponse<AuthSession>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => AuthSession.fromJson(json as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final session = apiResponse.data!;
        await _secureStorage.saveAccessToken(session.accessToken);
        await _secureStorage.saveRefreshToken(session.refreshToken);
        
        // Fetch profile
        await checkAuth();
        return state.status == AuthStatus.authenticated;
      } else {
        state = AuthState.unauthenticated(error: apiResponse.message);
        return false;
      }
    } on ApiException catch (e) {
      state = AuthState.unauthenticated(error: e.message);
      return false;
    } catch (e) {
      state = AuthState.unauthenticated(error: e.toString());
      return false;
    }
  }

  /// Register a new user.
  Future<bool> register(String email, String password, String fullName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _apiClient.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
        },
      );

      final apiResponse = ApiResponse<dynamic>.fromJson(
        response.data as Map<String, dynamic>,
        (json) => json,
      );

      if (apiResponse.success) {
        state = AuthState.unauthenticated(error: null);
        return true;
      } else {
        state = AuthState.unauthenticated(error: apiResponse.message);
        return false;
      }
    } on ApiException catch (e) {
      state = AuthState.unauthenticated(error: e.message);
      return false;
    } catch (e) {
      state = AuthState.unauthenticated(error: e.toString());
      return false;
    }
  }

  /// Log out and clear session tokens.
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _secureStorage.clearSession();
    state = AuthState.unauthenticated();
  }
}
