import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/providers.dart';
import '../error/api_failure.dart';
import '../notifications/local_notification_service.dart';
import 'auth_session.dart';
import 'auth_user.dart';

/// Single source of truth for "who is logged in". The router redirects off
/// this state; `null` data means logged out.
class SessionController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final token = await tokenStorage.read();
    if (token == null) return null;

    try {
      final response = await ref.read(apiClientProvider).dio.get<Map<String, dynamic>>(
            '/user',
            options: Options(extra: {ApiClient.skipUnauthorizedHandler: true}),
          );
      return AuthUser.fromJson(response.data!);
    } on DioException catch (error) {
      // Only an expired/revoked token logs out. No signal or a server error
      // keeps the login: the splash offers a retry instead of the login page.
      final failure = ApiFailure.fromDioException(error);
      if (failure is! UnauthorizedFailure) throw failure;
      await tokenStorage.clear();
      return null;
    }
  }

  Future<void> signIn(AuthSession session, {required bool remember}) async {
    await ref.read(tokenStorageProvider).save(session.token, persist: remember);
    state = AsyncData(session.user);
  }

  /// After a Google-only account sets its first password.
  void markPasswordSet() {
    final user = state.valueOrNull;
    if (user != null) state = AsyncData(user.withPassword());
  }

  /// After the Pilih Minat screen saved the first interests.
  void markInterestsSet() {
    final user = state.valueOrNull;
    if (user != null) state = AsyncData(user.withInterests());
  }

  /// Leaves at once: the local session is cleared first, so the router shows
  /// the login screen without waiting for the network. The token is then
  /// revoked on the server in the background, sent explicitly because the
  /// storage is already empty; an offline phone still logs out.
  Future<void> signOut() async {
    final token = await ref.read(tokenStorageProvider).read();
    final apiClient = ref.read(apiClientProvider);
    await handleUnauthorized();
    if (token == null) return;

    apiClient.dio
        .post<Map<String, dynamic>>(
          '/auth/logout',
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
            extra: {ApiClient.skipUnauthorizedHandler: true},
          ),
        )
        .then<void>((_) {}, onError: (_) {});
  }

  Future<void> handleUnauthorized() async {
    await ref.read(tokenStorageProvider).clear();
    // The trip reminders belong to this account.
    ref.read(localNotificationServiceProvider).cancelAll().ignore();
    state = const AsyncData(null);
  }
}

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, AuthUser?>(SessionController.new);
