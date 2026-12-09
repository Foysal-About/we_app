import 'package:flutter/foundation.dart';
import 'package:flutter_sslcommerz/model/SSLCCustomerInfoInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCShipmentInfoInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';

import 'models.dart';

/// SSLCommerz settings, passed at build time so no real credentials live in
/// the source:
///   flutter run --dart-define=SSLC_STORE_ID=... --dart-define=SSLC_STORE_PASSWORD=...
///     --dart-define=SSLC_LIVE=true --dart-define=SSLC_IPN_URL=https://...
/// Without them the app uses SSLCommerz's public sandbox store.
abstract final class SslConfig {
  static const storeId = String.fromEnvironment(
    'SSLC_STORE_ID',
    defaultValue: 'testbox',
  );
  static const storePassword = String.fromEnvironment(
    'SSLC_STORE_PASSWORD',
    defaultValue: 'qwerty',
  );
  static const live = bool.fromEnvironment('SSLC_LIVE');
  static const ipnUrl = String.fromEnvironment('SSLC_IPN_URL');
}

enum SslStatus { paid, cancelled, failed }

class SslOutcome {
  const SslOutcome(this.status, {this.tranId, this.valId, this.method});

  /// Maps the SDK's status string ("VALID", "FAILED", "closed"/"Closed" …).
  factory SslOutcome.fromStatus(
    String? status, {
    String? tranId,
    String? valId,
    String? method,
  }) {
    final s = (status ?? '').toUpperCase();
    final st = s == 'VALID' || s == 'VALIDATED'
        ? SslStatus.paid
        : s == 'CLOSED'
        ? SslStatus.cancelled
        : SslStatus.failed;
    return SslOutcome(st, tranId: tranId, valId: valId, method: method);
  }

  final SslStatus status;
  final String? tranId;

  /// Validation id; a server must confirm it with SSLCommerz's validation API
  /// before the order is treated as paid for real.
  final String? valId;

  /// Card type / wallet used, e.g. "BKASH-BKash" or "VISA-Dutch Bangla".
  final String? method;
}

/// The SDK ships for Android and iOS only.
bool get sslSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Opens the SSLCommerz checkout (cards, bKash, Nagad, Rocket, net banking)
/// for [amount] BDT and reports how it ended.
Future<SslOutcome> payWithSslCommerz({
  required double amount,
  required int items,
  required String customerName,
  required String customerEmail,
  Address? address,
}) async {
  if (!sslSupported) return const SslOutcome(SslStatus.failed);

  final tranId = 'WE${DateTime.now().millisecondsSinceEpoch}';
  // Address lines end in "City 1234"; fall back to Dhaka when they don't.
  final tail = (address?.line.split(',').last.trim() ?? '').split(' ');
  final city = tail.length >= 2
      ? tail.sublist(0, tail.length - 1).join(' ')
      : 'Dhaka';
  final post = tail.length >= 2 ? tail.last : '1000';
  final line = address?.line ?? 'Dhaka';
  final name = address?.name ?? customerName;
  final phone = address?.phone ?? '';

  final ssl =
      Sslcommerz(
          initializer: SSLCommerzInitialization(
            store_id: SslConfig.storeId,
            store_passwd: SslConfig.storePassword,
            total_amount: amount,
            currency: SSLCurrencyType.BDT,
            tran_id: tranId,
            product_category: 'Construction materials',
            sdkType: SslConfig.live ? SSLCSdkType.LIVE : SSLCSdkType.TESTBOX,
            ipn_url: SslConfig.ipnUrl.isEmpty ? null : SslConfig.ipnUrl,
          ),
        )
        ..addCustomerInfoInitializer(
          customerInfoInitializer: SSLCCustomerInfoInitializer(
            customerName: name,
            customerEmail: customerEmail,
            customerAddress1: line,
            customerCity: city,
            customerState: city,
            customerPostCode: post,
            customerCountry: 'Bangladesh',
            customerPhone: phone,
          ),
        )
        ..addShipmentInfoInitializer(
          sslcShipmentInfoInitializer: SSLCShipmentInfoInitializer(
            shipmentMethod: 'yes',
            numOfItems: items,
            shipmentDetails: ShipmentDetails(
              shipName: name,
              shipAddress1: line,
              shipCity: city,
              shipPostCode: post,
              shipCountry: 'Bangladesh',
            ),
          ),
        );

  try {
    final r = await ssl.payNow();
    return SslOutcome.fromStatus(
      r.status,
      tranId: r.tranId ?? tranId,
      valId: r.valId,
      method: r.cardType,
    );
  } catch (_) {
    return SslOutcome(SslStatus.failed, tranId: tranId);
  }
}
