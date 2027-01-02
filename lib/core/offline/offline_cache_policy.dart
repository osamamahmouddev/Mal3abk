/// Which API answers may be saved and shown offline.
///
/// Only GET calls whose data is fine to show a little old, with the offline
/// banner saying so. Left out on purpose, so they always need the server:
/// - free slots and prices (`/venues/{id}/availability`, `/bookings/quote`),
///   since booking from an old copy could sell the same hour twice;
/// - payment, deposit and receipt calls, cancel previews;
/// - sign-in, step-up, sessions, consents, data export and onboarding.
class OfflineCachePolicy {
  const OfflineCachePolicy._();

  static const String _id = '[^/]+';

  static final List<RegExp> _paths = [
    // Player app
    '/api/v1/home',
    '/api/v1/venues/explore',
    '/api/v1/venues/map',
    '/api/v1/venues/areas',
    '/api/v1/venues/featured',
    '/api/v1/venues/$_id',
    '/api/v1/venues/$_id/pitches',
    '/api/v1/reference/$_id',
    '/api/v1/me',
    '/api/v1/me/bookings',
    '/api/v1/me/bookings/$_id',
    '/api/v1/me/favorites',
    '/api/v1/me/recently-viewed',
    '/api/v1/me/notifications',
    '/api/v1/me/notifications/unread-count',
    '/api/v1/me/teams',
    '/api/v1/me/permissions',
    '/api/v1/players/$_id',
    '/api/v1/teams',
    '/api/v1/teams/leaderboard',
    '/api/v1/teams/$_id',
    '/api/v1/teams/$_id/profile',
    '/api/v1/matches/upcoming',
    '/api/v1/matches/history',
    '/api/v1/matches/challenges',
    '/api/v1/matches/challenges/$_id',
    '/api/v1/matches/$_id',
    // Venue dashboard (read only; every change still needs the server)
    '/api/v1/venue-manager/venues',
    '/api/v1/venue-manager/venues/$_id',
    '/api/v1/venue-manager/venues/$_id/dashboard',
    '/api/v1/venue-manager/venues/$_id/bookings',
    '/api/v1/venue-manager/venues/$_id/bookings/$_id',
    '/api/v1/venue-manager/venues/$_id/calendar',
    '/api/v1/venue-manager/venues/$_id/pitches',
    '/api/v1/venue-manager/venues/$_id/customers',
    '/api/v1/venue-manager/venues/$_id/customers/$_id',
    '/api/v1/venue-manager/venues/$_id/payouts',
  ].map((path) => RegExp('^$path\$')).toList();

  static bool allows(String method, String path) {
    if (method.toUpperCase() != 'GET') return false;
    final clean = path.endsWith('/') && path.length > 1
        ? path.substring(0, path.length - 1)
        : path;
    return _paths.any((pattern) => pattern.hasMatch(clean));
  }
}
