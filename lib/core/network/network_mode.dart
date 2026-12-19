import '../constants/app_strings.dart';

/// Controls how the app handles network requests during sync.
///
/// [auto] checks real device connectivity.
/// [online], [offline], and [flaky] let reviewers simulate field conditions
/// without toggling OS airplane mode.
enum NetworkMode {
  auto(AppStrings.networkAuto, AppStrings.networkAutoDesc),
  online(AppStrings.networkOnline, AppStrings.networkOnlineDesc),
  offline(AppStrings.networkOffline, AppStrings.networkOfflineDesc),
  flaky(AppStrings.networkFlaky, AppStrings.networkFlakyDesc);

  const NetworkMode(this.label, this.description);

  final String label;
  final String description;
}
