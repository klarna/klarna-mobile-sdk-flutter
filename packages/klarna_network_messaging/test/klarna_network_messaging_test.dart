import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klarna_network_core/klarna_network_core.dart';
import 'package:klarna_network_core/src/messages.g.dart' as core_messages;
import 'package:klarna_network_messaging/klarna_network_messaging.dart';
import 'package:klarna_network_messaging/src/klarna_messaging_events.dart';
import 'package:klarna_network_messaging/src/klarna_messaging_height.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('nextHeightOnResize', () {
    test('returns the new height when it changed', () {
      expect(
        nextHeightOnResize(rawHeight: 120, prevHeight: 0, hasError: false),
        120,
      );
    });

    test('skips updates while in an error state', () {
      expect(
        nextHeightOnResize(rawHeight: 120, prevHeight: 0, hasError: true),
        isNull,
      );
    });

    test('skips negative or non-finite heights', () {
      expect(
        nextHeightOnResize(rawHeight: -1, prevHeight: 0, hasError: false),
        isNull,
      );
      expect(
        nextHeightOnResize(
          rawHeight: double.nan,
          prevHeight: 0,
          hasError: false,
        ),
        isNull,
      );
      expect(
        nextHeightOnResize(
          rawHeight: double.infinity,
          prevHeight: 0,
          hasError: false,
        ),
        isNull,
      );
    });

    test('skips an unchanged height after the first resize', () {
      expect(
        nextHeightOnResize(rawHeight: 80, prevHeight: 80, hasError: false),
        isNull,
      );
    });

    test('accepts height 0 on the first resize so the view can collapse', () {
      expect(
        nextHeightOnResize(
          rawHeight: 0,
          prevHeight: 0,
          hasError: false,
          isFirstResize: true,
        ),
        0,
      );
    });

    test('skips a repeated 0 height after the first resize', () {
      expect(
        nextHeightOnResize(
          rawHeight: 0,
          prevHeight: 0,
          hasError: false,
          isFirstResize: false,
        ),
        isNull,
      );
    });
  });

  group('KlarnaMessagingEventDispatcher', () {
    final dispatcher = KlarnaMessagingEventDispatcher.instance;

    test('routes onResized to the registered view id', () {
      final heights = <double>[];
      dispatcher.registerResized(10, heights.add);
      addTearDown(() => dispatcher.unregister(10));

      dispatcher.onResized(10, 42);

      expect(heights, [42]);
    });

    test('routes each event only to its own view id', () {
      final a = <double>[];
      final b = <double>[];
      dispatcher.registerResized(12, a.add);
      dispatcher.registerResized(13, b.add);
      addTearDown(() {
        dispatcher.unregister(12);
        dispatcher.unregister(13);
      });

      dispatcher.onResized(13, 5);
      dispatcher.onResized(12, 9);

      expect(a, [9]);
      expect(b, [5]);
    });

    test('does nothing for an unregistered view id', () {
      expect(() => dispatcher.onResized(999, 1), returnsNormally);
    });

    test('unregister stops further callbacks', () {
      final heights = <double>[];
      dispatcher.registerResized(14, heights.add);
      dispatcher.onResized(14, 1);
      dispatcher.unregister(14);
      dispatcher.onResized(14, 2);

      expect(heights, [1]);
    });
  });

  group('KlarnaMessagingPlacementConfiguration', () {
    test('value equality covers all fields', () {
      const a = KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
        amount: 1000,
        currency: 'EUR',
        theme: KlarnaTheme.dark,
      );
      const b = KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
        amount: 1000,
        currency: 'EUR',
        theme: KlarnaTheme.dark,
      );
      const c = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
        theme: KlarnaTheme.dark,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('theme defaults to null', () {
      const config =
          KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
        amount: 1000,
        currency: 'EUR',
      );

      expect(config.theme, isNull);
    });

    test('style defaults to null', () {
      const autoSize =
          KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
        amount: 1000,
        currency: 'EUR',
      );
      const badge = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
      );

      expect(autoSize.style, isNull);
      expect(badge.style, isNull);
    });

    test('equality and hash include the style', () {
      const a = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
        style: KlarnaMessagingPlacementStyle(fontSize: 12),
      );
      const b = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
        style: KlarnaMessagingPlacementStyle(fontSize: 12),
      );
      const c = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
        style: KlarnaMessagingPlacementStyle(fontSize: 18),
      );
      const d = KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
        amount: 1000,
        currency: 'EUR',
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a, isNot(d));
    });

    test('differs when any field differs', () {
      const base =
          KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
        amount: 1000,
        currency: 'EUR',
      );

      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1001,
            currency: 'EUR',
          ),
        ),
      );
      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1000,
            currency: 'USD',
          ),
        ),
      );
      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1000,
            currency: 'EUR',
            theme: KlarnaTheme.dark,
          ),
        ),
      );
      expect(base, isNot(Object()));
    });
  });

  group('KlarnaMessagingPlacementStyle', () {
    test('value equality covers all fields', () {
      const a = KlarnaMessagingPlacementStyle(
        textAlignment: KlarnaMessagingTextAlignment.center,
        badgeAlignment: KlarnaMessagingBadgeAlignment.end,
        fontAsset: 'assets/fonts/Brand.ttf',
        fontSize: 12,
        textColor: Color(0x801A1A1A),
      );
      const b = KlarnaMessagingPlacementStyle(
        textAlignment: KlarnaMessagingTextAlignment.center,
        badgeAlignment: KlarnaMessagingBadgeAlignment.end,
        fontAsset: 'assets/fonts/Brand.ttf',
        fontSize: 12,
        textColor: Color(0x801A1A1A),
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        const KlarnaMessagingPlacementStyle(),
        const KlarnaMessagingPlacementStyle(),
      );
    });

    test('differs when any field differs', () {
      const base = KlarnaMessagingPlacementStyle();

      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementStyle(
            textAlignment: KlarnaMessagingTextAlignment.start,
          ),
        ),
      );
      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementStyle(
            badgeAlignment: KlarnaMessagingBadgeAlignment.startOfText,
          ),
        ),
      );
      expect(
        base,
        isNot(const KlarnaMessagingPlacementStyle(fontAsset: 'a.ttf')),
      );
      expect(base, isNot(const KlarnaMessagingPlacementStyle(fontSize: 14)));
      expect(
        base,
        isNot(
          const KlarnaMessagingPlacementStyle(textColor: Color(0xFF000000)),
        ),
      );
      expect(base, isNot(Object()));
    });

    test('alignments use the documented wire values', () {
      expect(KlarnaMessagingTextAlignment.values.map((e) => e.wireValue), [
        'start',
        'center',
        'end',
      ]);
      expect(KlarnaMessagingBadgeAlignment.values.map((e) => e.wireValue), [
        'start',
        'end',
        'startOfText',
      ]);
    });
  });

  group('KlarnaMessagingPlacementView', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    late Klarna klarna;

    setUpAll(() async {
      final codec = core_messages.KnCoreHostApi.pigeonChannelCodec;
      messenger.setMockMessageHandler(
        'dev.flutter.pigeon.klarna_network_core.KnCoreHostApi.initialize',
        (message) async => codec.encodeMessage(<Object?>[null]),
      );
      klarna = await Klarna.initializeWithInstanceId(
        KlarnaConfiguration(
          clientId: 'client-id',
          appReturnUrl: 'app://return',
        ),
        'msg-1',
      );
    });

    tearDownAll(() {
      messenger.setMockMessageHandler(
        'dev.flutter.pigeon.klarna_network_core.KnCoreHostApi.initialize',
        null,
      );
    });

    const configuration =
        KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
      amount: 1000,
      currency: 'EUR',
    );

    Widget subject() => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: KlarnaMessagingPlacementView(
              instance: klarna,
              configuration: configuration,
            ),
          ),
        );

    double laidOutHeight(WidgetTester tester) =>
        tester.getSize(find.byType(KlarnaMessagingPlacementView)).height;

    testWidgets('starts at the fallback height before the first resize', (
      tester,
    ) async {
      await tester.pumpWidget(subject());

      expect(laidOutHeight(tester), 60);
    });

    /// Captures the view ids the widget hands to the native layer via the
    /// platform-views channel, so tests can drive native resize events.
    List<int> captureViewIds({List<Map<dynamic, dynamic>>? sentParams}) {
      final viewIds = <int>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
        call,
      ) async {
        if (call.method == 'create') {
          final args = call.arguments as Map<dynamic, dynamic>;
          final params = args['params'];
          if (params is Uint8List) {
            final decoded = const StandardMessageCodec().decodeMessage(
              ByteData.sublistView(params),
            );
            if (decoded is Map && decoded['viewId'] is int) {
              viewIds.add(decoded['viewId'] as int);
              sentParams?.add(decoded);
            }
          }
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          null,
        ),
      );
      return viewIds;
    }

    Widget subjectWith(KlarnaMessagingPlacementConfiguration configuration) =>
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: KlarnaMessagingPlacementView(
              instance: klarna,
              configuration: configuration,
            ),
          ),
        );

    testWidgets('sends null style keys when no style is set', (tester) async {
      final params = <Map<dynamic, dynamic>>[];
      captureViewIds(sentParams: params);
      await tester.pumpWidget(subject());

      expect(params, isNotEmpty);
      final sent = params.last;
      for (final key in [
        'textAlignment',
        'badgeAlignment',
        'fontAsset',
        'fontSize',
        'textColor',
      ]) {
        expect(sent.containsKey(key), isTrue, reason: key);
        expect(sent[key], isNull, reason: key);
      }
    });

    testWidgets('sends the style as flat wire values', (tester) async {
      final params = <Map<dynamic, dynamic>>[];
      captureViewIds(sentParams: params);
      await tester.pumpWidget(
        subjectWith(
          const KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
            amount: 4999,
            currency: 'USD',
            style: KlarnaMessagingPlacementStyle(
              textAlignment: KlarnaMessagingTextAlignment.end,
              badgeAlignment: KlarnaMessagingBadgeAlignment.startOfText,
              fontAsset: 'assets/fonts/Brand.ttf',
              fontSize: 12.5,
              textColor: Color(0x80FF0000),
            ),
          ),
        ),
      );

      expect(params, isNotEmpty);
      final sent = params.last;
      expect(sent['textAlignment'], 'end');
      expect(sent['badgeAlignment'], 'startOfText');
      expect(sent['fontAsset'], 'assets/fonts/Brand.ttf');
      expect(sent['fontSize'], 12.5);
      expect(sent['textColor'], 0x80FF0000);
    });

    testWidgets('sends a fully opaque color as a positive ARGB int', (
      tester,
    ) async {
      final params = <Map<dynamic, dynamic>>[];
      captureViewIds(sentParams: params);
      await tester.pumpWidget(
        subjectWith(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1000,
            currency: 'EUR',
            style: KlarnaMessagingPlacementStyle(textColor: Color(0xFFFFFFFF)),
          ),
        ),
      );

      expect(params.last['textColor'], 0xFFFFFFFF);
    });

    testWidgets('applies native resize events to its height', (tester) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subject());
      expect(viewIds, isNotEmpty);

      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 120);
      await tester.pump();

      expect(laidOutHeight(tester), 120);
    });

    testWidgets('collapses to zero when the first resize reports zero', (
      tester,
    ) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subject());
      expect(viewIds, isNotEmpty);

      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 0);
      await tester.pump();

      expect(laidOutHeight(tester), 0);
    });

    testWidgets('resets to the fallback height when the configuration changes',
        (
      tester,
    ) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subject());
      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 120);
      await tester.pump();
      expect(laidOutHeight(tester), 120);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: KlarnaMessagingPlacementView(
              instance: klarna,
              configuration: const KlarnaMessagingPlacementConfiguration
                  .creditPromotionBadge(
                amount: 1000,
                currency: 'EUR',
              ),
            ),
          ),
        ),
      );

      expect(laidOutHeight(tester), 60);
    });

    List<Map<dynamic, dynamic>> captureSetProps(int viewId) {
      final channel = 'com.klarna.mobile.sdk/messaging_placement/$viewId';
      final sent = <Map<dynamic, dynamic>>[];
      messenger.setMockMethodCallHandler(MethodChannel(channel), (call) async {
        if (call.method == 'setProps') {
          sent.add(call.arguments as Map<dynamic, dynamic>);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(MethodChannel(channel), null),
      );
      return sent;
    }

    const styled =
        KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
      amount: 1000,
      currency: 'EUR',
      style: KlarnaMessagingPlacementStyle(
        textAlignment: KlarnaMessagingTextAlignment.center,
        badgeAlignment: KlarnaMessagingBadgeAlignment.end,
        fontAsset: 'assets/fonts/Brand.ttf',
        fontSize: 18,
        textColor: Color(0xFF112233),
      ),
    );

    testWidgets('sends the new style through setProps when it changes', (
      tester,
    ) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subject());
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(subjectWith(styled));
      await tester.pump();

      expect(sent, hasLength(1));
      expect(sent.single['instanceId'], 'msg-1');
      expect(sent.single['amount'], '1000');
      expect(sent.single['currency'], 'EUR');
      expect(sent.single['textAlignment'], 'center');
      expect(sent.single['badgeAlignment'], 'end');
      expect(sent.single['fontAsset'], 'assets/fonts/Brand.ttf');
      expect(sent.single['fontSize'], 18);
      expect(sent.single['textColor'], 0xFF112233);
    });

    testWidgets('sends null for every style key when the style is cleared', (
      tester,
    ) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subjectWith(styled));
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(subject());
      await tester.pump();

      expect(sent, hasLength(1));
      for (final key in [
        'textAlignment',
        'badgeAlignment',
        'fontAsset',
        'fontSize',
        'textColor',
      ]) {
        expect(sent.single.containsKey(key), isTrue, reason: key);
        expect(sent.single[key], isNull, reason: key);
      }
    });

    testWidgets('does not send setProps when the configuration is equal', (
      tester,
    ) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subjectWith(styled));
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(
        subjectWith(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1000,
            currency: 'EUR',
            style: KlarnaMessagingPlacementStyle(
              textAlignment: KlarnaMessagingTextAlignment.center,
              badgeAlignment: KlarnaMessagingBadgeAlignment.end,
              fontAsset: 'assets/fonts/Brand.ttf',
              fontSize: 18,
              textColor: Color(0xFF112233),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(sent, isEmpty);
    });

    Widget subjectIn(
      TextDirection direction, [
      KlarnaMessagingPlacementConfiguration configuration = configuration,
    ]) =>
        Directionality(
          textDirection: direction,
          child: Center(
            child: KlarnaMessagingPlacementView(
              instance: klarna,
              configuration: configuration,
            ),
          ),
        );

    testWidgets('sends the layout direction', (tester) async {
      final params = <Map<dynamic, dynamic>>[];
      captureViewIds(sentParams: params);

      await tester.pumpWidget(subjectIn(TextDirection.rtl));

      expect(params.last['layoutDirection'], 'rtl');
    });

    testWidgets(
        'sends a new layout direction through setProps and waits for the '
        'new height', (tester) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subjectIn(TextDirection.ltr));
      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 120);
      await tester.pump();
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(subjectIn(TextDirection.rtl));
      await tester.pump();

      expect(sent, hasLength(1));
      expect(sent.single['layoutDirection'], 'rtl');
      expect(laidOutHeight(tester), 60);
    });

    testWidgets(
        'treats an empty style like no style, so the height is kept '
        'and nothing is sent', (tester) async {
      final viewIds = captureViewIds();
      await tester.pumpWidget(subject());
      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 120);
      await tester.pump();
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(
        subjectWith(
          const KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: 1000,
            currency: 'EUR',
            style: KlarnaMessagingPlacementStyle(),
          ),
        ),
      );
      await tester.pump();

      expect(sent, isEmpty);
      expect(laidOutHeight(tester), 120);
    });

    for (final size in [double.nan, double.infinity, 0.0, -4.0]) {
      testWidgets('sends the font size $size as unset', (tester) async {
        final params = <Map<dynamic, dynamic>>[];
        captureViewIds(sentParams: params);

        await tester.pumpWidget(
          subjectWith(
            KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
              amount: 1000,
              currency: 'EUR',
              style: KlarnaMessagingPlacementStyle(fontSize: size),
            ),
          ),
        );

        expect(params.last.containsKey('fontSize'), isTrue);
        expect(params.last['fontSize'], isNull);
      });
    }

    testWidgets(
        'does not send setProps or reset the height when a NaN font size '
        'is rebuilt', (tester) async {
      Widget nanSubject() => subjectWith(
            KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
              amount: 1000,
              currency: 'EUR',
              style: KlarnaMessagingPlacementStyle(fontSize: double.nan),
            ),
          );
      final viewIds = captureViewIds();
      await tester.pumpWidget(nanSubject());
      KlarnaMessagingEventDispatcher.instance.onResized(viewIds.last, 120);
      await tester.pump();
      final sent = captureSetProps(viewIds.last);

      await tester.pumpWidget(nanSubject());
      await tester.pump();

      expect(sent, isEmpty);
      expect(laidOutHeight(tester), 120);
    });
  });
}
