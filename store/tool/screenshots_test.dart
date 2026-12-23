// Takes the Play Store screenshots from the real app screens, in English and Arabic.
//
// Run from the repo root:  flutter test store/tool/screenshots_test.dart
// Writes store/screenshots/raw/<language>/N_screen.png (900 x 1600), which
// store/tool/make_assets.mjs then frames.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:family_game/core/l10n/l10n.dart';
import 'package:family_game/core/theme/app_theme.dart';
import 'package:family_game/features/family/domain/family_game.dart';
import 'package:family_game/features/room/domain/room.dart';
import 'package:family_game/features/settings/domain/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/fakes.dart';
import '../../test/support/harness.dart';

/// Made-up players and plain city names: no real people on the store page.
const _players = {
  'en': ['Sara', 'Omar', 'Nour', 'Karim', 'Mona', 'Youssef'],
  'ar': ['سارة', 'عمر', 'نور', 'كريم', 'منى', 'يوسف'],
};
const _cities = {
  'en': [
    ...['Paris', 'Aswan', 'Tokyo', 'Rome', 'Cairo', 'Lisbon'],
    ...['Madrid', 'Luxor', 'Beirut', 'Sydney', 'Athens', 'Delhi'],
    ...['Oslo', 'Vienna', 'Tunis', 'Amman', 'Berlin', 'Seoul'],
  ],
  'ar': [
    ...['باريس', 'أسوان', 'طوكيو', 'روما', 'القاهرة', 'لشبونة'],
    ...['مدريد', 'الأقصر', 'بيروت', 'سيدني', 'أثينا', 'دلهي'],
    ...['أوسلو', 'فيينا', 'تونس', 'عمّان', 'برلين', 'سول'],
  ],
};

