import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/enums.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.customer;
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _formError;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    final nameError = name.length < 2 || name.length > 80
        ? 'Enter your full name (2–80 characters).'
        : null;
    final phoneError = Validators.phone(phone)
        ? null
        : 'Enter a valid Pakistani mobile number.';
    final emailError = Validators.email(_email.text);
    final passwordError =
        _password.text.length < 8 ? 'Use at least 8 characters.' : null;

    setState(() {
      _nameError = nameError;
      _phoneError = phoneError;
      _emailError = emailError;
      _passwordError = passwordError;
      _formError = null;
    });
    if ([nameError, phoneError, emailError, passwordError]
        .any((error) => error != null)) {
      return;
    }

    await ref.read(authControllerProvider.notifier).signUp(
          fullName: name,
          phone: phone,
          email: _email.text,
          password: _password.text,
          role: _role,
        );

    final result = ref.read(authControllerProvider);
    if (result.hasError && mounted) {
      final error = result.error;
      setState(() {
        _formError = error is AppFailure
            ? error.message
            : 'We could not create your account. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;

    return PaperScaffold(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 32),
        children: [
          const Text('Create an account',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 24),
          AppTextField(
            label: 'Full name',
            controller: _name,
            error: _nameError,
            maxLength: 80,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Mobile number',
            controller: _phone,
            error: _phoneError,
            keyboardType: TextInputType.phone,
            maxLength: 13,
            helper: '03XX XXXXXXX or +92 3XX XXXXXXX',
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Email',
            controller: _email,
            error: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Password',
            controller: _password,
            error: _passwordError,
            obscureText: _obscure,
            helper: 'At least 8 characters.',
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            suffix: IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
            ),
          ),
          const SizedBox(height: 16),
          Text('I am a', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final role in UserRole.values)
                ChoiceChip(
                  label: Text(
                      role == UserRole.customer ? 'Customer' : 'Kabariwala'),
                  selected: _role == role,
                  onSelected:
                      loading ? null : (_) => setState(() => _role = role),
                ),
            ],
          ),
          if (_role == UserRole.collector) ...[
            const SizedBox(height: 8),
            const InfoNote(
              text:
                  'Kabariwala accounts are verified before accepting pickups.',
            ),
          ],
          if (_formError != null) ...[
            const SizedBox(height: 12),
            Text(_formError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Create account',
            loading: loading,
            onPressed: loading ? null : _submit,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: loading ? null : () => context.go(AppRoutes.login),
            child: const Text('I already have an account'),
          ),
        ],
      ),
    );
  }
}
