import 'dart:convert';

import 'package:dio/dio.dart';

import 'venue_api_fixtures.dart';

/// API answers for the player screens: long names, big numbers and every
/// booking and match status, or no data at all with [isEmpty].
class PlayerApiFixtures {
  const PlayerApiFixtures({
    this.isEmpty = false,
    this.bookingStatus = 5,
    this.squadStatus = 'in_progress',
  });

  final bool isEmpty;

  /// Status of the booking the details screen opens.
  final int bookingStatus;

  /// How far the squad promo of every team got.
  final String squadStatus;

  static const _longVenue = 'ملاعب نادي الشرقية الرياضي الاجتماعي الكبرى';
  static const _longPlayer = 'عبد الرحمن محمد عبد اللطيف الشرقاوي';
  static const _longTeam = 'فريق نجوم مدينة نصر الرياضي';

  /// Paths no fixture answered, to spot a missing one.
  static final Set<String> missing = {};

  List<T> _some<T>(List<T> items) => isEmpty ? const [] : items;

  static DateTime get _now => DateTime.now().toUtc();

  static String _at(int hours) => DateTime.utc(
    _now.year,
    _now.month,
    _now.day,
    _now.hour,
  ).add(Duration(hours: hours)).toIso8601String();

  Map<String, Object?> _card(int i) => {
    'venueId': 'v$i',
    'name': i.isEven ? _longVenue : 'ملعب النجوم',
    'slug': 'v$i',
    'city': 'القاهرة',
    'area': i.isEven ? 'التجمع الخامس' : 'مدينة نصر',
    'latitude': 30.05,
    'longitude': 31.33,
    'distanceKm': 2.4 + i,
    'fromHourlyPrice': 350.0 + i * 1000,
    'pitchTypes': ['5v5', '7v7'],
    'surfaces': ['ArtificialTurf'],
    'facilities': ['Parking', 'Showers', 'Cafe', 'NightLighting'],
    'favoritesCount': 1280,
    'nextAvailableStartUtc': _at(3),
    'isFavorite': i.isOdd,
    'ratingAverage': i == 3 ? null : 4.7,
    'ratingCount': i == 3 ? 0 : 1240,
    if (i == 1)
      'offer': {
        'name': 'خصم نهاية الأسبوع على كل الملاعب',
        'type': 'percentage',
        'value': 25,
        'endsOn': _at(72).substring(0, 10),
        'hasConditions': true,
        'fromHourlyPriceAfter': 260,
      },
  };

  Map<String, Object?> _bookingRow(int i, int status) => {
    'id': 'b$i',
    'reference': 'MLB-4F7K${i}Q',
    'venueId': 'v1',
    'pitchId': 'p1',
    'startUtc': _at(20 + i * 24),
    'endUtc': _at(21 + i * 24),
    'totalPrice': 1250.0,
    'depositAmount': 400.0,
    'currency': 'EGP',
    'status': status,
    'holdExpiresAtUtc': status == 2 ? _at(2) : null,
    'allowedActions': {
      'canUploadProof': status == 2,
      'canCancel': status < 6,
      'canReview': status == 9,
      'cancellationDeadlineUtc': _at(10),
    },
    'createdAtUtc': _at(-5),
    'venueName': i.isEven ? _longVenue : 'ملعب النجوم',
    'pitchName': 'ملعب ٢ المغطى بجوار البوابة',
  };

  Map<String, Object?> _page(List<Object?> items) => {
    'items': _some(items),
    'totalCount': isEmpty ? 0 : items.length,
    'page': 1,
    'pageSize': 20,
    'hasMore': false,
  };

