import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/validators/validators.dart';
import '../../../domain/models/profile.dart';

class ProfileEditState {
  const ProfileEditState({
    required this.fullName,
    required this.phone,
    this.area,
    this.fullNameError,
    this.phoneError,
    this.failure,
    this.saving = false,
  });

  static const city = 'Islamabad';
  static const _unset = Object();

  final String fullName;
  final String phone;
  final String? area;
  final String? fullNameError;
  final String? phoneError;
  final AppFailure? failure;
  final bool saving;

  ProfileEditState copyWith({
    String? fullName,
    String? phone,
    Object? area = _unset,
    Object? fullNameError = _unset,
    Object? phoneError = _unset,
    Object? failure = _unset,
    bool? saving,
  }) =>
      ProfileEditState(
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        area: identical(area, _unset) ? this.area : area as String?,
        fullNameError: identical(fullNameError, _unset)
            ? this.fullNameError
            : fullNameError as String?,
        phoneError: identical(phoneError, _unset)
            ? this.phoneError
            : phoneError as String?,
        failure:
            identical(failure, _unset) ? this.failure : failure as AppFailure?,
        saving: saving ?? this.saving,
      );
}

final profileEditControllerProvider = NotifierProvider.autoDispose
    .family<ProfileEditController, ProfileEditState, Profile>(
  ProfileEditController.new,
);

class ProfileEditController
    extends AutoDisposeFamilyNotifier<ProfileEditState, Profile> {
  bool _disposed = false;

  @override
  ProfileEditState build(Profile initialProfile) {
    ref.onDispose(() => _disposed = true);
    return ProfileEditState(
      fullName: initialProfile.fullName,
      phone: initialProfile.phone,
      area: initialProfile.area,
    );
  }

  void setFullName(String value) {
    if (_disposed || state.saving) return;
    state = state.copyWith(
      fullName: value,
      fullNameError: null,
      failure: null,
    );
  }

  void setPhone(String value) {
    if (_disposed || state.saving) return;
    state = state.copyWith(
      phone: value,
      phoneError: null,
      failure: null,
    );
  }

  void setArea(String? value) {
    if (_disposed || state.saving) return;
    state = state.copyWith(area: value, failure: null);
  }

  void validateFullName() {
    if (_disposed || state.saving) return;
    final error = Validators.name(state.fullName)
        ? null
        : 'Enter a full name between 2 and 80 characters.';
    state = state.copyWith(fullNameError: error);
  }

  void validatePhone() {
    if (_disposed || state.saving) return;
    final error = Validators.phone(state.phone)
        ? null
        : 'Enter a valid Pakistani mobile number (03XX XXXXXXX).';
    state = state.copyWith(phoneError: error);
  }

  bool validate() {
    if (_disposed) return false;
    final nameError = Validators.name(state.fullName)
        ? null
        : 'Enter a full name between 2 and 80 characters.';
    final phoneError = Validators.phone(state.phone)
        ? null
        : 'Enter a valid Pakistani mobile number (03XX XXXXXXX).';
    state = state.copyWith(
      fullNameError: nameError,
      phoneError: phoneError,
      failure: null,
    );
    return nameError == null && phoneError == null;
  }

  /// Saves the editable fields once, then refreshes the signed-in profile.
  /// Role and account status are deliberately never sent.
  Future<bool> save() async {
    if (_disposed || state.saving) return false;
    if (!validate()) return false;
    final form = state;
    state = form.copyWith(saving: true, failure: null);

    final repository = ref.read(profileRepositoryProvider);
    final auth = ref.read(authControllerProvider.notifier);
    final trimmedArea = form.area?.trim();
    try {
      await repository.updateMyProfile(
        fullName: form.fullName.trim(),
        phone: form.phone.trim(),
        city: ProfileEditState.city,
        area: trimmedArea == null || trimmedArea.isEmpty ? null : trimmedArea,
      );
      await auth.refresh();
      if (!_disposed) {
        state = state.copyWith(saving: false, failure: null);
      }
      return true;
    } on AppFailure catch (failure) {
      if (_disposed) return false;
      if (failure.code == 'PHONE_INVALID') {
        state = state.copyWith(
          saving: false,
          phoneError: failure.message,
          failure: null,
        );
      } else {
        state = state.copyWith(saving: false, failure: failure);
      }
      return false;
    } catch (_) {
      if (!_disposed) {
        state = state.copyWith(
          saving: false,
          failure: const AppFailure(
            code: 'UNKNOWN',
            message: 'Something went wrong. Please retry.',
            isRetryable: true,
          ),
        );
      }
      return false;
    }
  }
}
