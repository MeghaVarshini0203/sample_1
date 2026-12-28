import 'package:material_ui/material_ui.dart';
import 'customer_right_model.dart';

/// Supplies 6 verified Indian banking customer rights topics with RBI source references.
class CustomerRightsRepository {
  const CustomerRightsRepository();

  List<CustomerRightTopic> getTopics() {
    return const [
      CustomerRightTopic(
        id: 'rights_failed_atm',
        title: '1. Failed ATM Transactions (T+5 Rule)',
        summary: 'Automatic reversal within 5 calendar days and ₹100/day delay compensation.',
        details:
            'Under the Reserve Bank of India (RBI) Harmonisation of Turnaround Time (TAT) framework, if your account is debited during an ATM transaction but cash is not dispensed, your bank must auto-reverse the failed debit within T+5 calendar days (where T is the transaction day).',
        keyPoints: [
          'Banks must proactively reverse failed ATM debits within T + 5 calendar days',
          'If delayed beyond T + 5 days, the bank owes ₹100 per day of delay',
          'Compensation must be credited automatically without requiring a claim',
        ],
        sourceTitle: 'RBI Circular: Harmonisation of Turnaround Time (TAT)',
        sourceDate: '20 September 2019',
        sourceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11693',
        icon: Icons.currency_rupee_rounded,
      ),
      CustomerRightTopic(
        id: 'rights_unauthorized_txn',
        title: '2. Unauthorized Transactions',
        summary: 'Zero or limited customer liability based on fault and reporting speed.',
        details:
            'RBI customer liability guidelines protect account holders against unauthorized electronic banking transactions. When fraud occurs due to third-party breach or bank-side deficiency and you report it promptly, your liability can be zero.',
        keyPoints: [
          'Zero liability if fraud is due to bank deficiency or reported within 3 working days of bank communication',
          'Limited liability applies if reported between 4 and 7 working days for third-party breaches',
          'Banks must credit the disputed amount (shadow reversal) within 10 working days of notification',
        ],
        sourceTitle: 'RBI Circular: Limiting Liability of Customers in Unauthorised Electronic Banking Transactions',
        sourceDate: '6 July 2017',
        sourceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        icon: Icons.verified_user_outlined,
      ),
      CustomerRightTopic(
        id: 'rights_complaint_procedure',
        title: '3. Complaint Procedures',
        summary: 'How to file, track, and escalate an ATM dispute with your bank.',
        details:
            'File a complaint immediately with your card-issuing bank—even if the ATM belonged to another bank. Always collect a written or SMS/email complaint reference number for tracking.',
        keyPoints: [
          'Lodge the complaint with your own card-issuing bank first (via app, branch, or toll-free helpline)',
          'Note the Complaint Reference Number, date, ATM ID, and disputed amount',
          'Escalate to the bank’s Nodal Officer if unresolved or delayed',
        ],
        sourceTitle: 'RBI Master Circular / Customer Service Guidelines',
        sourceDate: '1 July 2015 (updated periodically)',
        sourceUrl: 'https://www.rbi.org.in/commonperson/English/Scripts/Notification.aspx',
        icon: Icons.assignment_turned_in_outlined,
      ),
      CustomerRightTopic(
        id: 'rights_receipts',
        title: '4. Transaction Receipts & Alerts',
        summary: 'Preserve ATM slips, SMS alerts, and RRN/UTR numbers as dispute evidence.',
        details:
            'ATM printed slips and bank SMS/email alerts contain the ATM Terminal ID, timestamp, response code, and Retrieval Reference Number (RRN). Keeping these records speeds up reconciliation.',
        keyPoints: [
          'Keep the ATM receipt (or take a photo) until the account balance is verified',
          'Save SMS/app alerts showing the Transaction ID / RRN and exact time',
          'Note the ATM ID sticker displayed on the kiosk if no paper slip prints',
        ],
        sourceTitle: 'RBI ATM Transaction Reconciliation Guidance',
        sourceDate: '20 September 2019',
        sourceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11693',
        icon: Icons.receipt_long_outlined,
      ),
      CustomerRightTopic(
        id: 'rights_responsibilities',
        title: '5. Customer Responsibilities',
        summary: 'Safeguard PIN/OTP, keep contact details current, and report losses fast.',
        details:
            'Customer protections work alongside basic user responsibilities. Losses caused by sharing a PIN, OTP, or password—or delaying a report after receiving an alert—may be borne by the customer until reported.',
        keyPoints: [
          'Never share your ATM PIN, CVV, or OTP with anyone including callers claiming to be bank staff',
          'Keep your mobile number and email updated with your bank for instant alerts',
          'Block your card and notify the bank immediately upon loss or suspicious alert',
        ],
        sourceTitle: 'RBI Circular: Customer Liability & Safe Banking Responsibilities',
        sourceDate: '6 July 2017',
        sourceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        icon: Icons.person_outline_rounded,
      ),
      CustomerRightTopic(
        id: 'rights_ombudsman',
        title: '6. Grievance Redressal (RBI Ombudsman)',
        summary: 'Free escalation to the RBI Integrated Ombudsman after 30 days.',
        details:
            'If your bank does not resolve your ATM or fraud complaint within 30 days—or gives an unsatisfactory reply—you can file a free complaint under the Reserve Bank – Integrated Ombudsman Scheme (RB-IOS), 2021.',
        keyPoints: [
          'Wait up to 30 days for your bank’s final response (or escalate immediately if rejected)',
          'File online via the RBI Complaint Management System (CMS) portal or call 14448',
          'Service is completely free of cost and covers scheduled commercial banks and ATMs',
        ],
        sourceTitle: 'Reserve Bank – Integrated Ombudsman Scheme (RB-IOS)',
        sourceDate: '12 November 2021',
        sourceUrl: 'https://cms.rbi.org.in',
        icon: Icons.gavel_outlined,
      ),
    ];
  }
}
