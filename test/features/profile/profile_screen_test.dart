import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/widgets/widgets.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/profile.dart';
import 'package:smartkabari/features/profile/presentation/profile_screen.dart';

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

Widget _app({
  required FakeAuthRepository auth,
  required FakeProfileRepository profiles,
}) =>
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
      child: const MaterialApp(home: ProfileScreen()),
    );

void _setView(Size size) {
  final view = TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .views
      .first;
  view.physicalSize = size;
  view.devicePixelRatio = 1;
}

void main() {
  setUp(() => _setView(const Size(1080, 2400)));

  tearDown(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('renders avatar initials, role badge and read-only status',
      (tester) async {
    await tester.pumpWidget(_app(
      auth: FakeAuthRepository(userId: 'user-1'),
      profiles: FakeProfileRepository(_profile),
    ));
    await tester.pumpAndSettle();

    expect(find.text('AK'), findsOneWidget);
    expect(find.text('Ayesha Khan'), findsWidgets);
    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.byType(AppTextField), findsNWidgets(3));
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('save calls updateMyProfile once and shows the snack',
      (tester) async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final profiles = FakeProfileRepository(_profile);
    await tester.pumpWidget(_app(auth: auth, profiles: profiles));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'Ayesha Khan Updated',
    );
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(
      profiles.calls.where((call) => call == 'updateMyProfile').length,
      1,
    );
    expect(find.text('Profile updated.'), findsOneWidget);
  });

  testWidgets('PHONE_INVALID maps to the inline phone error', (tester) async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final profiles = FakeProfileRepository(_profile);
    await tester.pumpWidget(_app(auth: auth, profiles: profiles));
    await tester.pumpAndSettle();

    profiles.failure = const AppFailure(
      code: 'PHONE_INVALID',
      message: 'Enter a valid Pakistani mobile number (03XX XXXXXXX).',
      isRetryable: false,
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a valid Pakistani mobile number (03XX XXXXXXX).'),
      findsOneWidget,
    );
    expect(
      profiles.calls.where((call) => call == 'updateMyProfile').length,
      1,
    );
    expect(find.byIcon(Icons.error_outline), findsNothing);
    expect(find.text('Profile updated.'), findsNothing);
  });

  testWidgets('sign out dialog cancels and then confirms', (tester) async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final profiles = FakeProfileRepository(_profile);
    await tester.pumpWidget(_app(auth: auth, profiles: profiles));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign out?'), findsOneWidget);
    expect(
      find.text('You will need to sign in again to request or track pickups.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(auth.calls, isNot(contains('signOut')));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Sign out'),
      ),
    );
    await tester.pumpAndSettle();

    expect(auth.calls, contains('signOut'));
    expect(find.text('Please sign in'), findsOneWidget);
  });

  testWidgets('profile load error can be retried', (tester) async {
    final auth = FakeAuthRepository(userId: 'user-1');
    final profiles = FakeProfileRepository(_profile)
      ..failure = const AppFailure(
        code: 'NETWORK',
        message: 'Check your connection and try again.',
        isRetryable: true,
      );
    await tester.pumpWidget(_app(auth: auth, profiles: profiles));
    await tester.pumpAndSettle();

    expect(find.text('Check your connection and try again.'), findsOneWidget);

    profiles.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('AK'), findsOneWidget);
  });
}
