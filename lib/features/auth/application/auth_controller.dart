import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../domain/enums.dart';
import '../../../domain/models/profile.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, Profile?>(AuthController.new);

/// Convenience view of the signed-in profile for screens.
final currentProfileProvider =
    Provider<AsyncValue<Profile?>>((ref) => ref.watch(authControllerProvider));

class AuthController extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final user = await ref.watch(authSessionProvider.future);
    if (user == null) return null;
    return ref.watch(profileRepositoryProvider).fetchMyProfile();
  }

  Future<AppFailure?> signIn(String email, String password) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(supabaseClientProvider)
          .auth
          .signInWithPassword(email: email.trim(), password: password);
      final profile =
          await ref.read(profileRepositoryProvider).fetchMyProfile();
      state = AsyncData(profile);
      return null;
    } catch (error) {
      // A failed attempt must not replace the router with the startup error.
      state = const AsyncData(null);
      return mapAuthError(error);
    }
  }

  Future<AppFailure?> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
    String city = 'Islamabad',
    String? area,
  }) async {
    state = const AsyncLoading();
    try {
      final AuthResponse response =
          await ref.read(supabaseClientProvider).auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'city': city,
          'area': area,
          'role': role == UserRole.collector ? 'collector' : 'customer',
        },
      );
      if (response.session == null) {
        throw const AppFailure(
          code: 'EMAIL_CONFIRMATION_REQUIRED',
          message: 'Confirm your email, then sign in.',
          isRetryable: false,
        );
      }
      final profile =
          await ref.read(profileRepositoryProvider).fetchMyProfile();
      state = AsyncData(profile);
      return null;
    } catch (error) {
      state = const AsyncData(null);
      return mapAuthError(error);
    }
  }

  Future<void> signOut() async {
    await ref.read(supabaseClientProvider).auth.signOut();
    state = const AsyncData(null);
  }

  Future<void> refresh() async {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    if (user == null) {
      state = const AsyncData(null);
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(profileRepositoryProvider).fetchMyProfile());
  }
}

/// Maps the auth exceptions the sign-in/sign-up screens can surface.
AppFailure mapAuthError(Object error) {
  if (error is AppFailure) return error;
  if (error is AuthException) {
    final code = error.code ?? 'AUTH';
    final message = switch (code) {
      'invalid_credentials' => 'Email or password is incorrect.',
      'user_already_exists' ||
      'email_exists' =>
        'An account with this email already exists.',
      'weak_password' => 'Choose a stronger password (at least 8 characters).',
      'email_not_confirmed' => 'Confirm your email, then sign in.',
      _ => 'We could not sign you in. Please try again.',
    };
    return AppFailure(code: code, message: message, isRetryable: false);
  }
  if (error is SocketException || error is TimeoutException) {
    return const AppFailure(
      code: 'NETWORK',
      message: 'Check your connection and try again.',
      isRetryable: true,
    );
  }
  return const AppFailure(
    code: 'UNKNOWN',
    message: 'Something went wrong. Please retry.',
    isRetryable: true,
  );
}
