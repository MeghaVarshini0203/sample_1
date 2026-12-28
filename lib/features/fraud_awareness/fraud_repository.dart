import 'package:material_ui/material_ui.dart';
import 'fraud_topic_model.dart';

/// Supplies 7 defensive ATM fraud awareness topics without operational exploit details.
class FraudRepository {
  const FraudRepository();

  List<FraudTopic> getTopics() {
    return const [
      FraudTopic(
        id: 'fraud_card_trapping',
        title: '1. Card Trapping',
        summary: 'When an ATM slot fails to return your card due to physical obstruction.',
        riskLevel: 'High Risk',
        warningSigns: [
          'Card slot looks misaligned, bulky, or has glue/tape residue',
          'Card feels unusually tight or resists normal insertion',
          'Machine fails to eject the card after cancelling',
        ],
        prevention: [
          'Inspect the card reader bezel before inserting your card',
          'Use ATMs inside bank branches or monitored lobbies when possible',
          'Prefer contactless/cardless ATM options where supported by your bank',
        ],
        safeResponse: [
          'Stay calm and do not leave the ATM unattended if a stranger is nearby',
          'Ignore anyone offering to "fix" the slot or asking you to re-enter your PIN',
          'Immediately block your card using your bank app or official helpline',
        ],
        icon: Icons.credit_card_off_outlined,
      ),
      FraudTopic(
        id: 'fraud_card_skimming',
        title: '2. Card Skimming',
        summary: 'Unauthorized hardware placed over a card slot or keypad to copy card data.',
        riskLevel: 'High Risk',
        warningSigns: [
          'Card reader attachment wobbles or protrudes awkwardly',
          'Keypad feels thick, spongy, or sits higher than the frame',
          'Color or plastic finish of the slot does not match the rest of the ATM',
        ],
        prevention: [
          'Gently check that the card slot and keypad are firmly attached',
          'Always shield the keypad with your hand when entering your PIN',
          'Enable instant SMS/push alerts and set daily ATM withdrawal limits',
        ],
        safeResponse: [
          'Do not insert your card if anything looks loose or tampered with',
          'Step away and report the ATM location to the bank immediately',
          'If already used, monitor statements and request a card replacement',
        ],
        icon: Icons.scanner_outlined,
      ),
      FraudTopic(
        id: 'fraud_shoulder_surfing',
        title: '3. Shoulder Surfing',
        summary: 'Someone watching over your shoulder or from nearby to observe your PIN.',
        riskLevel: 'Medium Risk',
        warningSigns: [
          'Someone standing too close behind you inside or near the booth',
          'People lingering near the queue without actually using the ATM',
          'Unusual mirrors or angled phone cameras pointed toward the keypad',
        ],
        prevention: [
          'Ask the next person in line politely to step back behind the privacy line',
          'Cup your free hand over the keypad every time you enter your PIN',
          'Wait until the booth is clear before starting your transaction',
        ],
        safeResponse: [
          'Cancel the transaction if someone refuses to give you space',
          'Change your PIN at a secure branch or banking app if you feel observed',
          'Leave the booth and choose a busier, well-monitored ATM',
        ],
        icon: Icons.visibility_off_outlined,
      ),
      FraudTopic(
        id: 'fraud_fake_assistance',
        title: '4. Fake Assistance',
        summary: 'Strangers pretending to help with a stuck screen or failed withdrawal.',
        riskLevel: 'High Risk',
        warningSigns: [
          'An unsolicited helper rushes into the booth as soon as an error appears',
          'Someone insists you re-enter your PIN while they watch',
          'Distraction tactics like dropping cash or pointing at the screen',
        ],
        prevention: [
          'Never accept help from strangers or share your card or PIN',
          'Only speak with verified uniformed bank staff inside the branch',
          'Keep your card in your own hand at all times',
        ],
        safeResponse: [
          'Firmly decline help and press Cancel to end the session',
          'Verify that the card in your hand has your exact name on it',
          'Contact your bank directly if the transaction did not complete',
        ],
        icon: Icons.person_off_outlined,
      ),
      FraudTopic(
        id: 'fraud_suspicious_devices',
        title: '5. Suspicious Devices',
        summary: 'Unusual panels, false brochure holders, or hidden camera housings on an ATM.',
        riskLevel: 'High Risk',
        warningSigns: [
          'Brochure racks or plastic trims positioned unusually close to the keypad',
          'Small pinholes aimed downward toward the PIN pad area',
          'Damaged cash-dispenser shutters or sticky residue on the slot',
        ],
        prevention: [
          'Scan the ATM front panel for unfamiliar add-ons before starting',
          'Use familiar bank-branch ATMs whose layout you already recognize',
          'Always cover the keypad regardless of how clean the booth looks',
        ],
        safeResponse: [
          'Do not touch or attempt to remove suspicious hardware yourself',
          'Cancel any active session and move to a safe location',
          'Notify the bank security team or local authorities with the ATM ID',
        ],
        icon: Icons.devices_other_outlined,
      ),
      FraudTopic(
        id: 'fraud_phishing',
        title: '6. Phishing',
        summary: 'Fake SMS, calls, or emails pretending to be your bank after an ATM visit.',
        riskLevel: 'High Risk',
        warningSigns: [
          'Urgent messages claiming your ATM card is blocked and asking you to tap a link',
          'Links leading to look-alike banking pages requesting PIN, CVV, or OTP',
          'Caller ID spoofing with pressure to act within minutes',
        ],
        prevention: [
          'Remember that banks never ask for your PIN, CVV, or OTP via link or SMS',
          'Verify alerts only inside your official banking app or bank-printed number',
          'Never enter card details on links received through SMS or messaging apps',
        ],
        safeResponse: [
          'Do not click links or reply to suspicious messages',
          'Call your bank using the official number on the back of your card',
          'Report phishing messages to your bank and block the sender',
        ],
        icon: Icons.phishing_outlined,
      ),
      FraudTopic(
        id: 'fraud_social_engineering',
        title: '7. Social Engineering',
        summary: 'Psychological manipulation tricking users into revealing PINs or OTPs.',
        riskLevel: 'High Risk',
        warningSigns: [
          'Callers posing as bank fraud-desk staff asking for an OTP to "reverse" a charge',
          'False urgency, fear, or promises of reward to make you act quickly',
          'Requests to install screen-sharing or remote-support apps',
        ],
        prevention: [
          'Pause and verify independently before sharing any account information',
          'Treat every request for an OTP, PIN, or remote app install as fraudulent',
          'Educate family members—especially seniors—about impersonation calls',
        ],
        safeResponse: [
          'Hang up immediately and never share OTPs or PINs',
          'Dial your bank’s official helpline independently to verify account status',
          'Freeze your card in the banking app if any sensitive detail was disclosed',
        ],
        icon: Icons.psychology_outlined,
      ),
    ];
  }
}
