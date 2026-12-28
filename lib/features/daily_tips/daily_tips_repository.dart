import 'package:material_ui/material_ui.dart';
import 'daily_tip_model.dart';

/// Supplies today's featured tip and categorized previous ATM safety tips.
class DailyTipsRepository {
  const DailyTipsRepository();

  DailyTip getTodaysTip() => getAllTips().first;

  List<DailyTip> getAllTips() {
    return const [
      DailyTip(
        id: 'tip_slot_check',
        title: 'Inspect the Card Slot',
        message:
            'Always tug gently on the card reader slot before inserting your card to detect loose skimmers.',
        category: TipCategory.fraudPrevention,
        dayLabel: 'Today',
        icon: Icons.scanner_outlined,
      ),
      DailyTip(
        id: 'tip_shield_pin',
        title: 'Shield Your PIN',
        message:
            'Shield the ATM keypad with your free hand every time you enter your PIN, even when alone.',
        category: TipCategory.pinPrivacy,
        dayLabel: 'Yesterday',
        icon: Icons.pin_outlined,
      ),
      DailyTip(
        id: 'tip_no_strangers',
        title: 'Decline Stranger Help',
        message:
            'Never accept assistance from strangers inside an ATM booth or share your PIN or OTP.',
        category: TipCategory.fraudPrevention,
        dayLabel: '2 Days Ago',
        icon: Icons.person_off_outlined,
      ),
      DailyTip(
        id: 'tip_sms_alerts',
        title: 'Enable Instant Alerts',
        message:
            'Enable instant SMS and banking app alerts so unauthorized withdrawals are caught immediately.',
        category: TipCategory.postTransaction,
        dayLabel: '3 Days Ago',
        icon: Icons.notifications_active_outlined,
      ),
      DailyTip(
        id: 'tip_branch_atm',
        title: 'Prefer Branch ATMs at Night',
        message:
            'Use well-lit ATMs attached to bank branches or busy public areas rather than isolated kiosks.',
        category: TipCategory.cardSecurity,
        dayLabel: '4 Days Ago',
        icon: Icons.location_city_outlined,
      ),
      DailyTip(
        id: 'tip_press_cancel',
        title: 'Press Cancel Before Leaving',
        message:
            'Wait for the welcome screen to return, press Cancel, and verify your card has your name on it.',
        category: TipCategory.postTransaction,
        dayLabel: '5 Days Ago',
        icon: Icons.task_alt_rounded,
      ),
      DailyTip(
        id: 'tip_unique_pin',
        title: 'Avoid Predictable PINs',
        message:
            'Never use birthdays, phone digits, or repeated numbers like 1111 as your ATM PIN.',
        category: TipCategory.pinPrivacy,
        dayLabel: '6 Days Ago',
        icon: Icons.lock_outline_rounded,
      ),
    ];
  }
}
