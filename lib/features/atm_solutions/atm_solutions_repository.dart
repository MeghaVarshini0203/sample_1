import 'package:material_ui/material_ui.dart';
import 'atm_problem_model.dart';

/// Supplies step-by-step recovery guidance for 6 common ATM problems.
class AtmSolutionsRepository {
  const AtmSolutionsRepository();

  List<AtmProblem> getProblems() {
    return const [
      AtmProblem(
        id: 'solution_cash_not_received',
        title: '1. Cash Not Received (Account Debited)',
        summary: 'ATM did not dispense cash but SMS shows a debit from your account.',
        urgency: 'Action Needed',
        immediateSteps: [
          'Wait 30–60 seconds near the machine to ensure cash does not dispense late',
          'Press Cancel and confirm the screen returns to the home/welcome state',
          'Check the cash dispenser shutter to verify no notes are stuck inside',
        ],
        nextSteps: [
          'Keep the printed slip or screenshot the SMS debit alert',
          'If not auto-reversed within 24 hours, file a failed-ATM complaint with your bank',
          'Track the RBI T+5 calendar day auto-reversal window (₹100/day penalty after T+5)',
        ],
        evidenceToKeep: [
          'ATM Terminal ID (sticker on machine)',
          'Date, exact time, and requested amount',
          'Transaction Reference / RRN from SMS alert',
        ],
        icon: Icons.money_off_csred_outlined,
      ),
      AtmProblem(
        id: 'solution_incorrect_amount',
        title: '2. Incorrect Amount Dispensed',
        summary: 'ATM dispensed less cash than requested while debiting the full amount.',
        urgency: 'Action Needed',
        immediateSteps: [
          'Count the dispensed notes clearly in front of the ATM CCTV camera',
          'Hold the notes briefly toward the overhead camera if a shortfall is visible',
          'Do not accept help from strangers inside the booth',
        ],
        nextSteps: [
          'Report the partial-dispense dispute immediately to your card-issuing bank',
          'Provide the exact amount requested vs. amount received',
          'Banks reconcile ATM cash cassettes against machine logs to refund the difference',
        ],
        evidenceToKeep: [
          'Printed ATM receipt showing requested amount',
          'Exact denominations and count of notes received',
          'ATM location, Terminal ID, and timestamp',
        ],
        icon: Icons.calculate_outlined,
      ),
      AtmProblem(
        id: 'solution_card_retained',
        title: '3. Card Retained by ATM',
        summary: 'The ATM swallowed or failed to eject your debit card.',
        urgency: 'Urgent',
        immediateSteps: [
          'Wait 1–2 minutes and press Cancel to check if the machine resets and ejects the card',
          'Do not leave the booth if anyone suspicious is watching or offering help',
          'Never re-enter your PIN if a stranger asks you to test the keypad',
        ],
        nextSteps: [
          'Immediately freeze or permanently block the card via your official banking app or helpline',
          'If the ATM is inside an open bank branch, inform the branch manager right away',
          'Request a replacement card if the ATM is off-site or unmonitored',
        ],
        evidenceToKeep: [
          'ATM Terminal ID and bank name on the kiosk',
          'Time of retention and card block reference number',
          'Branch staff name if reported in person',
        ],
        icon: Icons.credit_card_off_outlined,
      ),
      AtmProblem(
        id: 'solution_failed_txn',
        title: '4. Failed or Timed-Out Transactions',
        summary: 'Screen freezes, power drops, or shows an error code mid-transaction.',
        urgency: 'Verify Balance',
        immediateSteps: [
          'Press Cancel once and wait for the session to close cleanly',
          'Check that your card is returned before stepping away',
          'Avoid retrying multiple times on the same faulty machine',
        ],
        nextSteps: [
          'Check your mini-statement or mobile banking app to confirm whether a debit occurred',
          'Use another well-lit bank-branch ATM if you still need cash',
          'Log a dispute with your bank if a failed attempt still shows as debited',
        ],
        evidenceToKeep: [
          'Error code or screen message if visible',
          'SMS alert or app transaction status',
          'ATM Terminal ID and time',
        ],
        icon: Icons.sync_problem_outlined,
      ),
      AtmProblem(
        id: 'solution_suspicious_activity',
        title: '5. Suspicious ATM Activity',
        summary: 'Loose card slot, strange attachments, or someone loitering nearby.',
        urgency: 'Urgent',
        immediateSteps: [
          'Stop immediately and do not insert your card or enter your PIN',
          'Do not touch or pull off any suspected skimming device yourself',
          'Leave the booth calmly and move to a safe, well-lit public place',
        ],
        nextSteps: [
          'Call your bank’s official helpline to report the compromised ATM location',
          'If you already inserted your card, block it immediately and change your PIN',
          'Alert local police or bank security if someone is actively tampering with the kiosk',
        ],
        evidenceToKeep: [
          'Exact ATM address / landmark and Terminal ID',
          'Time of observation',
          'Description of the issue reported to the bank',
        ],
        icon: Icons.report_gmailerrorred_outlined,
      ),
      AtmProblem(
        id: 'solution_unauthorized_txn',
        title: '6. Unauthorized Transactions',
        summary: 'Withdrawal or debit alert received for a transaction you did not make.',
        urgency: 'Critical',
        immediateSteps: [
          'Freeze or hotlist your card immediately via your bank app or toll-free number',
          'Disable international/ATM channels temporarily in card controls if available',
          'Do not click links or share OTPs with anyone calling about the alert',
        ],
        nextSteps: [
          'Report the unauthorized debit to your bank within 3 working days for zero-liability protection',
          'Report cyber financial fraud immediately at 1930 or cybercrime.gov.in',
          'Collect the bank complaint number and follow up for shadow reversal within 10 working days',
        ],
        evidenceToKeep: [
          'SMS/email debit alerts with exact amount and time',
          'Bank card-block & dispute reference numbers',
          '1930 / Cybercrime acknowledgment number',
        ],
        icon: Icons.gpp_bad_outlined,
      ),
    ];
  }
}
