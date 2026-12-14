/// Routes that refuse client-scoped (`vrfk_`) API keys.
///
/// Each entry is `"<METHOD> <path template>"`, with `{...}` matching a single
/// path segment. Every other v8 partner route this SDK can build accepts
/// Bearer keys (when the key is granted the route). Requests to these routes
/// with a `vrfk_` key fail before they are sent.
const bearerRefusedRoutes = [
  // Client keys, TLS certificate and OCR counts settings.
  'GET /api/v8/partner/client-keys',
  'POST /api/v8/partner/client-keys',
  'POST /api/v8/partner/client-keys/reset',
  'DELETE /api/v8/partner/client-keys/{id}',
  'GET /api/v8/partner/settings/tls-certificate',
  'POST /api/v8/partner/settings/tls-certificate',
  'DELETE /api/v8/partner/settings/tls-certificate/{certificate_id}',
  'GET /api/v8/partner/ocr-counts',
  // Internal SNS callbacks.
  'POST /api/v8/partner/any-documents/sns-process',
  'POST /api/v8/partner/bank-statements-set/sns-process',
  'POST /api/v8/partner/bank-statements-set/sns-split',
  'POST /api/v8/partner/bank-statements/sns-process',
  'POST /api/v8/partner/checks/sns-process',
  'POST /api/v8/partner/parse-set/sns-process',
  'POST /api/v8/partner/parse-set/sns-split',
  'POST /api/v8/partner/parse/sns-process',
  'POST /api/v8/partner/split/sns-split',
  // Only POST parse/mcp accepts Bearer keys.
  'GET /api/v8/partner/parse/mcp',
  // The global tags resource is only served on v7.
  'GET /api/v8/partner/tags',
  'DELETE /api/v8/partner/tags/{tag_id}',
];

/// Returns the entry of [bearerRefusedRoutes] that [method] and [path] match,
/// or `null` if a `vrfk_` key may call it.
///
/// [method] is an HTTP method such as `GET`; [path] is the full request path
/// such as `/api/v8/partner/ocr-counts`. Empty segments (leading, trailing or
/// doubled slashes) are ignored.
String? bearerRefusedRoute(String method, String path) {
  final segments = _segments(path);
  for (final route in bearerRefusedRoutes) {
    final space = route.indexOf(' ');
    if (route.substring(0, space) != method.toUpperCase()) continue;
    final template = _segments(route.substring(space + 1));
    if (template.length != segments.length) continue;
    var matches = true;
    for (var i = 0; i < template.length; i++) {
      final part = template[i];
      final isParam = part.startsWith('{') && part.endsWith('}');
      if (!isParam && part != segments[i]) {
        matches = false;
        break;
      }
    }
    if (matches) return route;
  }
  return null;
}

List<String> _segments(String path) =>
    path.split('/').where((segment) => segment.isNotEmpty).toList();
