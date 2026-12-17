import 'package:auto_route/src/router/controller/routing_controller.dart';
import 'package:auto_route/src/router/widgets/auto_page_view.dart';
import 'package:auto_route/src/router/widgets/eager_page_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../main_router.dart';
import '../router_test_utils.dart';
import 'router.dart';
import 'tabs_router_tests.dart';

void main() {
  runGeneralTests('PageView');
  runGeneralTests('PageView', useDefaultRoutes: true);
  late NestedTabsRouter router;
  setUp(() => router = NestedTabsRouter());

  Future<void> pumpRouter(
    WidgetTester tester, {
    bool allowImplicitScrolling = false,
  }) =>
      pumpRouterConfigApp(
        tester,
        router.config(
          deepLinkBuilder: (_) => DeepLink.single(
            TabsHostRoute(
              tabsType: 'PageView',
              allowImplicitScrolling: allowImplicitScrolling,
            ),
          ),
        ),
      );

  testWidgets(
    'allowImplicitScrolling defaults to false',
    (WidgetTester tester) async {
      await pumpRouter(tester);

      final pageView = tester.widget<AutoPageView>(find.byType(AutoPageView));
      expect(pageView.allowImplicitScrolling, isFalse);

      final eagerPageView = tester.widget<EagerPageView>(find.byType(EagerPageView));
      expect(eagerPageView.cacheExtent, 0);

      final scrollable = tester.widget<Scrollable>(find.byType(Scrollable).first);
      expect(scrollable.physics!.allowImplicitScrolling, isFalse);
    },
  );

  testWidgets(
    'allowImplicitScrolling can be enabled',
    (WidgetTester tester) async {
      await pumpRouter(tester, allowImplicitScrolling: true);

      final pageView = tester.widget<AutoPageView>(find.byType(AutoPageView));
      expect(pageView.allowImplicitScrolling, isTrue);

      final eagerPageView = tester.widget<EagerPageView>(find.byType(EagerPageView));
      expect(eagerPageView.cacheExtent, 1);

      final scrollable = tester.widget<Scrollable>(find.byType(Scrollable).first);
      expect(scrollable.physics!.allowImplicitScrolling, isTrue);
    },
  );

  testWidgets(
    'allowImplicitScrolling false does not add implicit scrolling semantics',
    (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();
      await pumpRouter(tester);
      final root = tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
      final implicitScrollNodes = <SemanticsNode>[];
      bool visit(SemanticsNode node) {
        if (node.flagsCollection.hasImplicitScrolling) {
          implicitScrollNodes.add(node);
        }
        node.visitChildren(visit);
        return true;
      }

      visit(root);
      expect(implicitScrollNodes, isEmpty);
      semantics.dispose();
    },
  );

  testWidgets(
    'allowImplicitScrolling true adds implicit scrolling semantics',
    (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();
      await pumpRouter(tester, allowImplicitScrolling: true);
      final root = tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
      final implicitScrollNodes = <SemanticsNode>[];
      bool visit(SemanticsNode node) {
        if (node.flagsCollection.hasImplicitScrolling) {
          implicitScrollNodes.add(node);
        }
        node.visitChildren(visit);
        return true;
      }

      visit(root);
      expect(implicitScrollNodes, isNotEmpty);
      semantics.dispose();
    },
  );

  testWidgets(
    'Scrolling through pages in AutoPageView should sync with active route',
    (WidgetTester tester) async {
      await pumpRouter(tester);
      final pageViewFinder = find.byType(AutoPageView);
      final scrollController = (tester.widget<AutoPageView>(pageViewFinder)).controller;
      expect(scrollController.page, 0);
      final dragOffset = scrollController.position.maxScrollExtent * .35;
      await tester.drag(pageViewFinder, Offset(-dragOffset, 0.0));
      await tester.pumpAndSettle();
      expect(scrollController.page, 1);
      expectTopPage(router, Tab2Nested1Route.name);
      expect(router.urlState.url, '/tab2');
      await tester.drag(pageViewFinder, Offset(-dragOffset, 0.0));
      await tester.pumpAndSettle();
      expect(scrollController.page, 2);
      expectTopPage(router, Tab3Nested1Route.name);
      expect(router.urlState.url, '/tab3');
    },
  );
}