  Map<String, Object?> _match(int i) => {
    'id': 'm$i',
    'homeTeamId': 't1',
    'homeTeamName': _longTeam,
    'awayTeamId': 't2',
    'awayTeamName': i.isEven ? 'فريق صقور التجمع الخامس' : 'الصقور',
    'venueName': _longVenue,
    'scheduledStartUtc': _at(i == 0 ? 30 : -30 * i),
    'scheduledEndUtc': _at((i == 0 ? 30 : -30 * i) + 2),
    'durationMinutes': 90,
    'status': i < 2 ? 'Scheduled' : 'Completed',
    'outcome': i < 2 ? 'None' : 'HomeWin',
    'homeScore': i < 2 ? null : 12,
    'awayScore': i < 2 ? null : 10,
    'resultStatus': i < 2 ? 'None' : 'Confirmed',
    'notes': 'نتقابل قبل الماتش بنص ساعة عند البوابة الرئيسية.',
    'isExternalVenue': false,
  };

  Map<String, Object?> _challenge(int i) => {
    'id': 'c$i',
    'challengerTeamId': i.isEven ? 't2' : 't1',
    'challengerTeamName': i.isEven ? 'فريق صقور التجمع الخامس' : _longTeam,
    'challengedTeamId': i.isEven ? 't1' : 't2',
    'challengedTeamName': i.isEven ? _longTeam : 'فريق صقور التجمع الخامس',
    'proposedDateUtc': _at(48 + i * 24),
    'proposedDurationMinutes': 90,
    'proposedVenueName': _longVenue,
    'notes': 'ماتش ودّي، والخسران يدفع حق الملعب.',
    'status': i % 6 + 1,
    'currentTurnTeamId': 't1',
    'isMyTurn': i < 2,
    'createdAtUtc': _at(-4),
    if (i == 3) 'declinedReason': 'عندنا ماتش تاني في نفس الميعاد',
  };

  Map<String, Object?> _teamRow(int i) => {
    'id': i == 0 ? 't1' : 't${i + 1}',
    'name': i.isEven ? _longTeam : 'الصقور',
    'description': 'فريق هواة بنلعب كل جمعة',
    'city': 'مدينة نصر',
    'governorate': 'القاهرة',
    'captainId': 'u1',
    'memberCount': 14,
    'rating': 1540,
    'matchesPlayed': 128,
    'isRecruiting': true,
    'isOpenForChallenges': i.isEven,
    'canBeChallenged': i.isEven,
    'myRole': i == 0 ? 1 : 3,
  };

  Map<String, Object?> teamProfile({bool isMine = true}) => {
    ..._teamRow(isMine ? 0 : 1),
    'id': isMine ? 't1' : 't2',
    'name': _longTeam,
    'isPublic': true,
    'canBeChallenged': !isMine,
    'isCallerMember': isMine,
    'callerRole': isMine ? 1 : null,
    'inviteCode': isMine ? 'ABC234' : null,
    'inviteCodeExpiresAtUtc': _at(72),
    'stats': {
      'matchesPlayed': isEmpty ? 0 : 128,
      'wins': isEmpty ? 0 : 80,
      'draws': isEmpty ? 0 : 20,
      'losses': isEmpty ? 0 : 28,
      'goalsFor': 412,
      'goalsAgainst': 218,
      'goalDifference': 194,
      'winPercentage': 62.5,
      'rating': 1540,
      'rank': 4,
    },
    'roster': [
      for (var i = 0; i < (isEmpty ? 1 : 8); i++)
        {
          'id': 'tm$i',
          'playerId': i == 0 ? 'u1' : 'u$i-x',
          'role': i == 0 ? 1 : (i == 1 ? 2 : 3),
          'jerseyNumber': i + 1,
          'joinedAtUtc': _at(-900),
          'playerName': i.isEven ? _longPlayer : 'كريم سامي',
        },
    ],
    'recentMatches': _some([
      for (var i = 2; i < 5; i++) {..._match(i), ..._summary(i)},
    ]),
    'upcomingMatches': _some([
      {..._match(0), ..._summary(0)},
    ]),
  };

  Map<String, Object?> _summary(int i) => {
    'matchId': 'm$i',
    'scheduledAtUtc': _at(i == 0 ? 30 : -30 * i),
  };

