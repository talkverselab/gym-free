import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/text.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/models/trainer.dart';
import 'package:gym_free/screens/trainer_common.dart';
import 'package:gym_free/screens/trainers_screen.dart';
import 'package:gym_free/services/trainer_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('trainer models round-trip', () {
    test('trainer keeps the columns the app writes', () {
      const t = Trainer(
        userId: 'u-1',
        displayName: '김코치',
        bio: '맨몸 위주로 가르칩니다.',
        specialties: ['bodyweight', 'rehab'],
        certs: [TrainerCert(name: '생활스포츠지도사 2급', issuer: '문체부')],
      );
      final back = Trainer.fromJson(t.toJson());

      expect(back.userId, 'u-1');
      expect(back.displayName, '김코치');
      expect(back.bio, '맨몸 위주로 가르칩니다.');
      expect(back.specialties, ['bodyweight', 'rehab']);
      expect(back.certs.single.name, '생활스포츠지도사 2급');
      expect(back.certs.single.issuer, '문체부');
      expect(back.certs.single.verified, isFalse);
      // status/tier are server-owned: toJson leaves them out, so a round trip
      // falls back to the defaults rather than letting the app claim 'active'
      expect(back.status, TrainerStatus.pending);
      expect(back.tier, TrainerTier.basic);
    });

    test('trainer reads server-side status, tier and commission', () {
      final t = Trainer.fromJson(const {
        'user_id': 'u-2',
        'display_name': 'Coach Lee',
        'status': 'active',
        'tier': 'master',
        'commission_pct': 12.0,
        'specialties': ['machine'],
        'certs': [
          {'name': 'NSCA-CPT', 'issuer': 'NSCA', 'verified': true}
        ],
      });
      expect(t.status, TrainerStatus.active);
      expect(t.tier, TrainerTier.master);
      expect(t.commissionPct, 12.0);
      expect(t.certs.single.verified, isTrue);
    });

    test('unknown status and tier fall back to the safe end', () {
      final t = Trainer.fromJson(
          const {'user_id': 'u-3', 'display_name': 'x', 'status': 'weird'});
      expect(t.status, TrainerStatus.pending);
      expect(t.tier, TrainerTier.basic);
    });

    test('plan round-trips, and a new plan carries no identity id', () {
      const p = TrainerPlan(
        id: 7,
        trainerId: 'u-1',
        title: '4주 코칭',
        description: '주 3회 피드백',
        priceKrw: 89000,
        weeks: 4,
        sessions: 12,
      );
      final back = TrainerPlan.fromJson(p.toJson());
      expect(back.id, 7);
      expect(back.title, '4주 코칭');
      expect(back.priceKrw, 89000);
      expect(back.sessions, 12);
      expect(back.active, isTrue);

      const fresh = TrainerPlan(id: 0, trainerId: 'u-1', title: '체험');
      expect(fresh.toJson().containsKey('id'), isFalse);
      // a blank sessions field means "unlimited within the weeks"
      expect(fresh.copyWith(clearSessions: true).sessions, isNull);
    });

    test('photo round-trips', () {
      const ph = TrainerPhoto(
          id: 3,
          trainerId: 'u-1',
          storagePath: 'trainer-photos/u-1/abc.jpg',
          position: 2);
      final back = TrainerPhoto.fromJson(ph.toJson());
      expect(back.id, 3);
      expect(back.storagePath, 'trainer-photos/u-1/abc.jpg');
      expect(back.position, 2);
    });

    test('score round-trips and starts neutral', () {
      final s = TrainerScore.fromJson(const {
        'trainer_id': 'u-1',
        'counted_reviews': 12,
        'two_down_count': 1,
        'score': 8.4,
      });
      expect(s.countedReviews, 12);
      expect(s.twoDownCount, 1);
      expect(s.score, 8.4);
      expect(TrainerScore.fromJson(const {'trainer_id': 'u-9'}).score, 7.5);
      // the view returns numerics as strings over some transports
      expect(
          TrainerScore.fromJson(
              const {'trainer_id': 'u-9', 'score': '9.1'}).score,
          9.1);
    });
  });

  group('listing order', () {
    TrainerListing make(String name, TrainerTier tier, double score) =>
        TrainerListing(
          trainer: Trainer(userId: name, displayName: name, tier: tier),
          score: TrainerScore(trainerId: name, score: score),
        );

    test('tier first, then score', () {
      final list = [
        make('b', TrainerTier.basic, 9.9),
        make('r', TrainerTier.reputable, 8.1),
        make('m', TrainerTier.master, 9.0),
        make('r2', TrainerTier.reputable, 8.6),
      ]..sort(TrainerListing.compare);

      expect([for (final l in list) l.trainer.displayName],
          ['m', 'r2', 'r', 'b']);
    });

    test('detail reports the cheapest active plan', () {
      const d = TrainerDetail(
        trainer: Trainer(userId: 'u', displayName: 'u'),
        score: TrainerScore(trainerId: 'u'),
        plans: [
          TrainerPlan(id: 1, trainerId: 'u', title: 'a', priceKrw: 120000),
          TrainerPlan(id: 2, trainerId: 'u', title: 'b', priceKrw: 59000),
          TrainerPlan(
              id: 3, trainerId: 'u', title: 'c', priceKrw: 10, active: false),
        ],
      );
      expect(d.lowestPriceKrw, 59000);
      expect(
          const TrainerDetail(
            trainer: Trainer(userId: 'u', displayName: 'u'),
            score: TrainerScore(trainerId: 'u'),
          ).lowestPriceKrw,
          isNull);
    });
  });

  group('labels', () {
    test('score always shows one decimal', () {
      expect(scoreText(9), '9.0');
      expect(scoreText(8.44), '8.4');
    });

    test('money is grouped', () {
      S.lang.value = 'ko';
      expect(wonText(89000), '89,000원');
      S.lang.value = 'en';
      expect(wonText(89000), '₩89,000');
      S.lang.value = 'ko';
    });

    test('an unknown specialty tag shows as itself', () {
      expect(stripJoiners(specialtyLabel('bodyweight')), '맨몸');
      expect(specialtyLabel('nordic-skiing'), 'nordic-skiing');
    });
  });

  group('trainer detail from the server', () {
    Map<String, dynamic> payload({Map<String, dynamic>? my, List? reviews}) => {
          'trainer': {'user_id': 'u-1', 'display_name': '김코치', 'status': 'active'},
          'score': {'trainer_id': 'u-1', 'counted_reviews': 1, 'score': 8.1},
          'photos': [
            {'id': 1, 'trainer_id': 'u-1', 'storage_path': 'trainer-photos/u-1/a.jpg'}
          ],
          'plans': [
            {'id': 3, 'trainer_id': 'u-1', 'title': '4주', 'price_krw': 89000}
          ],
          'reviews': reviews ?? const [],
          'my': my ?? const {'is_me': false, 'contract': null, 'review': null, 'can_review': false},
        };

    test('a browsing customer gets photos, plans and masked reviews', () {
      final d = TrainerService.detailFromJson(payload(reviews: [
        {'thumb': 2, 'body': '꼼꼼해요', 'at': '2026-11-10T01:00:00.000Z', 'author': 'bo***'}
      ]));
      expect(d.photoUrls.single, endsWith('/trainer-photos/u-1/a.jpg'));
      expect(d.plans.single.priceKrw, 89000);
      expect(d.reviews.single.thumb, 2);
      expect(d.reviews.single.author, 'bo***');
      expect(d.reviews.single.at, isNotNull);
      expect(d.isMe, isFalse);
      expect(d.myContract, isNull);
      expect(d.canReview, isFalse);
    });

    test('an accepted customer may review and sees their own', () {
      final d = TrainerService.detailFromJson(payload(my: {
        'is_me': false,
        'contract': {'id': 7, 'status': 'active', 'plan_title': '4주'},
        'review': {'thumb': -1, 'body': '아쉬움'},
        'can_review': true,
      }));
      expect(d.myContract, ContractStatus.active);
      expect(d.canReview, isTrue);
      expect(d.myReview!.thumb, -1);
      expect(d.myReview!.body, '아쉬움');
    });

    test('the trainer themself is flagged and has no review text', () {
      final d = TrainerService.detailFromJson(payload(my: {'is_me': true}));
      expect(d.isMe, isTrue);
      expect(d.reviews, isEmpty);
    });

    test('photo URL accepts a path with or without the folder name', () {
      expect(TrainerService.publicUrl('u-1/a.jpg'),
          TrainerService.publicUrl('trainer-photos/u-1/a.jpg'));
      expect(TrainerService.publicUrl(''), isNull);
      expect(TrainerService.publicUrl(null), isNull);
    });

    test('contract rows read status and the masked customer', () {
      final c = TrainerContract.fromJson(const {
        'id': 4, 'status': 'requested', 'plan_title': '4주 코칭',
        'price_krw': 89000, 'customer': 'bo***', 'created_at': '2026-11-10T01:00:00.000Z',
      });
      expect(c.status, ContractStatus.requested);
      expect(c.customer, 'bo***');
      expect(contractStatusFrom('nonsense'), ContractStatus.requested);
      expect(contractStatusFrom('ended'), ContractStatus.ended);
    });

    test('every thumb has a label', () {
      for (final t in kThumbs) {
        expect(thumbLabel(t), isNot(startsWith('trThumb')));
      }
    });
  });

  testWidgets('trainers tab asks for sign-in instead of crashing', (t) async {
    // Nobody is signed in here, exactly like a cold launch with no
    // network: the tab has to render a normal screen anyway.
    S.lang.value = 'ko';
    await t.pumpWidget(
        MaterialApp(theme: gfTheme(), home: const TrainersScreen()));
    await t.pump();

    expect(find.text(S.t('trFindTitle')), findsOneWidget);
    expect(find.text(S.t('trSignInNeeded')), findsOneWidget);
    expect(find.text(S.t('loginTitle')), findsOneWidget);
    // no spinner left spinning, and no red error box
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(t.takeException(), isNull);
  });
}
