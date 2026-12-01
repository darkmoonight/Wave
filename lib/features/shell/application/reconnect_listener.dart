import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/features/online/application/online_notifiers.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Shows connectivity toasts and refreshes network-backed providers when the
/// device comes back online.
final reconnectListenerProvider = Provider<void>((ref) {
  ref.listen(isOnlineProvider, (prev, next) {
    final online = next.asData?.value;
    final wasOnline = prev?.asData?.value;
    if (online == null || wasOnline == null || online == wasOnline) return;
    if (!online) {
      showSnackBar('noInternet'.tr, isError: true);
      return;
    }
    showSnackBar('backOnline'.tr);
    invalidateNetworkProviders(ref);
  });
});

/// Invalidates every network-backed provider so they refetch after reconnect.
void invalidateNetworkProviders(Ref ref) {
  ref.invalidate(radioTopProvider);
  ref.invalidate(radioNearbyProvider);
  ref.invalidate(radioCountriesProvider);
  ref.invalidate(radioLanguagesProvider);
  ref.invalidate(radioTagsProvider);
  ref.invalidate(radioByCountryProvider);
  ref.invalidate(radioByLanguageProvider);
  ref.invalidate(radioByTagProvider);
  ref.invalidate(onlineGenreTrendingProvider);
  ref.invalidate(onlineAlbumProvider);
  ref.invalidate(onlineAlbumTracksProvider);
  final providerId = ref.read(activeOnlineProviderIdProvider);
  if (providerId != null) {
    ref.invalidate(onlineTrendingProvider(providerId));
    ref.invalidate(onlineAlbumsProvider(providerId));
  }
}
