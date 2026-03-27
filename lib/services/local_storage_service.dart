class LocalStorageService {
  String getTheme() {
    return 'light';
  }

  Future<void> setTheme(String mode) async {}

  Future<void> clearCache() async {}

  Future<void> cacheUid(String uid) async {}
}