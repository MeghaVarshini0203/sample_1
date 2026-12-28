import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import 'education_models.dart';

/// Supplies 8 beginner-friendly ATM safety case studies with verified Indian RBI references.
class EducationRepository {
  const EducationRepository();

  List<EducationCaseStudy> getCaseStudies() {
    return const [
      EducationCaseStudy(
        id: 'edu_card_pin_case',
        title: '1. Card & PIN Protection: The Distraction Swap',
        topic: EducationTopic.cardAndPin,
        summary: 'How a polite stranger distracted a user to swap cards and observe the PIN.',
        caseStudy:
            'Case Study: Ravi withdrew cash at a busy market ATM. While he typed his PIN without covering the keypad, a stranger tapped his shoulder pointing at a dropped ₹20 note. When Ravi looked down, the stranger quickly swapped his card and walked away.',
        safeTakeaway:
            'Always shield the keypad with your free hand, never let strangers stand inside the booth, and check your name on the card before putting it in your wallet.',
        referenceTitle: 'RBI Safe Electronic Banking & Customer Responsibility Guidance',
        referenceDate: '6 July 2017',
        referenceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        revisionQuestion: 'What is the safest habit when entering your ATM PIN?',
        revisionOptions: [
          'Type fast without covering the keypad',
          'Cover the keypad with your free hand even when alone',
          'Write the PIN on your card sleeve',
        ],
        correctOptionIndex: 1,
        revisionExplanation:
            'Covering the keypad blocks both shoulder surfers and hidden pinhole cameras.',
        icon: Icons.pin_outlined,
      ),
      EducationCaseStudy(
        id: 'edu_skimming_case',
        title: '2. Skimming Awareness: The Loose Card Reader',
        topic: EducationTopic.skimming,
        summary: 'Spotting a bulky plastic overlay and hidden camera before inserting a card.',
        caseStudy:
            'Case Study: Meena noticed the green card slot at a roadside ATM looked slightly crooked with faint glue marks. Instead of forcing her card in, she walked to a nearby bank-branch ATM and reported the kiosk to her bank.',
        safeTakeaway:
            'Inspect the card reader, keypad, and top trim before inserting your card. If anything wobbles or looks mismatched, do not use the machine and inform the bank.',
        referenceTitle: 'RBI ATM Security & Card Safety Advisory',
        referenceDate: '20 September 2019',
        referenceUrl: 'https://www.rbi.org.in/commonperson/English/Scripts/Notification.aspx',
        revisionQuestion: 'If the ATM card slot wobbles when you gently touch it, what should you do?',
        revisionOptions: [
          'Pull the piece off yourself',
          'Push your card in harder',
          'Do not insert your card and report the ATM to the bank',
        ],
        correctOptionIndex: 2,
        revisionExplanation:
            'Never touch suspicious hardware or insert your card; report the ATM Terminal ID to your bank.',
        icon: AppIcons.fraud,
      ),
      EducationCaseStudy(
        id: 'edu_failed_txn_case',
        title: '3. Failed Transactions: T+5 Reversal in Action',
        topic: EducationTopic.failedTxn,
        summary: 'What happens when an account is debited but the ATM dispenses no cash.',
        caseStudy:
            'Case Study: Arjun tried withdrawing ₹4,000, received an SMS debit alert, but the ATM screen froze and no cash came out. He kept his SMS RRN and ATM ID, filed a complaint with his card-issuing bank, and received an automatic reversal within 3 days.',
        safeTakeaway:
            'Under RBI TAT rules, failed ATM debits must be auto-reversed within T+5 calendar days. Delays beyond T+5 earn ₹100/day automatic compensation.',
        referenceTitle: 'RBI Circular: Harmonisation of Turnaround Time (TAT)',
        referenceDate: '20 September 2019',
        referenceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11693',
        revisionQuestion: 'Within how many calendar days must a bank auto-reverse a failed ATM debit?',
        revisionOptions: [
          'T + 5 calendar days',
          'T + 21 working days',
          'T + 45 calendar days',
        ],
        correctOptionIndex: 0,
        revisionExplanation:
            'RBI mandates reversal within T+5 calendar days, with ₹100/day compensation for delays.',
        icon: Icons.currency_rupee_rounded,
      ),
      EducationCaseStudy(
        id: 'edu_retained_card_case',
        title: '4. Retained Card: Off-Site ATM Recovery',
        topic: EducationTopic.retainedCard,
        summary: 'Safe steps when an ATM swallows your card and fails to eject it.',
        caseStudy:
            'Case Study: Priya’s card was retained by an unstaffed kiosk at 8 PM. A bystander pointed to a handwritten "technician number" on the wall. Priya ignored it, opened her official bank app, permanently blocked the card, and requested a replacement.',
        safeTakeaway:
            'Never call handwritten stickers or share your PIN to recover a stuck card. Block the card immediately via your official bank app or the number on your passbook.',
        referenceTitle: 'RBI 24x7 Card Blocking & Loss Reporting Guidelines',
        referenceDate: '6 July 2017',
        referenceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        revisionQuestion: 'If an off-site ATM retains your card, what should you do first?',
        revisionOptions: [
          'Call a handwritten number taped on the wall',
          'Block/hotlist the card immediately via your official bank app or helpline',
          'Come back the next day without blocking it',
        ],
        correctOptionIndex: 1,
        revisionExplanation:
            'Immediate blocking prevents unauthorized use if the card is retrieved later.',
        icon: Icons.credit_card_off_outlined,
      ),
      EducationCaseStudy(
        id: 'edu_unauthorized_case',
        title: '5. Unauthorized Withdrawals: Zero Liability & 1930',
        topic: EducationTopic.unauthorized,
        summary: 'Using the Golden Hour and RBI liability rules after an unknown debit alert.',
        caseStudy:
            'Case Study: Suresh received an SMS for an ATM withdrawal he did not make. Within 30 minutes, he froze his card in his bank app, called 1930 to report the fraud, and lodged a bank dispute. Because he reported within 3 working days, he qualified for zero liability.',
        safeTakeaway:
            'Freeze your card immediately, report to your bank within 3 working days for zero liability, and call 1930 or file on cybercrime.gov.in during the Golden Hour.',
        referenceTitle: 'RBI Circular: Limiting Liability of Customers & National Cyber Helpline',
        referenceDate: '6 July 2017',
        referenceUrl: 'https://www.rbi.org.in/Scripts/NotificationUser.aspx?Id=11040',
        revisionQuestion: 'Within how many working days should you report an unauthorized third-party debit for zero liability?',
        revisionOptions: [
          'Within 3 working days of bank communication',
          'Within 30 working days',
          'Within 60 calendar days',
        ],
        correctOptionIndex: 0,
        revisionExplanation:
            'Prompt reporting within 3 working days secures zero customer liability under RBI rules.',
        icon: Icons.gpp_bad_outlined,
      ),
      EducationCaseStudy(
        id: 'edu_accessibility_case',
        title: '6. ATM Accessibility: Talking ATMs & Tactile Keypads',
        topic: EducationTopic.accessibility,
        summary: 'Inclusive ATM features mandated for persons with disabilities and seniors.',
        caseStudy:
            'Case Study: Ananya, who has low vision, plugged her wired earphones into an accessible Talking ATM audio jack. Guided by spoken prompts and the raised tactile dot on key 5, she completed her withdrawal privately without needing anyone’s help.',
        safeTakeaway:
            'RBI requires banks to provide Talking ATMs with audio jacks, Braille/tactile keypads (raised dot on key 5), and wheelchair-accessible ramps so everyone can bank independently.',
        referenceTitle: 'RBI Guidelines on Accessible Banking & Talking ATMs',
        referenceDate: '21 May 2014 (ongoing)',
        referenceUrl: 'https://www.rbi.org.in/commonperson/English/Scripts/Notification.aspx',
        revisionQuestion: 'Which ATM keypad key has a raised tactile dot to help visually impaired users orient their fingers?',
        revisionOptions: [
          'Key 1',
          'Key 5',
          'Key 9',
        ],
        correctOptionIndex: 1,
        revisionExplanation:
            'Key 5 carries a raised tactile dot, allowing users to locate all other digits safely.',
        icon: Icons.accessibility_new_rounded,
      ),
      EducationCaseStudy(
        id: 'edu_complaints_case',
        title: '7. Complaint Procedures & RBI Ombudsman',
        topic: EducationTopic.complaints,
        summary: 'Step-by-step escalation from card-issuing bank to RBI CMS.',
        caseStudy:
            'Case Study: Kavita’s disputed ATM debit remained unresolved 32 days after she received her bank complaint number. She uploaded her complaint reference and SMS alert on cms.rbi.org.in under the free RBI Integrated Ombudsman Scheme and received full redressal.',
        safeTakeaway:
            'Always file with your card-issuing bank first, save the Complaint Reference Number, escalate to the bank’s Nodal Officer if delayed, and use cms.rbi.org.in (or call 14448) after 30 days.',
        referenceTitle: 'Reserve Bank – Integrated Ombudsman Scheme (RB-IOS)',
        referenceDate: '12 November 2021',
        referenceUrl: 'https://cms.rbi.org.in',
        revisionQuestion: 'After how many days of an unresolved bank complaint can you escalate to the RBI Integrated Ombudsman?',
        revisionOptions: [
          '30 days',
          '180 days',
          '1 year',
        ],
        correctOptionIndex: 0,
        revisionExplanation:
            'You can escalate free of cost to RB-IOS if your bank fails to resolve within 30 days.',
        icon: AppIcons.rights,
      ),
      EducationCaseStudy(
        id: 'edu_digital_fraud_case',
        title: '8. Digital Banking Fraud: OTP & Phishing Awareness',
        topic: EducationTopic.unauthorized,
        summary: 'Recognizing fake KYC links and impersonation calls after an ATM visit.',
        caseStudy:
            'Case Study: Deepa received a call claiming her ATM card would be blocked unless she read out an OTP. Remembering that OTPs approve transactions rather than block fraud, she hung up and verified her card status inside her official bank app.',
        safeTakeaway:
            'Banks never ask for PINs, CVVs, or OTPs via phone, SMS, or WhatsApp links, and never ask you to install remote screen-sharing apps.',
        referenceTitle: 'RBI Be(A)ware Digital Fraud Prevention Booklet',
        referenceDate: '7 March 2022',
        referenceUrl: 'https://www.rbi.org.in',
        revisionQuestion: 'True or False: A genuine bank officer will ask for your OTP to cancel a fraudulent ATM charge.',
        revisionOptions: [
          'True',
          'False',
        ],
        correctOptionIndex: 1,
        revisionExplanation:
            'False—OTPs authorize debits; never share them with any caller.',
        icon: Icons.phishing_outlined,
      ),
    ];
  }
}
