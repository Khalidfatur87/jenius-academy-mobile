import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeniusacademy/core/providers.dart';
import 'package:jeniusacademy/data/course_repository.dart';
import 'package:jeniusacademy/data/lesson_repository.dart';
import 'package:jeniusacademy/data/live_repository.dart';
import 'package:jeniusacademy/data/quiz_repository.dart';
import 'package:jeniusacademy/data/tryout_repository.dart';
import 'package:jeniusacademy/features/lesson/lesson_screen.dart';
import 'package:jeniusacademy/features/live/live_screen.dart';
import 'package:jeniusacademy/features/quiz/quiz_screen.dart';
import 'package:jeniusacademy/features/tryout/tryout_take_screen.dart';
import 'package:jeniusacademy/l10n/app_localizations.dart';
import 'package:jeniusacademy/widgets/subscribe_button.dart';
import 'package:material_ui/material_ui.dart';

const _course = CourseSummary(
  slug: 'mat',
  levelId: 'sma',
  title: {'id': 'Matematika'},
  summary: {'id': ''},
  teacherName: '',
  lessonCount: 1,
);

class _LockedQuiz implements QuizRepository {
  @override
  Future<List<QuizQuestion>> questions(String slug) async => const [
    QuizQuestion(id: 'q1', prompt: {'id': '2 + 2 = ?'}, options: ['3', '4']),
  ];

  @override
  Future<QuizResult> submit(String slug, Map<String, int> answers) async =>
      throw const QuizException(QuizError.noAccess);

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LockedTryout implements TryoutRepository {
  _LockedTryout(this.error);

  final TryoutError error;

  @override
  Future<TryoutSession> start(String slug) async => throw TryoutException(error);

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late List<String> opened;
  late bool browserWorks;
  late bool paid;

  setUp(() {
    opened = [];
    browserWorks = true;
    paid = false;
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    CourseSummary? course = _course,
    TryoutError tryoutError = TryoutError.noAccess,
  }) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserProvider.overrideWith((ref) => Stream.value(null)),
        openInBrowserProvider.overrideWithValue((url) async {
          opened.add(url.path);
          return browserWorks;
        }),
        courseProvider.overrideWith((ref, slug) async => course),
        lessonsProvider.overrideWith((ref, slug) async => const []),
        lessonContentProvider.overrideWith((ref, key) async => LessonContent(access: paid)),
        progressRepositoryProvider.overrideWithValue(_NoProgress()),
        quizRepositoryProvider.overrideWithValue(_LockedQuiz()),
        tryoutRepositoryProvider.overrideWithValue(_LockedTryout(tryoutError)),
        tryoutsProvider.overrideWith((ref) async => const []),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 22, 12)),
        liveSessionsProvider.overrideWith((ref) async => [
          LiveSession(
            id: 'l1',
            levelId: 'utbk',
            title: const {'id': 'Bedah Soal'},
            description: const {'id': ''},
            startsAt: DateTime.utc(2026, 11, 22, 12),
            minutes: 60,
            hostName: '',
          ),
        ]),
        liveAccessProvider.overrideWith((ref, id) async => LiveAccess(access: paid)),
      ],
      child: MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
  }

  final button = find.text('Berlangganan di website');

  Future<void> leaveAndReturn(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('pelajaran: buka halaman bayar jenjangnya, terbuka setelah kembali', (tester) async {
    await pump(tester, const LessonScreen(slug: 'mat', lessonId: 'a'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, ['/id/checkout/sma']);

    paid = true;
    await leaveAndReturn(tester);
    expect(button, findsNothing);
    expect(find.text('Tandai selesai'), findsOneWidget);
  });

  testWidgets('jenjang tidak diketahui: buka daftar harga', (tester) async {
    await pump(tester, const LessonScreen(slug: 'mat', lessonId: 'a'), course: null);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, ['/id/pricing']);
  });

  testWidgets('browser gagal dibuka: ada pesan', (tester) async {
    browserWorks = false;
    await pump(tester, const LessonScreen(slug: 'mat', lessonId: 'a'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Browser tidak bisa dibuka. Coba lagi.'), findsOneWidget);
  });

  testWidgets('kelas live terkunci: tombol sesuai jenjang, terbuka setelah kembali', (tester) async {
    await pump(tester, const LiveDetailScreen(id: 'l1'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, ['/id/checkout/utbk']);

    paid = true;
    await leaveAndReturn(tester);
    expect(button, findsNothing);
  });

  testWidgets('kuis terkunci: tombol di pesan', (tester) async {
    await pump(tester, const QuizScreen(slug: 'mat'));
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Periksa jawaban'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Berlangganan'));
    await tester.pumpAndSettle();
    expect(opened, ['/id/checkout/sma']);
  });

  testWidgets('try-out: tombol hanya saat tidak punya akses', (tester) async {
    await pump(tester, const TryoutTakeScreen(slug: 'to'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, ['/id/pricing']);
  });

  testWidgets('try-out ditutup: tanpa tombol berlangganan', (tester) async {
    await pump(tester, const TryoutTakeScreen(slug: 'to'), tryoutError: TryoutError.closed);
    expect(button, findsNothing);
  });
}

class _NoProgress implements ProgressRepository {
  @override
  Future<ProgressMap> load() async => {};

  @override
  Future<void> setDone(String slug, String lessonId, bool done) async {}
}
