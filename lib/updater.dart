part of 'main.dart';

/// GitHub repository whose latest (non-prerelease) release is the update
/// source. Only `releases/latest` is read; nothing about the user is sent.
const updateRepo = 'mikethefirst0/vda_app';
const updateApi = 'https://api.github.com/repos/$updateRepo/releases/latest';

/// Hours between automatic checks.
const updateEveryHours = 24;

/// Key of the update card on the Today tab (also used by tests).
const updateCardKey = Key('update-card');

const _updateChannel = MethodChannel('opora/update');

/// One downloadable APK of a release.
class UpdateAsset {
  const UpdateAsset(this.name, this.url, this.size, this.sha256);
  final String name, url;
  final int size;

  /// Lower-case hex SHA-256 from the GitHub `digest` field, if published.
  final String? sha256;

  Map<String, dynamic> toJson() => {
    'name': name,
    'url': url,
    'size': size,
    'sha256': sha256,
  };
  static UpdateAsset fromJson(Map m) => UpdateAsset(
    '${m['name']}',
    '${m['url']}',
    (m['size'] as num?)?.toInt() ?? 0,
    m['sha256'] as String?,
  );
}

/// The latest published release.
class UpdateInfo {
  const UpdateInfo(this.version, this.title, this.notes, this.page, this.apks);
  final String version, title, notes, page;
  final List<UpdateAsset> apks;

  Map<String, dynamic> toJson() => {
    'version': version,
    'title': title,
    'notes': notes,
    'page': page,
    'apks': [for (final a in apks) a.toJson()],
  };
  static UpdateInfo fromJson(Map m) => UpdateInfo(
    '${m['version']}',
    '${m['title']}',
    '${m['notes']}',
    '${m['page']}',
    [for (final a in (m['apks'] as List? ?? const [])) UpdateAsset.fromJson(a)],
  );
}

/// Numeric parts of `v2.10.1-beta` → [2, 10, 1]. Missing parts are zero.
List<int> versionParts(String s) {
  final core = s
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split(RegExp('[-+ ]'))
      .first;
  return [for (final p in core.split('.')) int.tryParse(p) ?? 0];
}

/// Negative when [a] is older than [b], zero when equal, positive when newer.
int compareVersions(String a, String b) {
  final x = versionParts(a), y = versionParts(b);
  for (var i = 0; i < math.max(x.length, y.length); i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) {
      return d;
    }
  }
  return 0;
}

/// Parses the GitHub `releases/latest` JSON. Returns null for drafts,
/// prereleases or a malformed body.
UpdateInfo? parseRelease(Object? json) {
  if (json is! Map || json['draft'] == true || json['prerelease'] == true) {
    return null;
  }
  final tag = json['tag_name'];
  if (tag is! String || versionParts(tag).every((p) => p == 0)) {
    return null;
  }
  final apks = <UpdateAsset>[];
  for (final a in (json['assets'] as List? ?? const [])) {
    if (a is! Map) {
      continue;
    }
    final name = '${a['name']}', url = a['browser_download_url'];
    if (!name.toLowerCase().endsWith('.apk') ||
        url is! String ||
        !url.startsWith('https://github.com/$updateRepo/releases/download/')) {
      continue;
    }
    final digest = a['digest'];
    apks.add(
      UpdateAsset(
        name,
        url,
        (a['size'] as num?)?.toInt() ?? 0,
        digest is String && digest.startsWith('sha256:')
            ? digest.substring(7).toLowerCase()
            : null,
      ),
    );
  }
  final page = json['html_url'];
  return UpdateInfo(
    tag.replaceFirst(RegExp(r'^[vV]'), ''),
    '${json['name'] ?? tag}',
    '${json['body'] ?? ''}',
    page is String && page.startsWith('https://github.com/')
        ? page
        : 'https://github.com/$updateRepo/releases/latest',
    apks,
  );
}

/// The APK that matches the device: the first supported ABI wins, then the
/// universal build, then any APK.
UpdateAsset? pickApk(List<UpdateAsset> apks, List<String> abis) {
  for (final abi in abis) {
    for (final a in apks) {
      if (a.name.contains('-$abi.apk')) {
        return a;
      }
    }
  }
  for (final a in apks) {
    if (a.name.contains('universal')) {
      return a;
    }
  }
  return apks.isEmpty ? null : apks.first;
}

