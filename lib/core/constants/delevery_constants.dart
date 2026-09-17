/// Centralized delivery-related constants.
///
/// Update here, and the change propagates everywhere:
/// cart, checkout, voice agent, order placement, admin panel.
class DeliveryConstants {
  /// Flat delivery charge (PKR).
  static const double deliveryCharge = 100.0;

  /// Delivery is currently limited to Bahawalpur only.
  static const String deliveryCity = 'Bahawalpur';

  /// Free delivery threshold (set to 0 to disable).
  /// Example: if orders above Rs 2000 get free delivery,
  /// set this to 2000.0
  static const double freeDeliveryThreshold = 0.0;

  /// Calculate the effective delivery charge for a given subtotal.
  static double calculate(double subtotal) {
    if (freeDeliveryThreshold > 0 && subtotal >= freeDeliveryThreshold) {
      return 0.0;
    }
    return deliveryCharge;
  }
}