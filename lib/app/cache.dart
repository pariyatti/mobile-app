import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:patta/app/global.dart';

class CacheManager {
  static CustomCacheOptions defaultCache(
          {bool refresh = false, Duration maxAge = _maxAge}) =>
      CustomCacheOptions(refresh: refresh, maxAge: maxAge);

  static void clearCache() async {
    await cacheStore.clean();
  }
}

const Duration _maxAge = Duration(minutes: 2);

// Serve the cached response for any HTTP error except 401 and 403, as
// dio_cache_interceptor 3's `hitCacheOnErrorExcept: [401, 403]` did.
const List<int> _hitCacheOnErrorCodes = [
  400, 402, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416,
  417, 418, 421, 422, 423, 424, 425, 426, 428, 429, 431, 451,
  500, 501, 502, 503, 504, 505, 506, 507, 508, 510, 511,
];

class CustomCacheOptions extends CacheOptions {
  CustomCacheOptions({
    required this.refresh,
    this.maxAge = _maxAge,
    List<int> hitCacheOnErrorCodes = _hitCacheOnErrorCodes,
    bool hitCacheOnNetworkFailure = true,
    CacheKeyBuilder keyBuilder = CacheOptions.defaultCacheKeyBuilder,
    Duration maxStale = const Duration(days: 7),
    CachePriority priority = CachePriority.normal,
    bool allowPostMethod = false,
    CachePolicy cachePolicy = CachePolicy.request,
  }) : super(
            store: cacheStore,
            policy: refresh ? CachePolicy.refresh : cachePolicy,
            hitCacheOnErrorCodes: hitCacheOnErrorCodes,
            hitCacheOnNetworkFailure: hitCacheOnNetworkFailure,
            keyBuilder: keyBuilder,
            maxStale: maxStale,
            allowPostMethod: allowPostMethod,
            priority: priority);
  final Duration maxAge;
  final bool refresh;
}
