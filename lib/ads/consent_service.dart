import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class ConsentService {
  /// Requests consent info update. Must be called on every app launch.
  /// Returns true if ads can be requested.
  static Future<bool> requestConsentAndCheck() async {
    final completer = Completer<bool>();

    final params = ConsentRequestParameters();

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        // Callback when update succeeds
        final canRequest = await ConsentInformation.instance.canRequestAds();
        debugPrint('📋 Consent info updated. canRequestAds=$canRequest');
        if (!completer.isCompleted) completer.complete(canRequest);
      },
      (error) {
        debugPrint('❌ Consent info update failed: ${error.message}');
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    return completer.future;
  }

  /// Shows the consent form if required. Call after requestConsentAndCheck.
  static Future<void> showFormIfRequired() async {
    await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
      if (formError != null) {
        debugPrint('⚠️ Consent form error: ${formError.message}');
      } else {
        debugPrint('✅ Consent form flow complete');
      }
    });
  }

  /// Returns true if the user is in a region where a privacy options
  /// entry point is required (EEA/UK).
  static Future<bool> isPrivacyOptionsRequired() async {
    final status = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  /// Opens the privacy options form. Only meaningful if
  /// isPrivacyOptionsRequired() returns true.
  static Future<void> showPrivacyOptionsForm() async {
    await ConsentForm.showPrivacyOptionsForm((formError) {
      if (formError != null) {
        debugPrint('⚠️ Privacy options form error: ${formError.message}');
      }
    });
  }
}