  static final Map<String, Object?> _policy = {
    'depositType': 'Percentage',
    'depositValue': 30,
    'proofSubmissionWindowMinutes': 60,
    'cancellationDeadlineHours': 24,
    'refundEligibility': 'PartialRefund',
    'refundPercentage': 50,
    'noShowRule': 'ForfeitDeposit',
    'lateArrivalGraceMinutes': 15,
    'allowReschedule': true,
    'rescheduleDeadlineHours': 12,
    'terms': 'ممنوع التدخين جوه الملعب، ولازم جزمة ترتان.',
  };

  static const Map<String, Object?> _surface = {
    'code': 'ArtificialTurf',
    'nameAr': 'نجيل صناعي',
    'nameEn': 'Artificial turf',
  };

  Map<String, Object?> _message(int i) => {
    'id': 'msg$i',
    'roomId': 'r1',
    'senderUserId': i.isEven ? 'u2' : 'u1',
    'senderName': i.isEven ? _longPlayer : 'أنا',
    'isMine': i.isOdd,
    'body': switch (i % 4) {
      0 => 'يا رجالة الماتش بكرة الساعة ٨، حد هيتأخر؟',
      1 => 'أنا جاي 👍',
      2 =>
        'محتاجين حارس مرمى بدل كريم عشان عنده إصابة، ولو حد يعرف حارس كويس يكلمني النهارده ضروري.',
      _ => 'تمام',
    },
    'createdAtUtc': _at(-i),
    'isDeleted': i == 5,
    'reactions': i == 2
        ? [
            {'reaction': '👍', 'count': 3, 'reactedByMe': true},
            {'reaction': '🔥', 'count': 12, 'reactedByMe': false},
          ]
        : <Object>[],
  };

  Map<String, Object?> _internalGame(int i) => {
    'id': 'g$i',
    'teamId': 't1',
    'title': i.isEven ? 'تقسيمة الخميس الأسبوعية للفريق كله' : 'تقسيمة',
    'location': i.isEven ? _longVenue : null,
    'startsAtUtc': _at(30 - i * 40),
    'responseDeadlineUtc': _at(26 - i * 40),
    'durationMinutes': 90,
    'playersPerSide': 5,
    'status': i + 1,
    'version': 1,
    'cancellationReason': i == 2 ? 'الجو مش مناسب' : null,
    'canManage': true,
    'canRespond': i == 0,
    'canFinalize': i == 0,
    'participants': [
      for (var j = 0; j < 12; j++)
        {
          'playerId': 'u$j',
          'playerName': j.isEven ? _longPlayer : 'منى',
          'isMe': j == 0,
          'attendance': j < 9 ? 1 : (j == 9 ? 2 : null),
          'side': j < 8 ? j % 2 + 1 : null,
          'positionIndex': j < 8 ? j ~/ 2 : null,
        },
    ],
  };

  Map<String, Object?> _ticket(int i) => {
    'id': 's$i',
    'number': 'SUP-10$i',
    'category': 'Booking',
    'priority': 'High',
    'status': ['Open', 'InProgress', 'WaitingOnRequester', 'Resolved'][i % 4],
    'subject': 'العربون اتخصم مرتين من محفظة فودافون كاش',
    'createdAtUtc': _at(-60),
    'lastActivityAtUtc': _at(-2 - i),
  };

