import 'package:http_cache_drift_store/http_cache_drift_store.dart';
import 'package:path_provider/path_provider.dart';

late String _directoryPath;
String get directoryPath => _directoryPath;

late DriftCacheStore _cacheStore;
DriftCacheStore get cacheStore => _cacheStore;

Future setupAppCache() async {
  await getApplicationDocumentsDirectory()
      .then((value) => _directoryPath = value.path);
  _cacheStore = DriftCacheStore(databasePath: _directoryPath);
}
