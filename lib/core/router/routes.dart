import '../../domain/enums.dart';
import '../../domain/models/profile.dart';

abstract final class AppRoutes {
  static const login = '/login',
      signup = '/signup',
      pending = '/pending',
      suspended = '/suspended';
  static const customerHome = '/customer/home',
      catalog = '/customer/catalog',
      estimate = '/customer/estimate',
      request = '/customer/request',
      pickups = '/customer/pickups',
      customerProfile = '/customer/profile';
  static const collectorJobs = '/collector/jobs',
      collectorActive = '/collector/active',
      collectorEarnings = '/collector/earnings',
      collectorProfile = '/collector/profile',
      devGallery = '/dev/gallery';
  static String materialDetail(String id) => '$catalog/$id';
  static String pickupDetail(String id) => '$pickups/$id';
  static String receipt(String id) => '${pickupDetail(id)}/receipt';
  static String collectorJobDetail(String id) => '$collectorJobs/$id';
  static String collectorWeigh(String id) => '$collectorActive/$id';
}

extension ProfileHomeRoute on Profile {
  String get homeRoute => switch (accountStatus) {
        AccountStatus.pending => AppRoutes.pending,
        AccountStatus.suspended => AppRoutes.suspended,
        AccountStatus.active => role == UserRole.collector
            ? AppRoutes.collectorJobs
            : AppRoutes.customerHome,
      };
}

/// Pure routing gate so the redirect matrix is unit-testable.
///
/// Returns the location to redirect to, or `null` to stay on [path].
String? routeRedirect({
  required bool isLoading,
  required Profile? profile,
  required String path,
}) {
  final onAuthPage = path == AppRoutes.login || path == AppRoutes.signup;

  if (isLoading) return null;
  if (profile == null) return onAuthPage ? null : AppRoutes.login;
  if (onAuthPage) return profile.homeRoute;
  if (profile.accountStatus == AccountStatus.pending) {
    return path == AppRoutes.pending ? null : AppRoutes.pending;
  }
  if (profile.accountStatus == AccountStatus.suspended) {
    return path == AppRoutes.suspended ? null : AppRoutes.suspended;
  }
  if (path == AppRoutes.pending || path == AppRoutes.suspended) {
    return profile.homeRoute;
  }

  final wantsCollector = path.startsWith('/collector');
  final wantsCustomer = path.startsWith('/customer');
  if (profile.role == UserRole.customer && wantsCollector) {
    return AppRoutes.customerHome;
  }
  if (profile.role == UserRole.collector && wantsCustomer) {
    return AppRoutes.collectorJobs;
  }
  return null;
}