/// Latest release newer than this app, or null.
UpdateInfo? pendingUpdate() {
  final raw = v.get('_upd_latest');
  if (raw is! Map) {
    return null;
  }
  final info = UpdateInfo.fromJson(raw);
  return compareVersions(info.version, appVersion) > 0 ? info : null;
}

bool updateAutoCheck() => v.get('_upd_auto') != false;

/// Whether the Today tab should show the update card.
bool updateCardDue() {
  final u = pendingUpdate();
  return u != null && v.get('_upd_skip') != u.version;
}

bool _checking = false;

/// Reads the latest release from GitHub and remembers it. Returns the newer
/// release, null when the app is up to date; throws on network errors.
Future<UpdateInfo?> checkForUpdate() async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..userAgent = 'vda-app/$appVersion';
  try {
    final req = await client.getUrl(Uri.parse(updateApi));
    req.headers.set('Accept', 'application/vnd.github+json');
    final res = await req.close().timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw HttpException('status ${res.statusCode}');
    }
    final bytes = BytesBuilder();
    await for (final chunk in res.timeout(const Duration(seconds: 10))) {
      bytes.add(chunk);
      if (bytes.length > 2000000) {
        throw const FormatException();
      }
    }
    final info = parseRelease(jsonDecode(utf8.decode(bytes.takeBytes())));
    pref('_upd_checked', DateTime.now().microsecondsSinceEpoch);
    pref('_upd_latest', info?.toJson());
    return pendingUpdate();
  } finally {
    client.close(force: true);
  }
}

/// Background check at most once per [updateEveryHours]; silent on errors.
Future<void> autoCheckUpdate([DateTime? now]) async {
  final last = v.get('_upd_checked');
  final t = now ?? DateTime.now();
  if (_checking ||
      !updateAutoCheck() ||
      (last is int &&
          t.difference(DateTime.fromMicrosecondsSinceEpoch(last)).inHours <
              updateEveryHours)) {
    return;
  }
  _checking = true;
  try {
    await checkForUpdate();
  } catch (_) {
  } finally {
    _checking = false;
  }
}

/// Download progress of the running update, 0..1; null when idle.
final updateProgress = ValueNotifier<double?>(null);

Future<List<String>> _abis() async {
  try {
    final r = await _updateChannel.invokeListMethod<String>('abis');
    return r ?? const [];
  } catch (_) {
    return const [];
  }
}

/// Downloads the matching APK, checks its size and SHA-256, and hands it to
/// the Android package installer. Other platforms open the release page.
Future<void> installUpdate(UpdateInfo u) async {
  if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
    await launchUrl(Uri.parse(u.page), mode: LaunchMode.externalApplication);
    return;
  }
  if (updateProgress.value != null) {
    return;
  }
  final apk = pickApk(u.apks, await _abis());
  if (apk == null) {
    say(L.updateNoApk);
    await launchUrl(Uri.parse(u.page), mode: LaunchMode.externalApplication);
    return;
  }
  if (await _updateChannel.invokeMethod<bool>('canInstall') != true) {
    say(L.updateAllowInstall);
    await _updateChannel.invokeMethod('allowInstall');
    return;
  }
  updateProgress.value = 0;
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10)
    ..userAgent = 'vda-app/$appVersion';
  File? file;
  try {
    final dir = Directory('${(await getTemporaryDirectory()).path}/updates');
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    dir.createSync(recursive: true);
    file = File('${dir.path}/update.apk');
    final req = await client.getUrl(Uri.parse(apk.url));
    final res = await req.close().timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw HttpException('status ${res.statusCode}');
    }
    final total = apk.size > 0 ? apk.size : res.contentLength;
    final sink = file.openWrite();
    Digest? digest;
    final hash = sha256.startChunkedConversion(
      ChunkedConversionSink<Digest>.withCallback((d) => digest = d.single),
    );
    var got = 0;
    try {
      await for (final c in res.timeout(const Duration(seconds: 30))) {
        got += c.length;
        if (got > 400 * 1024 * 1024 || (apk.size > 0 && got > apk.size)) {
          throw const FormatException('too large');
        }
        sink.add(c);
        hash.add(c);
        if (total > 0) {
          updateProgress.value = got / total;
        }
      }
    } finally {
      await sink.close();
      hash.close();
    }
    if (apk.size > 0 && got != apk.size) {
      throw const FormatException('size');
    }
    if (apk.sha256 != null) {
      if ('$digest' != apk.sha256) {
        throw const FormatException('digest');
      }
    }
    await _updateChannel.invokeMethod('install', file.path);
  } catch (e) {
    try {
      file?.deleteSync();
    } catch (_) {}
    say(
      e is FormatException && e.message == 'digest'
          ? L.updateBadFile
          : L.updateDownloadFailed,
    );
  } finally {
    client.close(force: true);
    updateProgress.value = null;
  }
}