  Object? _get(String p, Map<String, dynamic> query) {
    if (p.endsWith('/squad-promo/status')) return _squadPromo();
    if (p.endsWith('/internal-games')) {
      return {
        'items': _some([for (var i = 0; i < 3; i++) _internalGame(i)]),
        'totalCount': isEmpty ? 0 : 3,
        'page': 1,
        'pageSize': 20,
      };
    }
    if (p.startsWith('/api/v1/internal-games/')) return _internalGame(0);
    if (p == '/api/v1/support/tickets') {
      return {
        'items': _some([for (var i = 0; i < 4; i++) _ticket(i)]),
        'page': 1,
        'pageSize': 20,
        'total': isEmpty ? 0 : 4,
      };
    }
    if (p.startsWith('/api/v1/support/tickets/')) {
      return {
        'ticket': _ticket(0),
        'messages': [
          for (var i = 0; i < 4; i++)
            {
              'id': 'sm$i',
              'authorKind': i.isEven ? 'Requester' : 'Agent',
              'body': i.isEven
                  ? 'حوّلت العربون واتخصم مرتين، ممكن حد يراجع العملية؟'
                  : 'أهلاً بيك، بنراجع العملية وهنرد عليك خلال ٢٤ ساعة.',
              'isInternal': false,
              'createdAtUtc': _at(-10 + i),
            },
        ],
      };
    }
    if (p == '/api/v1/home') {
      Map<String, Object?> section(int from) => {
        'status': isEmpty ? 'empty' : 'ok',
        'items': _some([for (var i = from; i < from + 4; i++) _card(i)]),
      };
      return {
        'nearby': section(0),
        'popularNearYou': section(1),
        'recentlyViewed': section(2),
        'generatedAtUtc': _at(0),
      };
    }
    if (p == '/api/v1/venues/explore') {
      return {
        ..._page([for (var i = 0; i < 5; i++) _card(i)]),
        'suggestions': isEmpty
            ? [
                {'code': 'any_date', 'matchCount': 12},
                {'code': 'any_budget', 'matchCount': 4},
              ]
            : <Object>[],
      };
    }
    if (p == '/api/v1/venues/featured') {
      return _some([
        {'label': 'إعلان', 'title': _longVenue, 'venue': _card(1)},
      ]);
    }
    if (p == '/api/v1/venues/map') {
      return {
        'pins': _some([for (var i = 0; i < 3; i++) _card(i)]),
        'totalCount': isEmpty ? 0 : 3,
        'truncated': false,
      };
    }
    if (p == '/api/v1/venues/areas') return <Object>[];
    if (p == '/api/v1/me/favorites') {
      return _some([for (var i = 0; i < 4; i++) _card(i)]);
    }
    if (p == '/api/v1/me/recently-viewed') {
      return _some([for (var i = 0; i < 4; i++) _card(i)]);
    }
    if (p.endsWith('/reviews')) {
      return {
        'summary': {
          'average': isEmpty ? null : 4.7,
          'count': isEmpty ? 0 : 1240,
        },
        ..._page([
          for (var i = 0; i < 4; i++)
            {
              'rating': 5 - i,
              'playerName': i.isEven ? _longPlayer : 'كريم سامي',
              'comment': i == 1
                  ? null
                  : 'الملعب نضيف والإضاءة ممتازة، بس الركنة صعبة شوية يوم الجمعة.',
            },
        ]),
      };
    }
    if (p.endsWith('/availability')) {
      List<Object?> slots(double price) => _some([
        for (var i = 0; i < 12; i++)
          {
            'startUtc': _at(4 + i),
            'endUtc': _at(5 + i),
            'startLocal': '${((12 + i) % 24).toString().padLeft(2, '0')}:00',
            'endLocal': '${((13 + i) % 24).toString().padLeft(2, '0')}:00',
            'state': i % 5 == 4 ? 2 : 0,
            'price': price + i * 50,
          },
      ]);
      return {
        'venueId': 'v1',
        'businessDate': query['date'] ?? _at(0).substring(0, 10),
        'currency': 'EGP',
        'pitches': [
          for (final (id, name) in [
            ('p1', 'الملعب الرئيسي'),
            ('p2', 'ملعب ٢ المغطى بجوار البوابة'),
          ])
            {
              'pitchId': id,
              'name': name,
              'slotMinutes': 60,
              'incrementMinutes': 60,
              'slots': slots(id == 'p1' ? 350 : 1100),
            },
        ],
        'generatedAtUtc': _at(0),
      };
    }
    if (RegExp(r'^/api/v1/venues/[^/]+/pitches$').hasMatch(p)) {
      return [
        for (final (id, name) in [
          ('p1', 'الملعب الرئيسي'),
          ('p2', 'ملعب ٢ المغطى بجوار البوابة'),
        ])
          {
            'pitchId': id,
            'name': name,
            'pitchType': '5v5',
            'playersPerTeam': 5,
            'surface': _surface,
            'lengthMeters': 40,
            'widthMeters': 20,
            'baseHourlyPrice': 350,
          },
      ];
    }
    if (RegExp(r'^/api/v1/venues/[^/]+$').hasMatch(p)) {
      return {
        ..._card(0),
        'venueId': 'v1',
        'description': isEmpty
            ? null
            : 'أكبر مجمع ملاعب في مدينة نصر، فيه تلات ملاعب نجيل صناعي وكافيتريا وغرف تغيير ملابس مكيفة وجراج كبير.',
        'address': '١٢ شارع عباس العقاد بجوار مسجد النور المحمدي',
        'photos': <Object>[],
        'facilities': _some([
          for (final (c, ar) in [
            ('Parking', 'جراج'),
            ('ChangingRooms', 'غرف تغيير ملابس'),
            ('Showers', 'دش'),
            ('Cafe', 'كافيتريا'),
          ])
            {'code': c, 'nameAr': ar, 'nameEn': c},
        ]),
        'openingHours': [
          for (var d = 0; d < 7; d++)
            {
              'day': d,
              'closed': d == 1,
              'windows': d == 1
                  ? <Object>[]
                  : [
                      {'open': '09:00', 'close': '02:00'},
                    ],
            },
        ],
        'depositPolicy': _policy,
        'pitchCount': 2,
      };
    }
    if (p == '/api/v1/me/bookings') {
      return _page([
        for (final (i, status) in [2, 3, 5, 9, 8, 7, 6, 10].indexed)
          _bookingRow(i, status),
      ]);
    }
    if (p.endsWith('/cancel/preview')) {
      return {
        'canCancel': !isEmpty,
        'cancellationDeadlineUtc': _at(10),
        'refundPercentage': 50,
        'estimatedRefundAmount': 200.0,
        'currency': 'EGP',
        'policySummary': 'لو لغيت قبل الميعاد بـ ٢٤ ساعة هترجعلك نص العربون.',
      };
    }
    if (p.endsWith('/payment-methods')) {
      return [
        {
          'id': 'pm1',
          'methodType': 'InstaPay',
          'recipientName': 'شركة ملعبك للخدمات الرياضية',
          'accountDetails': 'malabak.deposits@instapay',
          'instructions': 'اكتب رقم الحجز في ملاحظات التحويل.',
        },
        {
          'id': 'pm2',
          'methodType': 'VodafoneCash',
          'recipientName': 'ملعبك',
          'accountDetails': '01012345678',
        },
      ];
    }
    if (p.startsWith('/api/v1/me/bookings/')) {
      return {
        ..._bookingRow(0, bookingStatus),
        'notes': null,
        'cancellationPolicySummary':
            'لو لغيت قبل الميعاد بـ ٢٤ ساعة هترجعلك نص العربون.',
        'venue': {
          'name': _longVenue,
          'address': '١٢ شارع عباس العقاد بجوار مسجد النور المحمدي',
          'latitude': 30.05,
          'longitude': 31.33,
        },
        'proofs': [
          {
            'id': 'pr1',
            'originalFileName': 'receipt-december-2026-final-copy.jpg',
            'contentType': 'image/jpeg',
            'fileSizeBytes': 248000,
            'isApproved': bookingStatus == 6 ? false : null,
            'rejectionReason': bookingStatus == 6
                ? 'المبلغ المحوّل أقل من قيمة العربون'
                : null,
            'uploadedAtUtc': _at(-3),
          },
        ],
        'statusHistory': [
          {'status': 2, 'changedBy': 'Player', 'changedAtUtc': _at(-5)},
          {
            'status': bookingStatus,
            'changedBy': 'Venue',
            'changedAtUtc': _at(-2),
          },
        ],
      };
    }
    if (p == '/api/v1/me/teams') {
      return _some([for (var i = 0; i < 2; i++) _teamRow(i)]);
    }
    if (p == '/api/v1/teams') {
      return _page([for (var i = 2; i < 6; i++) _teamRow(i)]);
    }
    if (p == '/api/v1/teams/leaderboard') {
      return _page([
        for (var i = 0; i < 8; i++)
          {
            ..._teamRow(i),
            'teamId': i == 3 ? 't1' : 't${i + 1}',
            'rank': i + 1,
            'wins': 80,
            'draws': 20,
            'losses': 28,
            'points': 1260,
            'goalDifference': 194,
            'winPercentage': 62.5,
          },
      ]);
    }
    if (p.startsWith('/api/v1/teams/invitations/')) {
      return {
        'teamId': 't2',
        'name': _longTeam,
        'city': 'مدينة نصر',
        'governorate': 'القاهرة',
        'memberCount': 14,
        'maxMembers': 25,
        'expiresAtUtc': _at(72),
        'isAlreadyMember': false,
      };
    }
    if (p.endsWith('/join-requests')) {
      return _some([
        for (var i = 0; i < 2; i++)
          {
            'id': 'jr$i',
            'teamId': 't1',
            'playerId': 'pj$i',
            'message': 'بلعب حارس مرمى ونفسي أنضم للفريق',
            'status': 1,
            'createdAtUtc': _at(-9),
            'playerName': i == 0 ? _longPlayer : 'منى',
          },
      ]);
    }
    if (p.endsWith('/chat/messages') || p.endsWith('/global/messages')) {
      return {
        'items': _some([for (var i = 0; i < 9; i++) _message(i)]),
      };
    }
    if (p == '/api/v1/chat/unread-summary') {
      return {'totalUnread': isEmpty ? 0 : 128, 'rooms': <Object>[]};
    }
    if (p.endsWith('/mute')) return {'isMuted': false};
    if (RegExp(r'^/api/v1/teams/[^/]+/challenges$').hasMatch(p)) {
      return _some([for (var i = 0; i < 6; i++) _challenge(i)]);
    }
    if (p == '/api/v1/matches/challenges') {
      return _page([for (var i = 0; i < 6; i++) _challenge(i)]);
    }
    if (RegExp(r'^/api/v1/teams/[^/]+(/profile)?$').hasMatch(p)) {
      return teamProfile(isMine: p.contains('/t1'));
    }
    if (p == '/api/v1/matches/upcoming') return _page([_match(0), _match(1)]);
    if (p == '/api/v1/matches/history') {
      return _page([for (var i = 2; i < 5; i++) _match(i)]);
    }
    if (p == '/api/v1/matches/external-venues/suggestions') return <Object>[];
    if (p.startsWith('/api/v1/matches/challenges/')) return _challenge(0);
    if (p.startsWith('/api/v1/matches/')) {
      return _match(int.tryParse(p.split('/').last.substring(1)) ?? 0);
    }
    if (p.startsWith('/api/v1/players/')) {
      return {
        'userId': 'u2',
        'fullName': _longPlayer,
        'city': 'القاهرة',
        'positions': isEmpty ? <Object>[] : ['Goalkeeper', 'Defender'],
        'skillLevel': isEmpty ? null : 'Intermediate',
        'stats': {'matchesPlayed': 128, 'teamsCount': 3},
      };
    }
    if (p == '/api/v1/me/sessions') {
      return [
        for (var i = 0; i < 3; i++)
          {
            'sessionId': 's$i',
            'deviceName': i == 0 ? 'Samsung Galaxy S23 Ultra 5G' : null,
            'ipAddress': '102.44.12.$i',
            'userAgent': 'Mal3abk/1.0 (Android 15)',
            'createdAtUtc': _at(-200),
            'lastActivityAtUtc': _at(-i),
            'isCurrent': i == 0,
          },
      ];
    }
    if (p == '/api/v1/me/consents') {
      return {'current': <Object>[], 'history': <Object>[]};
    }
    if (p == '/api/v1/me/review-prompts') {
      return {
        'items': _some([
          {
            'bookingId': 'b3',
            'venueId': 'v1',
            'venueName': _longVenue,
            'playedAtUtc': _at(-20),
          },
        ]),
        'playedCount': 4,
      };
    }
    if (p == '/api/v1/me') {
      return {
        'userId': 'u1',
        'fullName': _longPlayer,
        'phoneNumber': '+201012345678',
        'email': isEmpty ? null : 'abdelrahman.elsharqawy@example.com',
        'city': 'Cairo',
        'area': 'NasrCity',
        'positions': isEmpty ? <Object>[] : ['Goalkeeper', 'Forward'],
        'skillLevel': isEmpty ? null : 'Advanced',
        'language': 'ar',
        'onboardingComplete': true,
      };
    }
    return null;
  }

