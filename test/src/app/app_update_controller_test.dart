import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/app/index.dart';

import 'app_update_source_fake.dart';

void main() {
  group('AppUpdateController', () {
    late AppUpdateSourceFake source;
    late AppUpdateController controller;

    tearDown(() {
      controller.dispose();
    });

    group('given no update initially', () {
      setUp(() {
        source = AppUpdateSourceFake();
        controller = AppUpdateController(source: source);
      });

      test('starts with update unavailable and banner hidden', () {
        expect(controller.updateAvailable, isFalse);
        expect(controller.dismissed, isFalse);
        expect(controller.bannerVisible, isFalse);
      });

      test('ignores applyUpdate while no update is available', () {
        controller.applyUpdate();

        expect(source.applyUpdateCallCount, 0);
      });

      test('shows banner and notifies listeners when an update arrives', () {
        var notifications = 0;
        controller.addListener(() => notifications += 1);

        source.notifyUpdateAvailable();

        expect(controller.updateAvailable, isTrue);
        expect(controller.bannerVisible, isTrue);
        expect(notifications, 1);
      });

      test('unsubscribes from source on dispose', () {
        expect(source.hasSubscribers, isTrue);

        controller.dispose();

        expect(source.hasSubscribers, isFalse);
        controller = AppUpdateController(source: AppUpdateSourceFake());
      });
    });

    group('given an update is available', () {
      setUp(() {
        source = AppUpdateSourceFake(updateAvailable: true);
        controller = AppUpdateController(source: source);
      });

      test('shows banner immediately', () {
        expect(controller.updateAvailable, isTrue);
        expect(controller.bannerVisible, isTrue);
      });

      test('hides banner when dismissed', () {
        var notifications = 0;
        controller.addListener(() => notifications += 1);

        controller.dismiss();
        controller.dismiss();

        expect(controller.dismissed, isTrue);
        expect(controller.bannerVisible, isFalse);
        expect(notifications, 1);
      });

      test('delegates applyUpdate to source', () {
        controller.applyUpdate();

        expect(source.applyUpdateCallCount, 1);
      });
    });
  });
}
