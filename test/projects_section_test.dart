import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resume_master5/presentation/pages/home/sections/projects_section.dart';
import 'package:resume_master5/presentation/widgets/project_item.dart';
import 'package:resume_master5/values/strings.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  Future<void> pumpProjectsSection(
    WidgetTester tester, {
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectsSection(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void verifyProjectItemsAspectRatio(
    WidgetTester tester, {
    required double expectedAspectRatio,
  }) {
    final projectItemFinders = find.byType(ProjectItem);
    expect(projectItemFinders, findsWidgets);

    for (final element in projectItemFinders.evaluate()) {
      final ProjectItem item = element.widget as ProjectItem;
      final double actualRatio = item.width / item.height;
      expect(actualRatio, closeTo(expectedAspectRatio, 0.001));
      expect(item.width, greaterThan(0));
      expect(item.height, greaterThan(0));
    }

    final imageFinders = find.descendant(
      of: projectItemFinders,
      matching: find.byType(Image),
    );
    expect(imageFinders, findsWidgets);
    for (final element in imageFinders.evaluate()) {
      final Image image = element.widget as Image;
      expect(image.fit, BoxFit.contain);
    }
  }

  testWidgets(
    'ProjectsSection preserves natural aspect ratio across all viewports and tabs',
    (WidgetTester tester) async {
      const List<Size> viewportSizes = [
        Size(320, 568),
        Size(375, 667),
        Size(600, 800),
        Size(850, 800),
        Size(1280, 720),
        Size(1440, 900),
        Size(1920, 1080),
      ];

      final Map<String, double> tabExpectedRatios = {
        StringConst.ALL: ProjectData.defaultScreenshotAspectRatio,
        StringConst.BRANDING: 1.0,
        StringConst.HEALTHEEK_DOC: ProjectData.defaultScreenshotAspectRatio,
        StringConst.NTIKPAY: ProjectData.defaultScreenshotAspectRatio,
        StringConst.EVENTBOOKING: ProjectData.defaultScreenshotAspectRatio,
      };

      for (final size in viewportSizes) {
        await pumpProjectsSection(tester, size: size);

        for (final entry in tabExpectedRatios.entries) {
          final categoryFinder = find.byWidgetPredicate(
            (widget) =>
                widget is ProjectCategory && widget.title == entry.key,
          );
          expect(categoryFinder, findsOneWidget);
          await tester.ensureVisible(categoryFinder);
          await tester.tap(categoryFinder);
          await tester.pumpAndSettle();

          verifyProjectItemsAspectRatio(
            tester,
            expectedAspectRatio: entry.value,
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'ProjectItem hover banner renders without overflow on narrow screens',
    (WidgetTester tester) async {
      await pumpProjectsSection(tester, size: const Size(500, 800));

      final healtheekTab = find.byWidgetPredicate(
        (widget) =>
            widget is ProjectCategory &&
            widget.title == StringConst.HEALTHEEK_DOC,
      );
      await tester.tap(healtheekTab);
      await tester.pumpAndSettle();

      final firstProject = find.byType(ProjectItem).first;
      await tester.ensureVisible(firstProject);
      final TestGesture gesture =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      await gesture.moveTo(tester.getCenter(firstProject));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
