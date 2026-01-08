import 'package:intl/intl.dart';

class AppUtils {
  // Format price to FCFA with thousands separator
  static String formatPrice(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: 'FCFA',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // Validate Email
  static bool isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
  }

  // Validate Phone Number (Common West African formats)
  static bool isValidPhoneNumber(String phone) {
    // Regex for 8 to 15 digits
    return RegExp(r"^\+?[0-9]{8,15}$").hasMatch(phone);
  }

  // Helper for Hero tags to avoid conflicts
  static String productHeroTag(String productId, {String suffix = ''}) {
    return 'product_$productId$suffix';
  }

  // --- Responsiveness Helpers ---

  // Get number of columns for grids based on screen width
  static int getGridCrossAxisCount(double width) {
    if (width < 340) return 1; // Very small phones (iPhone SE 1st gen)
    if (width < 600) return 2; // Normal phones
    if (width < 900) return 3; // Tablets
    return 4; // Desktops/Large tablets
  }

  // Get child aspect ratio for product grids
  static double getGridChildAspectRatio(double width) {
    if (width < 340) return 0.8; // Larger height for single column
    if (width < 400) return 0.6; // Slightly more compressed for small-mid phones
    return 0.65; // Standard aspect ratio
  }

  // Determine if the device is a "small" phone
  static bool isSmallPhone(double width) {
    return width < 360;
  }
}
