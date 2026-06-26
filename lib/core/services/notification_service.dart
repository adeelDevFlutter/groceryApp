class NotificationPrefs {
  final bool orderUpdates;     // recommend defaulting true, discourage turning off
  final bool promotions;
  final bool backInStock;
  final bool cartReminders;

  NotificationPrefs({
    this.orderUpdates = true,
    this.promotions = true,
    this.backInStock = true,
    this.cartReminders = false, // off by default — less essential, more annoying
  });

  Map<String, dynamic> toMap() => {
    'orderUpdates': orderUpdates,
    'promotions': promotions,
    'backInStock': backInStock,
    'cartReminders': cartReminders,
  };

  factory NotificationPrefs.fromMap(Map<String, dynamic> map) => NotificationPrefs(
    orderUpdates: map['orderUpdates'] ?? true,
    promotions: map['promotions'] ?? true,
    backInStock: map['backInStock'] ?? true,
    cartReminders: map['cartReminders'] ?? false,
  );
}