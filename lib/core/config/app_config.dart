/// Centralized configuration for free-tier integrations used by AquaMart.
///
/// Replace placeholder keys with your own free-tier credentials before
/// building the final release or recording the demo.
class AppConfig {
  const AppConfig._();

  // Razorpay Test Mode (https://dashboard.razorpay.com -> Settings -> API Keys)
  // Any key starting with `rzp_test_` works without KYC/documents.
  static const String razorpayTestKey = 'rzp_test_YourTestKeyHere';
  static bool get hasLiveRazorpayTestKey =>
      razorpayTestKey.startsWith('rzp_test_') &&
      !razorpayTestKey.contains('YourTestKeyHere');

  // EmailJS Free Tier (https://www.emailjs.com)
  static const String emailJsServiceId = 'YOUR_EMAILJS_SERVICE_ID';
  static const String emailJsTemplateId = 'YOUR_EMAILJS_TEMPLATE_ID';
  static const String emailJsPublicKey = 'YOUR_EMAILJS_PUBLIC_KEY';
  static bool get hasEmailJsConfig =>
      !emailJsServiceId.startsWith('YOUR_') &&
      !emailJsTemplateId.startsWith('YOUR_') &&
      !emailJsPublicKey.startsWith('YOUR_');

  // TextBee Free Android SMS Gateway (https://textbee.dev)
  static const String textBeeDeviceId = 'YOUR_TEXTBEE_DEVICE_ID';
  static const String textBeeApiKey = 'YOUR_TEXTBEE_API_KEY';
  static bool get hasTextBeeConfig =>
      !textBeeDeviceId.startsWith('YOUR_') && !textBeeApiKey.startsWith('YOUR_');

  // OpenStreetMap Nominatim (free, zero API key; requires descriptive User-Agent)
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmUserAgent = 'com.aqua.aquamart/1.0';
}
