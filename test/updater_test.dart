import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

const _base = 'https://github.com/$updateRepo/releases/download/v2.2.0';

Map<String, dynamic> _release({
  String tag = 'v2.2.0',
  bool prerelease = false,
  List<Map<String, dynamic>>? assets,
}) => {
  'tag_name': tag,
  'name': 'Моя опора $tag',
  'body': '- New things',
  'draft': false,
  'prerelease': prerelease,
  'html_url': 'https://github.com/$updateRepo/releases/tag/$tag',
  'assets':
      assets ??
      [
        {
          'name': 'moya-opora-$tag-android-arm64-v8a.apk',
          'browser_download_url':
              '$_base/moya-opora-$tag-android-arm64-v8a.apk',
          'size': 100,
          'digest': 'sha256:ABCDEF',
        },
        {
          'name': 'moya-opora-$tag-android-universal.apk',
          'browser_download_url':
              '$_base/moya-opora-$tag-android-universal.apk',
          'size': 300,
        },
        {
          'name': 'moya-opora-$tag-windows-x64.zip',
          'browser_download_url': '$_base/moya-opora-$tag-windows-x64.zip',
          'size': 50,
        },
        {
          'name': 'evil.apk',
          'browser_download_url': 'https://example.com/evil.apk',
          'size': 1,
        },
      ],
};

void main() {
  group('compareVersions', () {
    test('orders numerically, not as text', () {
      expect(compareVersions('2.10.0', '2.9.9'), greaterThan(0));
      expect(compareVersions('v2.1.0', '2.1.0'), 0);
      expect(compareVersions('2.1', '2.1.0'), 0);
      expect(compareVersions('2.0.9', '2.1.0'), lessThan(0));
      expect(compareVersions('3.0.0-beta', '2.9.0'), greaterThan(0));
    });
  });

  group('parseRelease', () {
    test('keeps only APKs from this repository and reads the digest', () {
      final u = parseRelease(_release())!;
      expect(u.version, '2.2.0');
      expect(u.apks.map((a) => a.name), [
        'moya-opora-v2.2.0-android-arm64-v8a.apk',
        'moya-opora-v2.2.0-android-universal.apk',
      ]);
      expect(u.apks.first.sha256, 'abcdef');
      expect(u.apks.last.sha256, isNull);
      expect(u.page, endsWith('/releases/tag/v2.2.0'));
    });

    test('ignores prereleases and malformed bodies', () {
      expect(parseRelease(_release(prerelease: true)), isNull);
      expect(parseRelease({'tag_name': 'nightly'}), isNull);
      expect(parseRelease('oops'), isNull);
    });

    test('round-trips through JSON storage', () {
      final u = parseRelease(_release())!;
      final back = UpdateInfo.fromJson(u.toJson());
      expect(back.version, u.version);
      expect(back.apks.first.sha256, 'abcdef');
      expect(back.apks.last.url, u.apks.last.url);
    });
  });

  group('pickApk', () {
    final apks = parseRelease(_release())!.apks;
    test('prefers the device ABI', () {
      expect(pickApk(apks, ['arm64-v8a', 'armeabi-v7a'])!.size, 100);
    });
    test('falls back to the universal build', () {
      expect(pickApk(apks, ['x86_64'])!.size, 300);
      expect(pickApk(apks, const [])!.size, 300);
    });
    test('version-less copies do not change the choice', () {
      final both = parseRelease(
        _release(
          assets: [
            for (final abi in ['arm64-v8a', 'universal'])
              for (final tag in ['', 'v2.2.0-'])
                {
                  'name': 'moya-opora-${tag}android-$abi.apk',
                  'browser_download_url':
                      '$_base/moya-opora-${tag}android-$abi.apk',
                  'size': abi == 'universal' ? 300 : 100,
                },
          ],
        ),
      )!.apks;
      expect(pickApk(both, ['arm64-v8a'])!.size, 100);
      expect(pickApk(both, ['x86_64'])!.size, 300);
    });
    test('returns null without APKs', () {
      expect(pickApk(const [], ['arm64-v8a']), isNull);
    });
  });
}
