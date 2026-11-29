import 'package:flutter_test/flutter_test.dart';
import 'package:fdserver/features/siteguard/models/domain_validator.dart';

void main() {
  group('DomainValidator.normalizeHost', () {
    test('normalizes uppercase, scheme, www, port, path, and trailing dot', () {
      expect(
        DomainValidator.normalizeHost('HTTPS://WWW.Example.COM:8443/feed?a=1#top'),
        'example.com',
      );
      expect(
        DomainValidator.normalizeHost('http://sub.domain.org./path'),
        'sub.domain.org',
      );
      expect(
        DomainValidator.normalizeHost('www.reddit.com'),
        'reddit.com',
      );
    });

    test('rejects invalid hosts, internal schemes, and search queries', () {
      expect(DomainValidator.normalizeHost(''), isNull);
      expect(DomainValidator.normalizeHost('opera://settings'), isNull);
      expect(DomainValidator.normalizeHost('about:blank'), isNull);
      expect(DomainValidator.normalizeHost('how to cook pasta'), isNull);
      expect(DomainValidator.normalizeHost('localhost'), isNull);
    });
  });

  group('DomainValidator.normalizeRule & validateUserInput', () {
    test('supports plain domains and wildcard prefixes', () {
      expect(
        DomainValidator.normalizeRule('*.Reddit.com', strictNoSchemeOrPath: true),
        '*.reddit.com',
      );
      expect(
        DomainValidator.validateUserInput('*.reddit.com'),
        isNull,
      );
      expect(
        DomainValidator.validateUserInput('youtube.com'),
        isNull,
      );
    });

    test('rejects schemes and paths in strict user input', () {
      expect(
        DomainValidator.validateUserInput('https://reddit.com'),
        isNotNull,
      );
      expect(
        DomainValidator.validateUserInput('reddit.com/r/all'),
        isNotNull,
      );
    });
  });

  group('DomainValidator.isBlocked', () {
    const blocklist = ['reddit.com', '*.example.com', 'm.tiktok.com'];

    test('matches exact domains and subdomains', () {
      expect(DomainValidator.isBlocked('reddit.com', blocklist), isTrue);
      expect(DomainValidator.isBlocked('https://www.reddit.com/r/flutter', blocklist), isTrue);
      expect(DomainValidator.isBlocked('old.reddit.com', blocklist), isTrue);
      expect(DomainValidator.isBlocked('a.b.example.com', blocklist), isTrue);
      expect(DomainValidator.isBlocked('example.com', blocklist), isTrue);
    });

    test('does not false-positive on suffix lookalike domains', () {
      expect(DomainValidator.isBlocked('notreddit.com', blocklist), isFalse);
      expect(DomainValidator.isBlocked('myexample.com', blocklist), isFalse);
      expect(DomainValidator.isBlocked('tiktok.com', blocklist), isFalse);
      expect(DomainValidator.isBlocked('m.tiktok.com', blocklist), isTrue);
    });

    test('parseBulkText parses newline/comma lists and ignores comments', () {
      final parsed = DomainValidator.parseBulkText('''
        # Social distractions
        reddit.com, *.X.com
        https://www.youtube.com/shorts
        invalid query
      ''');
      expect(parsed, ['*.x.com', 'reddit.com', 'youtube.com']);
    });
  });
}