/// Status from the Android installer (failures only reach the user).
void listenUpdateStatus() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return;
  }
  _updateChannel.setMethodCallHandler((call) async {
    if (call.method != 'status') {
      return;
    }
    final a = call.arguments as Map? ?? const {};
    switch (a['code']) {
      case 'conflict':
        say(L.updateConflict);
      case 'aborted':
        say(L.updateAborted);
      case 'failed':
        say(L.updateInstallFailed('${a['message'] ?? ''}'.trim()));
    }
  });
}

/// Settings → «Обновления».
void updatesPage() {
  String? note;
  var busy = false;
  page(
    () => L.updateTitle,
    () => StatefulBuilder(
      builder: (c, set) {
        final u = pendingUpdate();
        final last = v.get('_upd_checked');
        return list([
          Card(
            child: ListTile(
              leading: Icon(
                u == null ? Icons.verified_outlined : Icons.system_update,
              ),
              title: Text(
                u == null
                    ? L.updateUpToDate(appVersion)
                    : L.updateAvailable(u.version),
              ),
              subtitle: Text(
                last is int
                    ? L.updateLastChecked(stamp(last))
                    : L.updateNeverChecked,
              ),
            ),
          ),
          if (note != null)
            Padding(padding: const EdgeInsets.all(8), child: Text(note!)),
          ValueListenableBuilder<double?>(
            valueListenable: updateProgress,
            builder: (_, p, _) => p == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        LinearProgressIndicator(value: p == 0 ? null : p),
                        const SizedBox(height: 6),
                        Text(L.updateDownloading((p * 100).round())),
                      ],
                    ),
                  ),
          ),
          if (u != null) ...[
            FilledButton.icon(
              onPressed: () => installUpdate(u),
              icon: const Icon(Icons.download),
              label: Text(L.updateInstall(u.version)),
            ),
            if (u.notes.trim().isNotEmpty) ...[
              head(L.updateWhatsNew),
              SelectableText(u.notes.trim()),
            ],
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(u.page),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(L.updateOpenPage),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () async {
                    set(() => busy = true);
                    try {
                      final r = await checkForUpdate();
                      note = r == null ? L.updateNoneFound : null;
                    } catch (_) {
                      note = L.updateCheckFailed;
                    }
                    if (c.mounted) {
                      set(() => busy = false);
                    }
                  },
            icon: const Icon(Icons.refresh),
            label: Text(busy ? L.updateChecking : L.updateCheckNow),
          ),
          SwitchListTile(
            title: Text(L.updateAutoTitle),
            subtitle: Text(L.updateAutoSub),
            value: updateAutoCheck(),
            onChanged: (x) => set(() => pref('_upd_auto', x)),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(L.updateHelp, style: const TextStyle(fontSize: 13)),
          ),
        ]);
      },
    ),
  );
}

/// Today tab card shown while a newer release is waiting.
class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final u = pendingUpdate();
    if (u == null) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Card(
      key: updateCardKey,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.system_update, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L.updateAvailable(u.version),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        L.updateCardText(appVersion),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () => pref('_upd_skip', u.version),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(L.updateLater),
                ),
                FilledButton.tonalIcon(
                  onPressed: updatesPage,
                  icon: const Icon(Icons.download),
                  label: Text(L.updateAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
