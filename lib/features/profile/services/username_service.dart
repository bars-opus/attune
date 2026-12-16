// lib/core/services/username_service.dart

import 'package:attune/features/profile/repositories/profile_repository_interface.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Why a username is not acceptable. The service has no context, so it
/// returns this code (as [ValidationResult.errorMessage], its `name`) and the
/// screen turns it into text with [usernameProblemText].
enum UsernameProblem {
  empty,
  tooShort,
  tooLong,
  badChars,
  badStart,
  taken,
  checkFailed,
}

/// The translated text for a username error code; any other text (for
/// example one set elsewhere) is returned as it is.
String usernameProblemText(AppLocalizations loc, String code) {
  if (code == UsernameProblem.empty.name) return loc.profile_usernameEmpty;
  if (code == UsernameProblem.tooShort.name) return loc.profile_usernameTooShort;
  if (code == UsernameProblem.tooLong.name) return loc.profile_usernameTooLong;
  if (code == UsernameProblem.badChars.name) return loc.profile_usernameBadChars;
  if (code == UsernameProblem.badStart.name) return loc.profile_usernameBadStart;
  if (code == UsernameProblem.taken.name) return loc.profile_usernameTaken;
  if (code == UsernameProblem.checkFailed.name) {
    return loc.profile_usernameCheckFailed;
  }
  return code;
}

/// A pure service class for username validation and operations
/// No Flutter dependencies - can be used in any layer (providers, repositories, use cases)
class UsernameService {
  final ProfileRepository _repository;

  UsernameService({required ProfileRepository repository})
    : _repository = repository;

  /// Validates username format without checking availability
  /// Returns ValidationResult with error message if invalid
  ValidationResult validateUsername(String username) {
    if (username.isEmpty) {
      return ValidationResult.invalid(UsernameProblem.empty.name);
    }

    if (username.length < 3) {
      return ValidationResult.invalid(UsernameProblem.tooShort.name);
    }

    if (username.length > 30) {
      return ValidationResult.invalid(UsernameProblem.tooLong.name);
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return ValidationResult.invalid(UsernameProblem.badChars.name);
    }

    if (RegExp(r'^[0-9_]').hasMatch(username)) {
      return ValidationResult.invalid(UsernameProblem.badStart.name);
    }

    return ValidationResult.valid();
  }

  /// Checks if username is available (not taken)
  Future<bool> isUsernameAvailable(String username) async {
    // First validate format
    final validation = validateUsername(username);
    if (!validation.isValid) {
      return false;
    }

    // Then check with repository
    return await _repository.isUsernameAvailable(username);
  }

  /// Comprehensive validation including availability check
  /// Use this when you need both format and availability in one call
  Future<ValidationResult> validateUsernameWithAvailability(
    String username,
  ) async {
    // Format validation first
    final formatValidation = validateUsername(username);
    if (!formatValidation.isValid) {
      return formatValidation;
    }

    // Check availability
    try {
      final isAvailable = await _repository.isUsernameAvailable(username);
      if (!isAvailable) {
        return ValidationResult.invalid(UsernameProblem.taken.name);
      }
      return ValidationResult.valid();
    } catch (e) {
      return ValidationResult.invalid(UsernameProblem.checkFailed.name);
    }
  }

  /// Sanitize username (remove special characters, lowercase, etc.)
  String sanitizeUsername(String username) {
    return username
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '') // Remove invalid chars
        .trim();
  }
}

/// Simple validation result class
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult._({required this.isValid, this.errorMessage});

  factory ValidationResult.valid() => const ValidationResult._(isValid: true);

  factory ValidationResult.invalid(String message) {
    return ValidationResult._(isValid: false, errorMessage: message);
  }
}
