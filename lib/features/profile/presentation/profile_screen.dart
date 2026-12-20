import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/enums.dart';
import '../../../domain/models/profile.dart';
import '../application/profile_edit_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _save(Profile profile) async {
    final saved =
        await ref.read(profileEditControllerProvider(profile).notifier).save();
    if (!mounted) return;
    if (saved) showAppSnack(context, 'Profile updated.');
  }

  Future<void> _signOut() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to request or track pickups.',
      confirmLabel: 'Sign out',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(authControllerProvider.notifier).signOut();
    } catch (error) {
      if (!mounted) return;
      showAppSnack(
        context,
        error is AppFailure
            ? error.message
            : 'Could not sign out. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);

    return PaperScaffold(
      child: profile.when(
        loading: () => ListView(
          padding: const EdgeInsets.only(top: AppTokens.space24),
          children: const [
            Center(child: LoadingBlock(lines: 6)),
          ],
        ),
        error: (error, _) => ErrorState(
          failure: error is AppFailure
              ? error
              : const AppFailure(
                  code: 'PROFILE',
                  message: 'We could not load your profile.',
                  isRetryable: true,
                ),
          onRetry: () => ref.read(authControllerProvider.notifier).refresh(),
        ),
        data: (profile) {
          if (profile == null) {
            return const EmptyState(
              icon: Icons.person_outline,
              title: 'Please sign in',
              message: 'Your profile appears after signing in.',
            );
          }
          return _ProfileForm(
            profile: profile,
            onSave: () => _save(profile),
            onSignOut: _signOut,
          );
        },
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({
    required this.profile,
    required this.onSave,
    required this.onSignOut,
  });

  final Profile profile;
  final VoidCallback onSave;
  final VoidCallback onSignOut;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _cityController = TextEditingController(text: ProfileEditState.city);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _phoneController = TextEditingController(text: widget.profile.phone);
  }

  @override
  void didUpdateWidget(covariant _ProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.fullName != widget.profile.fullName) {
      _nameController.text = widget.profile.fullName;
    }
    if (oldWidget.profile.phone != widget.profile.phone) {
      _phoneController.text = widget.profile.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  String get _initials {
    final parts = widget.profile.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.substring(0, 1);
    final last = parts.length > 1 ? parts.last.substring(0, 1) : '';
    return '$first$last'.toUpperCase();
  }

  String get _roleLabel =>
      widget.profile.role == UserRole.customer ? 'CUSTOMER' : 'KABARIWALA';

  String get _statusLabel => switch (widget.profile.accountStatus) {
        AccountStatus.active => 'Active',
        AccountStatus.pending => 'Pending verification',
        AccountStatus.suspended => 'Suspended',
      };

  @override
  Widget build(BuildContext context) {
    final provider = profileEditControllerProvider(widget.profile);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppTokens.space24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.moss,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials,
                semanticsLabel: 'Initials $_initials',
                style: AppTypography.h2.copyWith(
                  color: colors.isDark ? colors.paper : colors.paperRaised,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.profile.fullName,
                    style: AppTypography.h2.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Semantics(
                    label: 'Role $_roleLabel',
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8,
                        vertical: AppTokens.space4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTokens.radiusXs),
                        border: Border.all(color: colors.ochre),
                      ),
                      child: Text(
                        _roleLabel,
                        style: AppTypography.label
                            .copyWith(color: colors.ochreInk),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        if (stacked)
          _ReadOnlyStatusRow(label: 'Account status', value: _statusLabel)
        else
          LedgerRow(label: 'Account status', value: _statusLabel),
        const SizedBox(height: AppTokens.space24),
        Focus(
          skipTraversal: true,
          onFocusChange: (focused) {
            if (!focused) controller.validateFullName();
          },
          child: AppTextField(
            label: 'Full name',
            controller: _nameController,
            maxLength: 80,
            enabled: !state.saving,
            error: state.fullNameError,
            onChanged: controller.setFullName,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Focus(
          skipTraversal: true,
          onFocusChange: (focused) {
            if (!focused) controller.validatePhone();
          },
          child: AppTextField(
            label: 'Phone',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 16,
            enabled: !state.saving,
            error: state.phoneError,
            onChanged: controller.setPhone,
            textInputAction: TextInputAction.done,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        IgnorePointer(
          ignoring: state.saving,
          child: AreaDropdown(
            value: state.area,
            onChanged: controller.setArea,
            label: 'Area',
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        AppTextField(
          label: 'City',
          controller: _cityController,
          enabled: false,
        ),
        if (state.failure != null) ...[
          const SizedBox(height: AppTokens.space16),
          _ProfileFailureBanner(failure: state.failure!),
        ],
        const SizedBox(height: AppTokens.space24),
        PrimaryButton(
          label: 'Save changes',
          loading: state.saving,
          onPressed: state.saving ? null : widget.onSave,
        ),
        const SizedBox(height: AppTokens.space32),
        const PerforatedDivider(),
        const SizedBox(height: AppTokens.space16),
        SecondaryButton(
          label: 'Sign out',
          icon: Icons.logout,
          danger: true,
          onPressed: state.saving ? null : widget.onSignOut,
        ),
      ],
    );
  }
}

class _ReadOnlyStatusRow extends StatelessWidget {
  const _ReadOnlyStatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.body.copyWith(color: colors.inkSoft),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            value,
            style: AppTypography.bodyStrong.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}

class _ProfileFailureBanner extends StatelessWidget {
  const _ProfileFailureBanner({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(
          color: colors.rustSoft,
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          border: Border(left: BorderSide(color: colors.rust, width: 2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 20, color: colors.rust),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Text(
                failure.message,
                style: AppTypography.body.copyWith(color: colors.rust),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
