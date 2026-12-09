/// Minimal auth surface the controller needs, so features never touch
/// `supabase_flutter` directly and tests can drive sign-in without a server.
abstract interface class AuthRepository {
  /// The signed-in user id, if a local session exists.
  String? get currentUserId;

  /// The signed-in user's email, for account-status screens.
  String? get currentEmail;

  /// Emits the user id whenever the local session changes.
  Stream<String?> get userIdChanges;

  Future<void> signIn({required String email, required String password});

  /// Returns whether Supabase created a session immediately. A null/absent
  /// session means email confirmation is still required.
  Future<bool> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> metadata,
  });

  Future<void> signOut();
}
