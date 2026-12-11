// lib/modules/orders/widgets/order_tracking_timeline.dart
//
// ORDER TRACKING (muse branch, Dec 2026).
//
// Khoobsurat vertical timeline — ASLI order status se chalti hai,
// koi fake progress nahi:
//   Placed → Confirmed → Preparing → On the way → Delivered
// Har step par icon + time (statusHistory se; na ho to placed ke
// liye $createdAt, current step ke liye $updatedAt). Pehle wale
// steps green tick, current step highlight, agle steps grey.
// Cancelled order par red cancelled state dikhta hai.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class OrderTrackingTimeline extends StatelessWidget {
  final OrderModel order;

  const OrderTrackingTimeline({super.key, required this.order});

  static const _stepIcons = {
    OrderStatus.pending: Icons.receipt_long_rounded,
    OrderStatus.confirmed: Icons.check_circle_outline_rounded,
    OrderStatus.preparing: Icons.restaurant_rounded,
    OrderStatus.onTheWay: Icons.delivery_dining_rounded,
    OrderStatus.delivered: Icons.home_rounded,
  };

  String _stepLabel(OrderStatus s, bool isUrdu) {
    // Localization keys hain (neeche en_us/ur_pk dekhein).
    switch (s) {
      case OrderStatus.pending:
        return 'tracking_placed'.tr;
      case OrderStatus.confirmed:
        return 'tracking_confirmed'.tr;
      case OrderStatus.preparing:
        return 'tracking_preparing'.tr;
      case OrderStatus.onTheWay:
        return 'tracking_on_the_way'.tr;
      case OrderStatus.delivered:
        return 'tracking_delivered'.tr;
      case OrderStatus.cancelled:
        return 'tracking_cancelled'.tr;
    }
  }

  String _formatTime(DateTime d) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final suffix = d.hour < 12 ? 'AM' : 'PM';
    return '${d.day} ${months[d.month]} · '
        '$hour12:${d.minute.toString().padLeft(2, '0')} $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final theme = Theme.of(context);

    // ── CANCELLED — red state, koi timeline nahi ────────
    if (order.status == OrderStatus.cancelled) {
      final cancelledAt = order.statusTime(OrderStatus.cancelled);
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.redSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'tracking_cancelled'.tr,
                    isBody: true,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                  if (cancelledAt != null)
                    AppText(
                      _formatTime(cancelledAt),
                      isCaption: true,
                      color: Colors.grey,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final steps = OrderModel.trackingSteps;
    final currentIndex = steps.indexOf(order.status);
    // Na-pehchana status (kabhi hona nahi chahiye) → sirf
    // pehla step done.
    final current = currentIndex < 0 ? 0 : currentIndex;

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _StepRow(
            status: steps[i],
            label: _stepLabel(steps[i], isUrdu),
            time: order.statusTime(steps[i]),
            formatTime: _formatTime,
            state: i < current
                ? _StepState.done
                : i == current
                    ? _StepState.current
                    : _StepState.upcoming,
            isLast: i == steps.length - 1,
            theme: theme,
          ),
        ],
      ],
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepRow extends StatelessWidget {
  final OrderStatus status;
  final String label;
  final DateTime? time;
  final String Function(DateTime) formatTime;
  final _StepState state;
  final bool isLast;
  final ThemeData theme;

  const _StepRow({
    required this.status,
    required this.label,
    required this.time,
    required this.formatTime,
    required this.state,
    required this.isLast,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepState.done;
    final isCurrent = state == _StepState.current;

    final circleColor = isDone
        ? AppColors.success
        : isCurrent
            ? AppColors.primary
            : Colors.grey.shade300;
    final iconColor = isDone || isCurrent
        ? Colors.white
        : Colors.grey.shade500;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon + connector line ────────────────────
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  isDone
                      ? Icons.check_rounded
                      : OrderTrackingTimeline._stepIcons[status] ??
                          Icons.circle_outlined,
                  color: iconColor,
                  size: 20,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: isDone
                        ? AppColors.success
                        : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // ── Label + time ─────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    label,
                    isBody: true,
                    fontWeight: isCurrent || isDone
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: isCurrent || isDone
                        ? theme.colorScheme.onSurface
                        : Colors.grey,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    time != null
                        ? formatTime(time!)
                        : isCurrent
                            ? 'tracking_now'.tr
                            : 'tracking_pending'.tr,
                    isCaption: true,
                    color: isCurrent
                        ? AppColors.primary
                        : Colors.grey,
                    fontWeight:
                        isCurrent ? FontWeight.w600 : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
