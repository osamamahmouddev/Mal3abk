import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/venue_shell/data/models/my_permissions_model.dart';

/// Realistic Arabic answers for every endpoint the venue owner app reads, with
/// the long names and large amounts that usually break a layout.
class VenueApiFixtures {
  const VenueApiFixtures({
    this.isEmpty = false,
    this.approvalStatus = 'Approved',
  });

  /// A venue with no bookings, customers, rules or staff yet.
  final bool isEmpty;
  final String approvalStatus;

  static const String _longName = 'عبد الرحمن محمد عبد اللطيف الشرقاوي';

  static String _day(int offset) {
    final d = CairoTime.today().add(Duration(days: offset));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static String _at(int dayOffset, int hourUtc) =>
      '${_day(dayOffset)}T${hourUtc.toString().padLeft(2, '0')}:00:00Z';

  Map<String, Object?> pitch(String id, String name, {bool active = true}) => {
    'id': id,
    'venueId': 'v1',
    'name': name,
    'turfType': 'ArtificialTurf',
    'surfaceDisplayName': 'Artificial turf',
    'surfaceArabicDisplayName': 'نجيل صناعي',
    'capacity': 5,
    'format': '5v5',
    'isActive': active,
    'lengthMeters': 40,
    'widthMeters': 20,
    'photos': <String>[],
  };

  Map<String, Object?> get venue => {
    'id': 'v1',
    'name': 'ملاعب نادي الشرقية الرياضي الاجتماعي',
    'address': '١٢ شارع عباس العقاد، بجوار مسجد النور المحمدي',
    'city': 'Cairo',
    'area': 'NasrCity',
    'phoneNumber': '+201012345678',
    'approvalStatus': approvalStatus,
    'isApproved': approvalStatus == 'Approved',
    'isPublished': approvalStatus == 'Approved',
    'description': 'ملاعب نجيل صناعي بإضاءة ليلية وغرف تغيير وجراج كبير.',
    'latitude': 30.0561,
    'longitude': 31.3301,
    'facilities': ['Parking', 'ChangingRooms'],
    'photos': <String>[],
    'pitches': pitches,
    'pricingModel': 'Commission',
    'commissionType': 'PerHourFixed',
    'commissionRate': 30,
  };

  List<Object> get pitches => [
    pitch('p1', 'الملعب الرئيسي'),
    pitch('p2', 'ملعب ٢ المغطى بجوار البوابة'),
    pitch('p3', 'ملعب التدريب', active: false),
  ];

  Map<String, Object?> _booking(int i) => {
    'id': 'b$i',
    'bookingId': 'b$i',
    'reference': 'MLB-4F7K${i}Q',
    'pitchId': i.isEven ? 'p1' : 'p2',
    'startUtc': _at(i ~/ 3, 14 + i % 6),
    'endUtc': _at(i ~/ 3, 15 + i % 6),
    'status': const [5, 3, 2, 9, 8, 10, 4, 7][i % 8],
    'totalPrice': 1250.5 + i * 100,
    'depositAmount': 400,
    'currency': 'EGP',
    'customerName': i.isEven ? _longName : 'كريم سامي',
    'customerPhone': '+2010123456${i.toString().padLeft(2, '0')}',
    'createdAtUtc': _at(-1, 10),
    'isManual': i % 3 == 0,
    'depositState': const ['Approved', 'UnderReview', 'None'][i % 3],
    'deadlineUtc': _at(0, 22),
  };

  Map<String, Object?> _customer(int i) => {
    'customerKey': 'c$i',
    'name': i.isEven ? _longName : 'كريم سامي',
    'phone': '+2010123456${i.toString().padLeft(2, '0')}',
    'isRegisteredPlayer': i.isOdd,
    'totalBookings': 128 - i,
    'completed': 110,
    'upcoming': 3,
    'cancelled': 12,
    'noShows': 3,
    'totalSpent': 158250.75,
    'firstBookingUtc': _at(-300, 18),
    'lastBookingUtc': _at(-2, 18),
  };

  Map<String, Object?> _rule(
    int i,
    String kind,
    String adjustment,
    Map<String, Object?> more,
  ) => {
    'id': 'r$i',
    'kind': kind,
    'adjustment': adjustment,
    'name': 'قاعدة سعر $i لساعات الذروة المسائية',
    'currency': 'EGP',
    'isActive': i != 2,
    ...more,
  };

  Object? _get(String p) {
    List<T> some<T>(List<T> values) => isEmpty ? <T>[] : values;

    if (p == '/api/v1/venue-manager/venues') return [venue];
    if (p == '/api/v1/venue-manager/venues/v1') return venue;
    if (p == '/api/v1/me/permissions') {
      return {
        'roles': ['VenueOwner'],
        'permissions': <String>[],
        'venues': [
          {
            'venueId': 'v1',
            'accessLevel': 'Owner',
            'permissions': [
              VenuePermissions.venueView,
              VenuePermissions.venueEdit,
              VenuePermissions.venuePublish,
              VenuePermissions.pitchesManage,
              VenuePermissions.schedulesManage,
              VenuePermissions.blockedSlotsManage,
              VenuePermissions.policiesManage,
              VenuePermissions.paymentMethodsManage,
              VenuePermissions.bookingsView,
              VenuePermissions.bookingsApprove,
              VenuePermissions.proofsReview,
              VenuePermissions.customersView,
              VenuePermissions.reportsView,
              VenuePermissions.staffManage,
            ],
          },
        ],
      };
    }
    if (p.endsWith('/dashboard')) {
      List<Object> week(int shift) => [
        for (var i = 0; i < 7; i++)
          {
            'date': _day(i - 6 - shift),
            'openMinutes': 960,
            'bookedMinutes': isEmpty ? 0 : 120 * i,
            'percent': isEmpty ? 0 : 12.5 * i,
          },
      ];
      Map<String, Object?> revenue(int k) => {
        'currency': 'EGP',
        'confirmedValue': 12500.5 * k,
        'depositsCollected': 4300 * k,
        'dueAtVenue': 8200.5 * k,
        'depositsPendingReview': 900 * k,
        'expectedValue': 15000 * k,
      };
      return {
        'businessDate': _day(0),
        'today': isEmpty
            ? <String, Object>{}
            : {
                'todayBookings': 18,
                'confirmed': 11,
                'pendingDeposit': 3,
                'pendingProofReview': 2,
                'cancelled': 1,
                'noShows': 1,
              },
        'todayRevenue': revenue(isEmpty ? 0 : 1),
        'monthRevenue': revenue(isEmpty ? 0 : 22),
        'todayOccupancy': {
          'date': _day(0),
          'openMinutes': 960,
          'bookedMinutes': isEmpty ? 0 : 640,
          'percent': isEmpty ? 0 : 66.7,
        },
        'occupancyThisWeek': week(0),
        'occupancyLastWeek': week(7),
        'revenueTrend': [
          for (var i = 0; i < 14; i++)
            {
              'date': _day(i - 13),
              'confirmedValue': isEmpty ? 0 : 1000 + (i * 733) % 4000,
              'depositsCollected': isEmpty ? 0 : 300 + (i * 311) % 1200,
            },
        ],
        'timeline': some([for (var i = 0; i < 4; i++) _booking(i)]),
        'upcoming': some([for (var i = 0; i < 5; i++) _booking(i)]),
        'proofsAwaitingReview': some([_booking(1), _booking(6)]),
        'recentActivity': some([
          for (var i = 0; i < 4; i++)
            {
              'bookingId': 'b$i',
              'reference': 'MLB-4F7K${i}Q',
              'fromStatus': 2,
              'toStatus': const [5, 3, 8, 9][i],
              'changedAtUtc': _at(0, 6 + i),
              'reason': i == 2 ? 'اللاعب طلب الإلغاء بسبب ظروف طارئة' : null,
            },
        ]),
      };
    }
    if (p.endsWith('/approval')) {
      return {
        'venueId': 'v1',
        'approvalStatus': approvalStatus,
        'isPublished': approvalStatus == 'Approved',
        'isSearchable': approvalStatus == 'Approved',
        'history': [
          if (approvalStatus == 'NeedsInfo')
            {
              'action': 'InfoRequested',
              'createdAtUtc': _at(-1, 10),
              'message': 'من فضلك ارفع صور أوضح للملعب وصورة من السجل التجاري.',
            },
        ],
      };
    }
    if (p.endsWith('/bookings')) {
      return {
        'items': some([for (var i = 0; i < 9; i++) _booking(i)]),
        'totalCount': isEmpty ? 0 : 9,
        'page': 1,
        'pageSize': 20,
      };
    }
    if (p.contains('/bookings/b')) {
      return {
        ..._booking(p.endsWith('b1') ? 1 : 0),
        'venueId': 'v1',
        'playerId': 'u1',
        'pitchName': 'ملعب ٢ المغطى بجوار البوابة',
        'holdExpiresAtUtc': _at(0, 22),
        'notes': 'العميل محتاج كورتين وصديريات، وهيوصل بدري ربع ساعة.',
        'platformCommission': 30,
        'venueNetAmount': 1220.5,
        'venuePayAmount': 820.5,
        'proofs': <Object>[],
        'statusHistory': [
          {'status': 2, 'changedAtUtc': _at(-1, 10)},
          {
            'status': 5,
            'changedAtUtc': _at(-1, 11),
            'reason': 'تم استلام العربون كاش',
          },
        ],
      };
    }
    if (p.endsWith('/calendar')) {
      const statuses = [
        'Confirmed',
        'PendingDeposit',
        'ProofSubmitted',
        'Blocked',
        'Completed',
      ];
      return some([
        for (var i = 0; i < 10; i++)
          {
            'id': 's$i',
            'pitchId': i.isEven ? 'p1' : 'p2',
            'startUtc': _at(i ~/ 5, 13 + i % 5),
            'endUtc': _at(i ~/ 5, 14 + i % 5),
            'status': statuses[i % 5],
            'customerName': i.isEven ? _longName : 'كريم',
            'bookingReference': 'MLB-4F7K${i}Q',
            'isManual': i % 3 == 0,
            'reason': i % 5 == 3 ? 'صيانة النجيل والإضاءة' : null,
            'customerPhone': '+201012345678',
            'depositAmount': 400,
          },
      ]);
    }
    if (p.endsWith('/schedules')) {
      return [
        for (var d = 0; d < 7; d++)
          {
            'id': 'h$d',
            'dayOfWeek': d,
            'openTime': '09:00:00',
            'closeTime': d == 5 ? '02:00:00' : '23:00:00',
            'slotDurationMinutes': 60,
            'isActive': d != 1,
            'isOvernight': d == 5,
          },
      ];
    }
    if (p.endsWith('/special-schedules')) {
      return {
        'exceptions': some([
          {
            'id': 'e1',
            'startDate': _day(3),
            'endDate': _day(5),
            'kind': 'Closure',
            'reason': 'صيانة شاملة للنجيل الصناعي وأعمدة الإضاءة',
          },
          {
            'id': 'e2',
            'startDate': _day(8),
            'endDate': _day(8),
            'kind': 'SpecialHours',
            'pitchId': 'p2',
            'fromTime': '18:00:00',
            'toTime': '23:00:00',
            'reason': 'بطولة رمضان',
          },
        ]),
        'pitchHours': <Object>[],
        'rules': [
          {
            'minDurationMinutes': 60,
            'maxDurationMinutes': 180,
            'incrementMinutes': 60,
            'minNoticeMinutes': 120,
            'maxAdvanceDays': 30,
          },
        ],
      };
    }
    if (p.endsWith('/customers')) {
      return {
        'items': some([for (var i = 0; i < 6; i++) _customer(i)]),
        'totalCount': isEmpty ? 0 : 6,
      };
    }
    if (p.contains('/customers/')) {
      return {
        'customer': _customer(0),
        'bookings': some([for (var i = 0; i < 5; i++) _booking(i)]),
        'notes': some([
          {
            'id': 'n1',
            'text': 'عميل دائم، بيفضّل الملعب الرئيسي يوم الجمعة بالليل.',
            'createdAtUtc': _at(-9, 10),
            'authorName': _longName,
            'canDelete': true,
          },
        ]),
      };
    }
    if (p.endsWith('/price-rules')) {
      return some([
        _rule(0, 'Base', 'FixedHourlyRate', {'amount': 450}),
        _rule(1, 'Peak', 'FixedHourlyRate', {
          'amount': 650.5,
          'pitchId': 'p2',
          'days': ['Thursday', 'Friday', 'Saturday', 'Sunday'],
          'startTime': '18:00:00',
          'endTime': '00:00:00',
        }),
        _rule(2, 'Discount', 'Percentage', {
          'percent': 15,
          'startDate': _day(0),
          'endDate': _day(20),
          'minDurationMinutes': 120,
        }),
      ]);
    }
    if (p.endsWith('/booking-policy')) {
      return [
        {
          'version': 3,
          'isCurrent': true,
          'policy': {
            'depositType': 'Percentage',
            'depositValue': 33,
            'proofSubmissionWindowMinutes': 30,
            'manualReviewWindowMinutes': 60,
            'cancellationDeadlineHours': 24,
            'refundEligibility': 'FullRefund',
            'refundPercentage': 100,
            'noShowRule': 'ForfeitDeposit',
            'lateArrivalGraceMinutes': 15,
          },
        },
      ];
    }
    if (p.endsWith('/reports')) {
      return {
        'from': _day(-6),
        'to': _day(0),
        'groupBy': 0,
        'bookings': some([
          for (var i = 0; i < 7; i++)
            {
              'periodStart': _day(i - 6),
              'total': 12 + i,
              'confirmed': 6,
              'completed': 3 + i,
              'pending': 1,
              'cancelled': 1,
              'noShows': 1,
            },
        ]),
        'statusDistribution': isEmpty
            ? <String, Object>{}
            : {
                'Confirmed': 42,
                'Completed': 38,
                'PendingDeposit': 7,
                'Cancelled': 7,
                'NoShow': 4,
                'Expired': 3,
              },
        'revenue': {
          'currency': 'EGP',
          'booked': isEmpty ? 0 : 128450.75,
          'depositsReceived': isEmpty ? 0 : 42300,
          'outstanding': isEmpty ? 0 : 86150.75,
          'recognized': isEmpty ? 0 : 98200,
          'pending': isEmpty ? 0 : 5400,
          'platformCommission': isEmpty ? 0 : 3150,
          'venueNetRevenue': isEmpty ? 0 : 125300.75,
        },
        'revenueSeries': some([
          for (var i = 0; i < 7; i++)
            {
              'periodStart': _day(i - 6),
              'booked': 12000 + i * 2100,
              'recognized': 9000 + i * 1500,
              'depositsReceived': 4000 + i * 500,
            },
        ]),
        'pitchUtilization': some([
          {
            'pitchId': 'p1',
            'name': 'الملعب الرئيسي',
            'openMinutes': 6000,
            'bookedMinutes': 4680,
            'percent': 78,
          },
          {
            'pitchId': 'p2',
            'name': 'ملعب ٢ المغطى بجوار البوابة',
            'openMinutes': 6000,
            'bookedMinutes': 2100,
            'percent': 35,
          },
        ]),
        'peakHours': some([
          for (var d = 0; d < 7; d++)
            for (var h = 16; h < 24; h++)
              {'dayOfWeek': d, 'hour': h, 'bookings': (d * h) % 9},
        ]),
      };
    }
    if (p.endsWith('/payouts')) {
      return {
        'balance': isEmpty
            ? <String, Object>{}
            : {
                'settledBookings': 214,
                'depositsReceived': 85600.5,
                'commission': 6420,
                'refundedToPlayers': 1250,
                'venueShare': 77930.5,
                'paidOut': 60000,
                'balance': 17930.5,
                'lastPayoutAtUtc': _at(-7, 12),
              },
        'payouts': some([
          for (var i = 0; i < 3; i++)
            {
              'id': 'x$i',
              'amount': 20000.0 + i,
              'method': const ['InstaPay', 'BankTransfer', 'Cash'][i],
              'reference': 'TRX-2026-00983${i}A7710',
              'paidAtUtc': _at(-7 * (i + 1), 12),
              'notes': i == 0 ? 'تحويل دفعة أول الشهر' : null,
            },
        ]),
        'bookings': some([
          for (var i = 0; i < 4; i++)
            {
              'bookingId': 'b$i',
              'reference': 'MLB-4F7K${i}Q',
              'status': const [
                'Completed',
                'Confirmed',
                'Cancelled',
                'NoShow',
              ][i],
              'startUtc': _at(-i, 18),
              'totalPrice': 1250.5,
              'depositReceived': 400,
              'commission': 30,
              'refunded': i == 2 ? 400 : 0,
              'venueShare': 370,
            },
        ]),
      };
    }
    if (p.endsWith('/staff')) {
      return {
        'members': some([
          for (var i = 0; i < 3; i++)
            {
              'memberId': 'm$i',
              'role': const ['Manager', 'Receptionist', 'Accountant'][i],
              'addedAtUtc': _at(-40, 10),
              'fullName': i == 1 ? 'منى' : _longName,
            },
        ]),
        'pendingInvitations': some([
          {
            'invitationId': 'i1',
            'role': 'Receptionist',
            'expiresAtUtc': _at(5, 10),
            'email': 'reception.elsharqia.club@example.com',
            'status': 'Pending',
          },
        ]),
      };
    }
    if (p.endsWith('/pitches')) return pitches;
    if (p == '/api/v1/me/notifications') {
      return {
        'items': some([
          for (var i = 0; i < 5; i++)
            {
              'id': 'n$i',
              'type': 'booking.created',
              'category': 'Bookings',
              'title': 'حجز جديد على الملعب الرئيسي',
              'body':
                  'حجز $_longName الملعب الرئيسي يوم الجمعة الساعة ٨ مساءً، '
                  'راجع إثبات العربون.',
              'data': <String, String>{},
              'deepLink': null,
              'isRead': i > 1,
              'createdAtUtc': _at(-i, 9),
            },
        ]),
        'page': 1,
        'pageSize': 20,
        'totalCount': isEmpty ? 0 : 5,
        'unreadCount': isEmpty ? 0 : 2,
      };
    }
    if (p.endsWith('/unread-count')) return {'unreadCount': isEmpty ? 0 : 12};
    if (p.endsWith('/notification-preferences')) {
      return [
        for (final (c, off) in [
          ('Bookings', false),
          ('Payments', false),
          ('Marketing', true),
        ])
          {
            'category': c,
            'inAppEnabled': true,
            'pushEnabled': !off,
            'canDisable': off,
          },
      ];
    }
    if (p == '/api/v1/me') {
      return {
        'id': 'u1',
        'fullName': _longName,
        'phoneNumber': '+201012345678',
        'email': 'owner.elsharqia.sporting.club@example.com',
        'emailVerified': true,
      };
    }
    if (p.endsWith('/reference/governorates')) {
      return [
        {
          'code': 'Cairo',
          'nameAr': 'القاهرة',
          'nameEn': 'Cairo',
          'areas': [
            {'code': 'NasrCity', 'nameAr': 'مدينة نصر', 'nameEn': 'Nasr City'},
          ],
        },
      ];
    }
    if (p.endsWith('/reference/facilities')) {
      return [
        for (final (c, ar) in [
          ('Parking', 'جراج'),
          ('ChangingRooms', 'غرف تغيير ملابس'),
          ('Showers', 'دش'),
          ('Cafe', 'كافيتريا'),
          ('NightLighting', 'إضاءة ليلية'),
        ])
          {'code': c, 'nameAr': ar, 'nameEn': c},
      ];
    }
    if (p.endsWith('/reference/surfaces')) {
      return [
        {
          'code': 'ArtificialTurf',
          'nameAr': 'نجيل صناعي',
          'nameEn': 'Artificial turf',
        },
        {
          'code': 'NaturalGrass',
          'nameAr': 'نجيل طبيعي',
          'nameEn': 'Natural grass',
        },
      ];
    }
    if (p.endsWith('/reference/pitch-types')) {
      return [
        {'code': '5v5', 'nameAr': 'خماسي', 'nameEn': '5-a-side'},
        {'code': '7v7', 'nameAr': 'سباعي', 'nameEn': '7-a-side'},
      ];
    }
    return null;
  }

  ResponseBody respond(RequestOptions options) {
    final path = options.path;
    final Object? body;
    if (path.endsWith('/price-rules/preview')) {
      body = {
        'current': {
          'subtotal': 1250.5,
          'discount': 150,
          'total': 1100.5,
          'deposit': 363,
        },
      };
    } else if (path.endsWith('/schedules/impact')) {
      body = {'affectedBookings': <Object>[]};
    } else {
      body = options.method == 'GET' ? _get(path) : null;
    }
    if (body == null) {
      return options.method == 'GET'
          ? _json(404, {'title': 'NotFound', 'path': path})
          : ResponseBody.fromString('', 204);
    }
    return _json(200, body);
  }

  static ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