Future<void> _loadFonts() async {
  final families = <String, List<String>>{
    'Bricolage Grotesque': ['BricolageGrotesque-Bold', 'BricolageGrotesque-ExtraBold'],
    'Nunito': ['Nunito-Regular', 'Nunito-SemiBold', 'Nunito-Bold', 'Nunito-ExtraBold'],
    'Kalam': ['Kalam-Bold'],
    'Baloo Bhaijaan 2': [
      'BalooBhaijaan2-Regular',
      'BalooBhaijaan2-SemiBold',
      'BalooBhaijaan2-Bold',
      'BalooBhaijaan2-ExtraBold',
    ],
    'Aref Ruqaa': ['ArefRuqaa-Bold'],
  };
  for (final MapEntry(:key, :value) in families.entries) {
    final loader = FontLoader(key);
    for (final file in value) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

/// Tests don't fall back to the phone's emoji font by themselves.
const _emojiFont = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';

Future<void> _loadEmoji() async {
  final bytes = await File(_emojiFont).readAsBytes();
  await (FontLoader('Emoji')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

ThemeData _theme() {
  final theme = AppTheme.light();
  return theme.copyWith(textTheme: theme.textTheme.apply(fontFamilyFallback: [...AppFonts.arabic, 'Emoji']));
}

void main() {
  setUpAll(_loadFonts);
  setUpAll(_loadEmoji);

  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));
    final players = _players[language]!;
    final cities = _cities[language]!;

    late FakeNetwork network;
    late FakeRoomHost host;
    late GlobalKey boundary;

    setUp(() => network = FakeNetwork(address: '192.168.1.23', onWifi: true));
    tearDown(() => network.dispose());

    Future<void> pumpApp(WidgetTester tester) async {
      debugDisableShadows = false;
      tester.view
        ..physicalSize = const Size(900, 1600)
        ..devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          network: network,
          createHost: () => host = FakeRoomHost(),
          settings: AppSettings(hostName: players.first),
          theme: _theme(),
          locale: Locale(language),
          boundaryKey: boundary = GlobalKey(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> shoot(WidgetTester tester, String name) async {
      await tester.pumpAndSettle();
      final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('store/screenshots/raw/$language/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> hostWrites(WidgetTester tester) async {
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), cities.first);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      // The "is here" banners go away on their own.
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
    }

    Future<void> openRoom(WidgetTester tester, {String? mode}) async {
      await tap(tester, find.text(l10n.hostRoom));
      await tap(tester, find.text(l10n.categoryCities));
      if (mode != null) await tap(tester, find.text(mode));
      await tap(tester, find.text(l10n.openRoom));
      for (var i = 1; i < players.length; i++) {
        host.join('p$i', players[i], [cities[i]]);
      }
      await tester.pumpAndSettle();
    }

    Future<void> scrollToTop(WidgetTester tester) async {
      for (final element in find.byType(Scrollable).evaluate()) {
        final position = ((element as StatefulElement).state as ScrollableState).position;
        if (position.axis == Axis.vertical) position.jumpTo(0);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('$language: classic', (tester) async {
      await pumpApp(tester);
      await shoot(tester, '1_home');
      await openRoom(tester);
      await hostWrites(tester);
      await scrollToTop(tester);
      await shoot(tester, '2_lobby');
      await tap(tester, find.text(l10n.startReading));
      await shoot(tester, '3_read');
      for (var i = 1; i < players.length; i++) {
        await tap(tester, find.text(l10n.nextName));
      }
      await tap(tester, find.text(l10n.doneReading));
      await shoot(tester, '4_table');
      debugDisableShadows = true;
    });

    testWidgets('$language: family online', (tester) async {
      await pumpApp(tester);
      await openRoom(tester, mode: l10n.modeFamily);
      await hostWrites(tester);
      await tap(tester, find.text(l10n.startReading));
      for (var i = 1; i < players.length; i++) {
        await tap(tester, find.text(l10n.nextName));
      }
      await tap(tester, find.text(l10n.letsPlay));

      void move(FamilyGame Function(FamilyGame game) change) =>
          host.update((room) => room.withFamily(change(room.family!)));
      int slipOf(String id) => host.room.family!.slips.firstWhere((s) => s.writerId == id).id;

      final starter = host.room.family!.turn;
      if (starter != Player.hostId) {
        final wrong = starter == 'p1' ? 'p2' : 'p1';
        move((g) => g.guess(starter, Player.hostId, slipOf(wrong)));
      }
      move((g) => g.guess(Player.hostId, 'p1', slipOf('p1')));
      move((g) => g.guess(Player.hostId, 'p2', slipOf('p2')));
      move((g) => g.suggest('p1', 'p3', slipOf('p3')));
      await tester.pumpAndSettle();
      await scrollToTop(tester);
      await shoot(tester, '5_family');
      for (final id in ['p3', 'p4', 'p5']) {
        move((g) => g.guess(Player.hostId, id, slipOf(id)));
      }
      await tester.pumpAndSettle();
      expect(host.room.family!.isOver, isTrue);
      await scrollToTop(tester);
      await shoot(tester, '8_win');
      debugDisableShadows = true;
    });

    testWidgets('$language: one phone and face-off', (tester) async {
      await pumpApp(tester);
      await tap(tester, find.text(l10n.passPhone));
      await tap(tester, find.text(l10n.modeCelebrity));
      await tap(tester, find.text(l10n.categoryCities));
      await tap(tester, find.text(l10n.passBegin));
      for (final (i, name) in players.indexed) {
        if (i > 0) await tap(tester, find.text(l10n.passImNext));
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), name);
        for (var n = 1; n < fields.evaluate().length; n++) {
          await tester.enterText(fields.at(n), cities[i + (n - 1) * players.length]);
        }
        await tap(tester, find.text(l10n.passIntoBowl));
        if (i == 3) await shoot(tester, '6_pass');
      }
      final start = find.text(l10n.passHoldToStart);
      await tester.ensureVisible(start);
      final hold = await tester.startGesture(tester.getCenter(start));
      for (var i = 0; i < 42; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await hold.up();
      await tester.pumpAndSettle();
      await tap(tester, find.text(l10n.passYesStart));
      await tap(tester, find.text(l10n.letsPlay));
      await shoot(tester, '7_faceoff');
      debugDisableShadows = true;
    });
  }
}
