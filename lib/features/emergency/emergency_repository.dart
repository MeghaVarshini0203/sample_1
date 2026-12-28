import 'package:material_ui/material_ui.dart';
import 'emergency_guide_model.dart';

/// Supplies emergency response scenarios and official Indian reporting contacts.
class EmergencyRepository {
  const EmergencyRepository();

  List<OfficialHelpline> getHelplines() {
    return const [
      OfficialHelpline(
        title: 'National Cyber Crime Helpline (India)',
        contactValue: '1930',
        description: '24x7 toll-free helpline for immediate financial & ATM fraud reporting.',
        icon: Icons.phone_in_talk_outlined,
      ),
      OfficialHelpline(
        title: 'National Cyber Crime Portal',
        contactValue: 'https://cybercrime.gov.in',
        description: 'Official Government of India portal to file cyber & card fraud complaints.',
        icon: Icons.public_outlined,
      ),
      OfficialHelpline(
        title: 'National Emergency Helpline',
        contactValue: '112',
        description: 'Call immediately if you face physical danger or active tampering at a kiosk.',
        icon: Icons.local_police_outlined,
      ),
      OfficialHelpline(
        title: 'RBI Complaint & Ombudsman Helpline',
        contactValue: '14448 / https://cms.rbi.org.in',
        description: 'Escalate unresolved bank complaints after 30 days.',
        icon: Icons.account_balance_outlined,
      ),
    ];
  }

  List<EmergencyScenario> getScenarios() {
    return const [
      EmergencyScenario(
        id: 'emg_suspected_fraud',
        title: '1. Suspected ATM Fraud',
        summary: 'Skimmer suspected, PIN possibly compromised, or suspicious alert received.',
        actions: [
          'Freeze or hotlist your card immediately via your bank’s official app or toll-free number',
          'Do not enter your PIN again on the same ATM',
          'Call 1930 immediately if money was debited fraudulently',
        ],
        icon: Icons.warning_amber_rounded,
      ),
      EmergencyScenario(
        id: 'emg_lost_card',
        title: '2. Lost or Stolen Card',
        summary: 'Debit card misplaced, dropped, or retained inside an unmonitored ATM.',
        actions: [
          'Block the card permanently in your official banking app or via your bank’s 24x7 helpline',
          'Disable ATM, POS, and online card channels immediately',
          'Save the bank’s card-block reference number and request a replacement card',
        ],
        icon: Icons.credit_card_off_outlined,
      ),
      EmergencyScenario(
        id: 'emg_suspicious_activity',
        title: '3. Suspicious Activity at Kiosk',
        summary: 'Loose slot, hidden camera, or strangers pressuring you inside the booth.',
        actions: [
          'Press Cancel, retrieve your card if safe, and exit the booth calmly',
          'Move to a crowded, well-lit location before checking your phone',
          'Call 112 if threatened and report the ATM Terminal ID to your bank',
        ],
        icon: Icons.visibility_off_outlined,
      ),
      EmergencyScenario(
        id: 'emg_unauthorized_txn',
        title: '4. Unauthorized Transactions',
        summary: 'Debit alert for a withdrawal or purchase you did not authorize.',
        actions: [
          'Block the card immediately and report to your bank within 3 working days for zero liability',
          'Dial 1930 or file on cybercrime.gov.in as soon as possible to freeze fraudulent transfers',
          'Note the Transaction ID / RRN and bank complaint number',
        ],
        icon: Icons.gpp_bad_outlined,
      ),
      EmergencyScenario(
        id: 'emg_contacting_banks',
        title: '5. Reporting & Contacting Your Bank',
        summary: 'Use only official bank numbers and keep complete dispute records.',
        actions: [
          'Call only the toll-free number printed on your card back, passbook, or official bank app',
          'Never search random helpline numbers online or share PINs, OTPs, or CVVs with callers',
          'Escalate to the bank’s Nodal Officer or RBI CMS (cms.rbi.org.in) if unresolved after 30 days',
        ],
        icon: Icons.support_agent_outlined,
      ),
    ];
  }
}