  ResponseBody respond(RequestOptions options) {
    final body = options.method == 'GET'
        ? _get(options.path, options.queryParameters)
        : _post(options.path, options.data);
    if (body != null) {
      return ResponseBody.fromString(
        jsonEncode(body),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    // Notifications, preferences and reference data are the same for owners.
    final shared = VenueApiFixtures(isEmpty: isEmpty).respond(options);
    if (shared.statusCode == 404) missing.add(options.path);
    return shared;
  }

  Map<String, Object?> _squadPromo() => {
    'status': squadStatus,
    'reasonCode': squadStatus,
    'featureEnabled': squadStatus != 'feature_disabled',
    'isQualified': squadStatus == 'available' || squadStatus == 'consumed',
    'canRedeem': squadStatus == 'available',
    'activeTeamMembers': squadStatus == 'in_progress' ? 3 : 12,
    'requiredTeamMembers': 5,
    'attributedActiveMembers': squadStatus == 'in_progress' ? 2 : 4,
    'requiredAttributedMembers': 4,
    'discountPercent': 15,
  };

  Object? _post(String p, Object? data) {
    if (p.endsWith('/squad-promo/invite')) {
      return {'inviteId': 'i1', 'code': '0123456789ABCDEF0123456789ABCDEF'};
    }
    final usesSquadPromo = data is Map && data['squadPromoTeamId'] != null;
    if (p == '/api/v1/bookings/quote') {
      return {
        'quoteToken': 'q',
        'expiresAtUtc': _at(1),
        'currency': 'EGP',
        'subtotal': 1250.0,
        'discount': 150.0,
        'fees': 0,
        if (usesSquadPromo) ...{
          'squadPromoDiscount': 37.5,
          'squadPromoTeamId': 't1',
        },
        'total': usesSquadPromo ? 1062.5 : 1100.0,
        'deposit': 400.0,
        'remainingBalance': usesSquadPromo ? 662.5 : 700.0,
        'subjectToConfirmation': true,
        'confirmationNote': 'الحجز بيتأكد بعد مراجعة إيصال العربون.',
        'policySummary': [
          'لو لغيت قبل الميعاد بـ ٢٤ ساعة هترجعلك نص العربون.',
          'لو اتأخرت أكتر من ١٥ دقيقة الملعب ممكن يلغي الحجز.',
        ],
        'onlineDepositAmount': 400.0,
        'venuePayAmount': usesSquadPromo ? 662.5 : 700.0,
      };
    }
    return null;
  }

  static Map<String, dynamic> createdBooking() => {
    'bookingId': 'b1',
    'bookingReference': 'MLB-4F7K1Q',
    'venueId': 'v1',
    'pitchId': 'p1',
    'startUtc': _at(20),
    'endUtc': _at(21),
    'totalPrice': 1250.0,
    'depositAmount': 400.0,
    'currency': 'EGP',
    'status': 2,
    'holdExpiresAtUtc': _at(1),
    'pitchName': 'ملعب ٢ المغطى بجوار البوابة',
    'venueName': _longVenue,
    'onlineDepositAmount': 400.0,
    'venuePayAmount': 850.0,
  };

  Map<String, Object?> matchToScore() => {
    ..._match(1),
    'id': 'm1',
    'bookingId': 'b1',
    'scheduledStartUtc': DateTime.now()
        .toUtc()
        .subtract(const Duration(hours: 3))
        .toIso8601String(),
    'scheduledEndUtc': DateTime.now()
        .toUtc()
        .subtract(const Duration(hours: 2))
        .toIso8601String(),
  };
  Map<String, Object?> get myTeam => _teamRow(0);
  Map<String, Object?> chatMessage() => _message(2);
}
