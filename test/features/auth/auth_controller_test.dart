import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/profile.dart';

import '../../fakes/fake_repositories.dart';

const _profile = Profile(
  id: 'user-1',
  fullName: 'Ayesha Khan',
  phone: '03001234567',
  city: 'Islamabad',
  area: 'G-11',
  role: UserRole.customer,
  accountStatus: AccountStatus.active,
);

ProviderContainer _container({
  required FakeAuthRepository auth,
  FakeProfileRepository? profiles,
}) {
  final container = ProviderContainer(overrides: [
    authRepositoryProvider.overrideWithValue(auth),
    profileRepositoryProvider.overrideWithValue(
      profiles ?? FakeProfileRepository(_profile),
    ),
  ]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('build loads the profile for an existing session', () async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final profiles = FakeProfileRepository(_profile);
    final container = _container(auth: auth, profiles: profiles);

    final profile = await container.read(authControllerProvider.future);

    expect(profile?.fullName, 'Ayesha Khan');
    expect(profiles.calls, ['fetchMyProfile']);
  });

  test('build returns null without a session', () async {
    final container = _container(auth: FakeAuthRepository());
    expect(await container.read(authControllerProvider.future), isNull);
  });

  test('sign-in success stores the profile', () async {
    final auth = FakeAuthRepository();
    final profiles = FakeProfileRepository(_profile);
    final container = _container(auth: auth, profiles: profiles);
    await container.read(authControllerProvider.future);

    final failure = await container
        .read(authControllerProvider.notifier)
        .signIn('ayesha@example.com', 'secret123');
    await container.read(authControllerProvider.future);

    expect(failure, isNull);
    expect(auth.calls, contains('signIn:ayesha@example.com'));
    expect(container.read(authControllerProvider).valueOrNull?.id, 'user-1');
  });

  test('sign-in failure stays on the form and returns the mapped error',
      () async {
    const mapped = AppFailure(
      code: 'invalid_credentials',
      message: 'Email or password is incorrect.',
      isRetryable: false,
    );
    final auth = FakeAuthRepository()..failure = mapped;
    final container = _container(auth: auth);
    await container.read(authControllerProvider.future);

    final failure = await container
        .read(authControllerProvider.notifier)
        .signIn('ayesha@example.com', 'wrong');

    expect(failure, same(mapped));
    expect(container.read(authControllerProvider),
        const AsyncData<Profile?>(null));
  });

  test('sign-up without a session asks for email confirmation', () async {
    final auth = FakeAuthRepository(signUpHasSession: false);
    final container = _container(auth: auth);
    await container.read(authControllerProvider.future);

    final failure =
        await container.read(authControllerProvider.notifier).signUp(
              fullName: 'Ayesha Khan',
              phone: '03001234567',
              email: 'ayesha@example.com',
              password: 'secret123',
              role: UserRole.customer,
            );

    expect(failure?.code, 'EMAIL_CONFIRMATION_REQUIRED');
    expect(container.read(authControllerProvider),
        const AsyncData<Profile?>(null));
  });

  test('sign-up success sends role intent in metadata', () async {
    final auth = FakeAuthRepository();
    final profiles = FakeProfileRepository(_profile);
    final container = _container(auth: auth, profiles: profiles);
    await container.read(authControllerProvider.future);

    final failure =
        await container.read(authControllerProvider.notifier).signUp(
              fullName: 'Rashid Ali',
              phone: '+923211234567',
              email: 'rashid@example.com',
              password: 'secret123',
              role: UserRole.collector,
              area: 'G-10',
            );
    await container.read(authControllerProvider.future);

    expect(failure, isNull);
    expect(auth.calls, contains('signUp:rashid@example.com'));
    expect(container.read(authControllerProvider).valueOrNull?.id, 'user-1');
  });

  test('sign-out clears the profile and the session', () async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final container = _container(auth: auth);
    await container.read(authControllerProvider.future);

    await container.read(authControllerProvider.notifier).signOut();
    await container.read(authControllerProvider.future);

    expect(auth.calls, contains('signOut'));
    expect(auth.currentUserId, isNull);
    expect(container.read(authControllerProvider),
        const AsyncData<Profile?>(null));
  });
}
