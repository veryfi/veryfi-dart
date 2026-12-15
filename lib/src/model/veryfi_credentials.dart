/// Credentials used to authenticate the SDK user.
/// This credentials can be found in https://hub.veryfi.com
///
/// Client-scoped API keys (recommended) start with `vrfk_` and don't need a
/// [username]. Legacy API keys need both [username] and [apiKey].
class VeryfiCredentials {
  /// Prefix of client-scoped API keys, sent as `Authorization: Bearer <key>`.
  static const bearerKeyPrefix = 'vrfk_';

  final String clientId;
  final String clientSecret;
  final String? username;
  final String apiKey;

  /// Throws an [ArgumentError] if [apiKey] is a legacy key and [username] is
  /// `null`.
  VeryfiCredentials(
      this.clientId, this.clientSecret, this.username, this.apiKey) {
    if (!isClientScopedKey && username == null) {
      throw ArgumentError.notNull('username');
    }
  }

  /// Whether [apiKey] is a client-scoped key (starts with `vrfk_`).
  bool get isClientScopedKey => apiKey.startsWith(bearerKeyPrefix);

  /// Value of the `Authorization` header for these credentials.
  ///
  /// `Bearer <apiKey>` for client-scoped keys, otherwise
  /// `apikey <username>:<apiKey>`.
  String get authorizationHeader =>
      isClientScopedKey ? 'Bearer $apiKey' : 'apikey $username:$apiKey';
}
