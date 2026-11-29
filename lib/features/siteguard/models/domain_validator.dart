/// Pure-Dart domain validation, normalization, and blocklist matching.
/// Mirrors `DomainMatcher.kt` on the Android native side.
class DomainValidator {
  DomainValidator._();

  static final RegExp _labelRegex =
      RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
  static final RegExp _tldRegex = RegExp(r'^[a-z]{2,24}$');

  /// Normalizes a URL or host string into a bare lowercase hostname:
  /// strips scheme, userinfo, path/query/fragment, port, trailing dot, and `www.`.
  /// Returns `null` if the input is not a valid hostname.
  static String? normalizeHost(String raw) {
    var value = raw.trim().toLowerCase();
    if (value.isEmpty ||
        value.contains(' ') ||
        value.contains('\n') ||
        value.contains('\t')) {
      return null;
    }

    final schemeIdx = value.indexOf('://');
    if (schemeIdx >= 0) {
      final scheme = value.substring(0, schemeIdx);
      if (scheme != 'http' && scheme != 'https') {
        return null;
      }
      value = value.substring(schemeIdx + 3);
    } else if (value.startsWith('about:') ||
        value.startsWith('opera:') ||
        value.startsWith('chrome:') ||
        value.startsWith('javascript:')) {
      return null;
    }

    final cutIdx = value.indexOf(RegExp(r'[/?#]'));
    if (cutIdx >= 0) {
      value = value.substring(0, cutIdx);
    }

    final atIdx = value.lastIndexOf('@');
    if (atIdx >= 0) {
      value = value.substring(atIdx + 1);
    }

    final colonIdx = value.lastIndexOf(':');
    if (colonIdx >= 0) {
      final portPart = value.substring(colonIdx + 1);
      if (portPart.isNotEmpty && RegExp(r'^\d+$').hasMatch(portPart)) {
        value = value.substring(0, colonIdx);
      } else {
        return null;
      }
    }

    while (value.endsWith('.')) {
      value = value.substring(0, value.length - 1);
    }

    if (value.startsWith('www.')) {
      value = value.substring(4);
    }

    if (!_isValidHostname(value)) return null;
    return value;
  }

  /// Normalizes a user-entered blocklist rule, preserving an optional `*.` wildcard prefix.
  /// Rejects inputs that contain a scheme (`http://`) or path (`/foo`) when strict mode is enabled.
  static String? normalizeRule(String raw, {bool strictNoSchemeOrPath = false}) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) return null;

    if (strictNoSchemeOrPath) {
      if (trimmed.contains('://') ||
          trimmed.contains('/') ||
          trimmed.contains('?') ||
          trimmed.contains('#')) {
        return null;
      }
    }

    final isWildcard = trimmed.startsWith('*.');
    final base = isWildcard ? trimmed.substring(2) : trimmed;
    final host = normalizeHost(base);
    if (host == null) return null;
    return isWildcard ? '*.$host' : host;
  }

  /// Returns a human-readable validation error for the blocklist input field,
  /// or `null` if the domain is valid.
  static String? validateUserInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Enter a domain (e.g. example.com or *.reddit.com)';
    if (trimmed.contains('://')) {
      return 'Enter only the domain without http:// or https://';
    }
    if (trimmed.contains('/') || trimmed.contains('?') || trimmed.contains('#')) {
      return 'Enter only the domain without paths or query strings';
    }
    if (trimmed.contains(' ')) {
      return 'Domain cannot contain spaces';
    }
    final normalized = normalizeRule(trimmed, strictNoSchemeOrPath: true);
    if (normalized == null) {
      return 'Invalid domain format (example: reddit.com or *.example.com)';
    }
    return null;
  }

  /// Returns the matched normalized rule domain if [rawUrlOrHost] is blocked, else `null`.
  static String? findBlockedMatch(String rawUrlOrHost, Iterable<String> blocklist) {
    final host = normalizeHost(rawUrlOrHost);
    if (host == null) return null;

    for (final rawRule in blocklist) {
      final normalizedRule = normalizeRule(rawRule);
      if (normalizedRule == null) continue;
      final target = normalizedRule.startsWith('*.')
          ? normalizedRule.substring(2)
          : normalizedRule;
      if (host == target || host.endsWith('.$target')) {
        return target;
      }
    }
    return null;
  }

  static bool isBlocked(String rawUrlOrHost, Iterable<String> blocklist) {
    return findBlockedMatch(rawUrlOrHost, blocklist) != null;
  }

  /// Parses bulk newline/comma-separated text into valid normalized rules.
  static List<String> parseBulkText(String rawText) {
    final tokens = rawText.split(RegExp(r'[\r\n,;]+'));
    final result = <String>{};
    for (final token in tokens) {
      final cleaned = token.trim();
      if (cleaned.isEmpty || cleaned.startsWith('#')) continue;
      final normalized = normalizeRule(cleaned);
      if (normalized != null) {
        result.add(normalized);
      }
    }
    final sorted = result.toList()..sort();
    return sorted;
  }

  static bool _isValidHostname(String host) {
    if (host.isEmpty || host.length > 253) return false;
    final labels = host.split('.');
    if (labels.length < 2) return false;
    if (!_tldRegex.hasMatch(labels.last)) return false;
    return labels.every(
      (label) =>
          label.isNotEmpty &&
          label.length <= 63 &&
          _labelRegex.hasMatch(label),
    );
  }
}
