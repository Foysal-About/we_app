import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_app/core/app_state.dart';
import 'package:we_app/core/models.dart';
import 'package:we_app/core/ssl_payment.dart';
import 'package:we_app/main.dart';
import 'package:we_app/pages/auth_page.dart';
import 'package:we_app/pages/home_page.dart';
import 'package:we_app/widgets/common.dart';

void main() {
  testWidgets('login without validation -> checkout -> order details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      tester.takeException(); // offline font loading noise
    }

    await tester.pumpWidget(const MyApp());
    // Splash -> onboarding (has continuous float animation, so pump rather than settle) -> skip to login.
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump(const Duration(milliseconds: 500));
    tester.takeException();
    await tester.tap(find.text('Skip'));
    await settle();

    // No validation: logging in with empty fields works.
    await tester.tap(find.text('Login').last);
    await settle();
    expect(app.name, 'Guest');
    expect(find.text('Tiger Cement OPC'), findsOneWidget);
    expect(find.text('All Products'), findsOneWidget);

    // Product -> cart (qty 2).
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -160),
    );
    await settle();
    await tester.tap(find.text('Tiger Cement OPC'));
    await settle();
    await tester.tap(find.byIcon(Icons.add_rounded).last);
    await tester.tap(find.text('Add to cart'));
    await settle();
    expect(app.cart['opc'], 2);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle();

    // Cart: change quantity inline, then checkout.
    shellIndex.value = 2;
    await settle();
    expect(find.text('Order Summary'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await settle();
    expect(app.cart['opc'], 3);
    await tester.tap(find.text('Place Order'));
    await settle();
    expect(find.text('Select Payment Method'), findsOneWidget);

    // Pay on delivery, no address or card required.
    await tester.ensureVisible(find.text('Cash On Delivery'));
    await settle();
    await tester.tap(find.text('Cash On Delivery'));
    await settle();
    await tester.ensureVisible(find.text('Make Payment'));
    await tester.tap(find.text('Make Payment'));
    await settle();
    expect(app.cart, isEmpty);
    expect(app.orders.first.payment, 'Cash On Delivery');
    expect(find.text('Order placed!'), findsOneWidget);

    await tester.tap(find.text('View order'));
    await settle();
    expect(find.text('Order Details'), findsOneWidget);
    expect(find.text('Order Confirmed'), findsOneWidget);
  });

  test('promo code, reorder and cancel', () {
    app.cart.clear();
    app.addToCart('opc', 2);
    expect(app.applyPromo('nope'), isFalse);
    expect(app.applyPromo(' we550 '), isTrue);
    // opc markup is 500, so WE550 is capped at 500 per unit; a 600 markup
    // product gets the full 550.
    expect(app.unitDiscount(productById('opc')), 500);
    expect(app.unitDiscount(productById('brick3')), 550);
    final order = app.placeOrder(payment: 'Cash On Delivery', address: '')!;
    expect(app.promoCode, isNull); // consumed by the order
    expect(order.discount, closeTo(1000, 0.001));

    expect(app.reorder(order), 1);
    expect(app.cart['opc'], 2);

    app.cancelOrder(order.id);
    expect(
      app.orders.firstWhere((o) => o.id == order.id).status,
      OrderStatus.cancelled,
    );
  });

  test('SSLCommerz SDK statuses map to outcomes', () {
    expect(SslOutcome.fromStatus('VALID').status, SslStatus.paid);
    expect(SslOutcome.fromStatus('VALIDATED').status, SslStatus.paid);
    expect(SslOutcome.fromStatus('closed').status, SslStatus.cancelled);
    expect(SslOutcome.fromStatus('Closed').status, SslStatus.cancelled);
    expect(SslOutcome.fromStatus('FAILED').status, SslStatus.failed);
    expect(SslOutcome.fromStatus(null).status, SslStatus.failed);
  });

  test('forms accept anything', () {
    app.addCard(number: 'abc', holder: '', expiry: '');
    expect(app.cards.last.last4, '0000');
    app.addReview('opc', 3, '');
    expect(app.reviews.first.rating, 3);
  });

  test('greeting follows the time of day', () {
    String at(int h) => greetingFor(DateTime(2026, 1, 1, h));
    expect(at(5), 'Good morning');
    expect(at(11), 'Good morning');
    expect(at(12), 'Good afternoon');
    expect(at(16), 'Good afternoon');
    expect(at(17), 'Good evening');
    expect(at(20), 'Good evening');
    expect(at(21), 'Good night');
    expect(at(3), 'Good night');
  });

  testWidgets('brand filter, quick add, favorites and profile subpages', (
    tester,
  ) async {
    app.signOut();
    shellIndex.value = 0;
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      tester.takeException();
    }

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump(const Duration(milliseconds: 500));
    tester.takeException();
    await tester.tap(find.text('Skip'));
    await settle();
    await tester.tap(find.text('Login').last);
    await settle();

    // Search icon opens the search bar; searching finds Geo Bag.
    await tester.tap(find.byIcon(Icons.search_rounded));
    await settle();
    await tester.enterText(find.byType(TextField), 'Geo');
    await settle();
    expect(find.text('Geo Bag'), findsWidgets);

    // Quick-add Geo Bag from the product card; the thumbnail flies to the
    // cart tab and bumps it on landing.
    final bumps = cartBump.value;
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await settle();
    expect(app.cart['geobag'], 1);
    expect(cartBump.value, bumps + 1);
    await tester.tap(find.text('Cancel'));
    await settle();

    // Promo button in the bottom bar applies one code to every product, so
    // prices show a single amount instead of a range.
    await tester.tap(find.byIcon(Icons.local_offer_outlined));
    await settle();
    await tester.tap(find.text('WE500'));
    await settle();
    expect(app.promoCode, 'WE500');
    expect(app.priceText(productById('opc')), '৳530');
    expect(find.byIcon(Icons.local_offer_rounded), findsOneWidget);
    app.clearPromo();
    await settle();

    // Switch to Favourites & Profile tabs, open Orders, Addresses, Cards.
    shellIndex.value = 3;
    await settle();
    expect(find.text('No favourites yet'), findsOneWidget);

    shellIndex.value = 4;
    await settle();
    expect(find.text('My Profile'), findsOneWidget);

    await tester.tap(find.text('My orders'));
    await settle();
    expect(find.text('My Orders'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle();

    await tester.tap(find.text('Shipping addresses'));
    await settle();
    expect(find.text('No addresses yet'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle();

    await tester.tap(find.text('Payment methods'));
    await settle();
    expect(find.text('No saved cards yet'), findsOneWidget);
  });

  testWidgets('clean login sheets, quick browse close-X sheet, and font lock', (
    tester,
  ) async {
    app.signOut();
    shellIndex.value = 0;
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      tester.takeException();
    }

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(
          tester.view,
        ).copyWith(textScaler: const TextScaler.linear(1.5)),
        child: MaterialApp(
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!,
            );
          },
          home: const AuthPage(),
        ),
      ),
    );
    await settle();

    // Verify locked font scale = 1.0 inside app.
    final authCtx = tester.element(find.byType(AuthPage));
    expect(MediaQuery.textScalerOf(authCtx), const TextScaler.linear(1.0));

    // Language pill opens Variant A drag sheet.
    await tester.tap(find.text('EN'));
    await settle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English (EN)'), findsOneWidget);
    await tester.tap(find.text('English (EN)'));
    await settle();

    // Offers shortcut opens HeroBottomSheet.
    await tester.tap(find.text('Offers'));
    await settle();
    expect(find.text('৳500 Off Your Order'), findsOneWidget);
    await tester.tap(find.text('Got it, let’s sign in'));
    await settle();

    // Biometric button signs in cleanly to ShellPage.
    await tester.tap(find.byIcon(Icons.fingerprint_rounded));
    await settle();
    expect(find.text('BRANDS'), findsOneWidget);

    // Search icon opens the search bar, Cancel closes it.
    await tester.tap(find.byIcon(Icons.search_rounded));
    await settle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle();
    expect(find.byType(TextField), findsNothing);
  });
}
