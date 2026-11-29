import 'safe_json.dart';

/// Shared URL normalizer & fallback resolver for Velora S3 (`storage.velora.co.id`)
/// and backend `/storage/` image URLs.
class VeloraImageUrlResolver {
  const VeloraImageUrlResolver._();

  static final RegExp _veloraStorageRegex = RegExp(
    r'^https?://(?:www\.)?velora\.co\.id/storage/(.+)$',
  );
  static final RegExp _s3StorageRegex = RegExp(
    r'^https?://storage\.velora\.co\.id/(.+)$',
  );

  /// Menormalisasi dan memvalidasi URL gambar dari backend/S3.
  /// Mengabaikan URL placeholder seperti `ui-avatars.com` agar komponen UI menampilkan
  /// ikon fallback hanya jika gambar benar-benar tidak ada.
  static String? resolve(String? raw) {
    if (raw == null) return null;
    var trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed == '-' ||
        trimmed.toLowerCase() == 'null' ||
        trimmed.toLowerCase() == 'undefined' ||
        trimmed.startsWith('/tmp/')) {
      return null;
    }

    final lower = trimmed.toLowerCase();
    if (lower.contains('ui-avatars.com') ||
        lower.contains('ui-avatars') ||
        lower.contains('placeholder') ||
        lower.contains('dummyimage') ||
        lower.contains('dicebear') ||
        lower.contains('default-avatar') ||
        lower.contains('no-image') ||
        lower.contains('no_image') ||
        lower.contains('default_drug')) {
      return null;
    }

    trimmed = trimmed.replaceAll('storage.veloratest.web.id', 'storage.velora.co.id');

    if (trimmed.startsWith('//')) {
      trimmed = 'https:$trimmed';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final storageMatch = _veloraStorageRegex.firstMatch(trimmed);
      if (storageMatch != null && storageMatch.group(1) != null) {
        return 'https://storage.velora.co.id/${storageMatch.group(1)!}';
      }
      return trimmed;
    }

    var cleanKey = trimmed.stripLeadingSlashes();
    if (cleanKey.startsWith('storage/')) {
      cleanKey = cleanKey.substring('storage/'.length);
    }
    return 'https://storage.velora.co.id/$cleanKey';
  }

  /// URL cadangan ke `/storage/` lokal apabila file tidak ditemukan di S3 `storage.velora.co.id`.
  static String? resolveFallback(String? primaryUrl) {
    if (primaryUrl == null || primaryUrl.isEmpty) return null;
    final s3Match = _s3StorageRegex.firstMatch(primaryUrl);
    if (s3Match != null && s3Match.group(1) != null) {
      return 'https://velora.co.id/storage/${s3Match.group(1)!}';
    }
    return null;
  }
}
