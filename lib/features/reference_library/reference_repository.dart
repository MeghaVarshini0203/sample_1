import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import 'reference_model.dart';

/// Supplies curated offline ATM safety references, RBI resources, and official contacts.
class ReferenceRepository {
  const ReferenceRepository();

  List<ReferenceEntry> getEntries() {
    return const [
      ReferenceEntry(
        id: 'ref_atm_checklist',
        title: 'ATM Pre-Use Inspection Checklist',
        description:
            'Inspect the card slot, keypad, and booth lighting before inserting your debit card.',
        category: ReferenceCategory.atmSafety,
        icon: AppIcons.safety,
        route: AppRoutes.safety,
      ),
      ReferenceEntry(
        id: 'ref_pin_protection',
        title: 'PIN & Card Handling Standards',
        description:
            'Always shield the keypad with your free hand and never share your PIN or OTP.',
        category: ReferenceCategory.atmSafety,
        icon: Icons.pin_outlined,
        route: AppRoutes.learningGuide,
      ),
      ReferenceEntry(
        id: 'ref_rbi_tat',
        title: 'RBI T+5 Failed ATM Reversal Rule',
        description:
            'Failed ATM debits must be auto-reversed within 5 calendar days (₹100/day delay compensation).',
        category: ReferenceCategory.customerRights,
        icon: AppIcons.rights,
        resourceValue:
            'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11693',
        route: AppRoutes.rights,
      ),
      ReferenceEntry(
        id: 'ref_rbi_liability',
        title: 'RBI Zero & Limited Customer Liability',
        description:
            'Prompt reporting within 3 working days protects customers against unauthorized third-party fraud.',
        category: ReferenceCategory.customerRights,
        icon: Icons.verified_user_outlined,
        resourceValue:
            'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        route: AppRoutes.rights,
      ),
      ReferenceEntry(
        id: 'ref_rbi_cms',
        title: 'RBI Complaint Management System (CMS)',
        description:
            'Official RBI Integrated Ombudsman portal for escalating unresolved bank disputes after 30 days.',
        category: ReferenceCategory.bankingResources,
        icon: Icons.account_balance_outlined,
        resourceValue: 'https://cms.rbi.org.in',
      ),
      ReferenceEntry(
        id: 'ref_npci',
        title: 'NPCI Official ATM & RuPay Resources',
        description:
            'National Payments Corporation of India guidelines for ATM networks and card security.',
        category: ReferenceCategory.bankingResources,
        icon: Icons.credit_card_outlined,
        resourceValue: 'https://www.npci.org.in',
      ),
      ReferenceEntry(
        id: 'ref_cybercrime_portal',
        title: 'National Cyber Crime Reporting Portal',
        description:
            'Official Government of India portal to report ATM, card, and digital banking fraud.',
        category: ReferenceCategory.emergencyReporting,
        icon: Icons.public_outlined,
        resourceValue: 'https://cybercrime.gov.in',
        route: AppRoutes.emergency,
      ),
      ReferenceEntry(
        id: 'ref_helpline_1930',
        title: 'National Cyber Crime Helpline — 1930',
        description:
            '24x7 toll-free financial fraud reporting helpline across India.',
        category: ReferenceCategory.usefulContacts,
        icon: Icons.phone_in_talk_outlined,
        resourceValue: '1930',
      ),
      ReferenceEntry(
        id: 'ref_helpline_14448',
        title: 'RBI Ombudsman Contact — 14448',
        description:
            'Toll-free RBI grievance assistance helpline for banking complaints.',
        category: ReferenceCategory.usefulContacts,
        icon: Icons.support_agent_outlined,
        resourceValue: '14448',
      ),
      ReferenceEntry(
        id: 'ref_helpline_112',
        title: 'National Emergency Number — 112',
        description:
            'Immediate police and emergency assistance for physical threats at ATM kiosks.',
        category: ReferenceCategory.usefulContacts,
        icon: Icons.local_police_outlined,
        resourceValue: '112',
      ),
    ];
  }
}
