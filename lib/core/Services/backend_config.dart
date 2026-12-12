/// One switch for where the app reads its data from.
///
/// The old Laravel API (elbyazin.com) is kept behind [useFirestore] so the app
/// can go back to a real server later without a rewrite: set this to false and
/// every screen talks to [legacyBaseUrl] again.
class Backend {
  const Backend._();

  /// When true (the default), every read and write goes through Firestore.
  static const bool useFirestore = true;

  /// The old server, kept for the day there is a real API again.
  static const String legacyBaseUrl = 'https://elbyazin.com/api/';
}
