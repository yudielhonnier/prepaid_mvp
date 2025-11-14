import 'dart:async' show Future;
import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'privacy_util.g.dart';

Future<String> loadFileData(String path) async {
  return await rootBundle.loadString(path);
}

@riverpod
Future<String> privacy(
  PrivacyRef ref,
) async {
  return privacyRaw;
  // final String terms = await loadFileData('assets/data/privacy.md');
  // return terms;
}

@riverpod
Future<String> termsOfUse(
  TermsOfUseRef ref,
) async {
  return termsofUseRaw;
  // final String terms = await loadFileData('assets/data/terms-of-use.md');
  // return terms;
}

const termsofUseRaw = r'''
# Prepaid Terms and Conditions

As of 05/1/2024

This registration process serves as an application to become a "Merchant" or an authorized user of the Prepaid App, allowing you to use Clover services either through our app or directly via our website at https://www.blackstonepos.com/new/#/login to sell Prepaid Products and Services "Prepaid." By applying, you are authorizing Blackstone America, Inc "Blackstone" and its authorized affiliates to conduct a personal or business consumer report about the applicant and/or business from a consumer and/or commercial credit reporting agency.

You also agree to allow Blackstone to debit your designated bank account via ACH in the amount of no more than $0.01 to confirm the designated bank account prior to approval (test transaction*). The test transaction amount will be credited back to the designated bank account within 3-5 business days. Once approved, Merchant agrees to sell according to the Terms of Service available on www.blackstoneonline.com.

Merchant will earn discounts on each product sold according to the schedule listed in the Settings section of the App, under "My Account." Merchant further authorizes Blackstone to perform ACH debits to the designated bank account on a daily basis as needed for any open invoices relating to Prepaid Sales processed through use of the App.

By providing their mobile phone number, the user consents to receive SMS messages related to purchase confirmations, product receipts, promotional campaigns, and important notifications. The use of the SMS service is subject to applicable privacy laws, ensuring that phone numbers are neither shared nor sold. Users may opt out at any time by sending "STOP" to the originating number, and we commit to respecting such requests promptly. We are not liable for any delays or errors caused by this service, which may be affected by factors beyond our control.

During registration, personal information including full SSN is collected from users opting for the bill payment service, which is crucial for secure and effective service provision. This information aids in identity verification, payment processing, and compliance with legal standards while preventing fraud. CheckFreePay and Blackstone may perform soft inquiries on the user’s credit, which do not impact credit scores. Information sharing is strictly for service provision, legal compliance, and fraud prevention, with robust data protection measures in place to secure user information.

''';

const privacyRaw = r'''
## Section 1: Introductory Provisions
This agreement ("Agreement") is entered into by Blackstone America, Inc., Blackstone Merchant Services, Inc., its subsidiaries, and affiliates ("Blackstone") and the participating Clover and Blackstone web user ("Merchant"). The Agreement is effective as of the date it is accepted by both parties ("Effective Date").

Blackstone Prepaid app offers a variety of products and services such as Prepaid Reload Services, Bill Payments, Toll Reload Services, through its hosted technology applications such as Blackstone Prepaid Application and our web services tools (“Blackstone Solutions”) primarily located at www.blackstonepos.com or https://blackstonepos.com/new/, through its exclusive kiosks or via the Clover Point of Sale Applications ("Devices"). Blackstone allows approved Participating Merchants to join a Blackstone Program to participate in reselling or offering these services to their customers and end-users. Accordingly, Blackstone and Merchant agree as follows:

## Section 2: Definitions
For purposes of this Agreement, the terms below shall have the following meanings:

### 2.1 "Confidential Information"
"Confidential Information" means the terms of this Agreement, User Data, and any other information shared with Merchant by Blackstone in connection with the Blackstone Program.

### 2.2 "Blackstone Content"
"Blackstone Content" means any content owned or licensed by Blackstone, including such content provided by Blackstone to Merchant for use in connection with the Blackstone Program, including, but not limited to, trademarks, service marks, logos, domain names, trade names, graphics, images, text, software, and copyrightable material.

### 2.3 "Blackstone User"
refers to any person who uses Blackstone solutions, whether as a purchaser or recipient of a prepaid card (domestic, international, pinless), toll replenishment, bill payment, or gift card.

### 2.4 "Merchant Content"
"Merchant Content" means any content owned or licensed by Merchant (other than from Blackstone), including such content provided by Merchant to Blackstone for use in connection with the Blackstone Program, including, but not limited to, trademarks, service marks, logos, domain names, trade names, graphics, images, text, software, and copyrightable material.

### 2.5 "User Data"
"User Data" means any and all information relating to a Blackstone User including, but not limited to, name, address, email address, telephone number, other contact information, financial information, information relating purchases or preferences, and any other identifying information.

## Section 3: Merchant Participation in the Blackstone Program
### 3.1 Approval Process
Merchant will apply for approval into the Blackstone Program through the registration process on the App or via a Blackstone Application. By applying, Merchant is authorizing Blackstone America, Inc. or Blackstone Merchant Services, Inc. "Blackstone" and its authorized affiliates to conduct a personal or business consumer report about the applicant and/or business from a consumer and/or commercial credit reporting agency. Merchant also agrees to allow Blackstone to debit the designated bank account via ACH in the amount of no more than $1 to confirm the designated bank account prior to approval ("test transaction"). The test transaction amount will be credited back to the designated bank account within 3-5 business days. Blackstone will then advise Merchant of their approval or decline to the Blackstone Network in writing via email. Subject to Merchant's acceptance of this Agreement and Blackstone's acceptance thereof, Merchant shall be permitted to participate in the sale of Blackstone Program during the term of this Agreement. Merchant shall comply with all terms of this Agreement. Blackstone shall have no obligation to issue any Blackstone Solution or provide access to the Blackstone Program until Merchant has been approved to participate in program subject to Blackstone's underwriting criteria and sole discretion.

### 3.2 Payment Terms
Prepaid Program Terms: Upon the purchase and successful delivery of Prepaid Products by a Participating Merchant, ("Purchase"), Blackstone will initiate the transfer of one hundred (100%) percent of the total value of the requested Prepaid Product to the end user. Merchant shall be invoiced daily for all Prepaid Products sold less the established discount rate for such Prepaid Product ("Merchant Discount") and, if applicable, any Blackstone Convenience Fees. Merchant Discounts are listed under the Settings section of the App under "My Account." Merchant agrees to have the designated bank account debited by Blackstone daily for open invoices. ACH frequency may be adjusted to weekly ACHs upon approval by Blackstone. Merchant must review all sales reported to Hacienda and not hold Blackstone responsible for any missing or omitted transactions due to errors in the software. General Terms Applies to all Program Merchants: To protect against illegal or detrimental activity and to protect merchants and consumers, Blackstone reserves the right, at its sole discretion, to suspend accounts in certain circumstances including, but not limited to, unusual purchase patterns for a single Merchant, Merchants with ACH debit returns, and/or large amounts outstanding for a Merchant and/or whereby Merchants are not easily identifiable as legal entities with ongoing transparent business operations.

### 3.3 Fee Structure
Prepaid Products either have an established Discount off of the Retail price or are subject to a Convenience Fee. The Blackstone Program automatically passes along the Convenience Fee to the buyer's as reflected in the total purchase price paid upon checkout (at no charge to the Merchant). Discounts and Convenience fees related to Blackstone's Products are displayed in the Settings Section of the Prepaid App under "My Account." There is no Monthly fee for use of the Blackstone Prepaid App. There is no cost for the reporting of IVU Control on behalf of the customer. This is done as a value-added service to the customer.

### 3.4 Taxes
Merchant is responsible for determining what, if any, taxes apply to the redemption of Participating Prepaid Products and for collecting, reporting, and remitting the correct tax to the appropriate tax authority, if any. Blackstone is not responsible for determining whether taxes apply or for collecting, reporting, or remitting any taxes arising from any transaction with or by Merchant.

### 3.5 Modification of Blackstone Program Terms
Blackstone reserves the right, in its sole discretion, to modify the terms of the Blackstone Program and Merchant's participation therein. Such modifications shall be binding on Merchant upon written notice from Blackstone in accordance with the notice provisions in Section 9 below. If Merchant notifies Blackstone in writing that it rejects such modifications, this Agreement shall automatically terminate. Termination shall be effective on the tenth business day following the date of delivery of the notice as provided in Section 9 below.

### 3.6 License to Use Blackstone Content
Once accepted into the Blackstone Program, Merchant shall be permitted access to the Blackstone application used to process Prepaid Products ("Prepaid Application"). In addition, Blackstone may provide other Blackstone Content to Merchant in connection with the Blackstone Programs. Blackstone hereby grants Merchant a limited, nonexclusive, nontransferable, non-sub licensable, revocable license to use the Application and other Blackstone Content solely in connection with the Blackstone Program during the term of this Agreement.

### 3.7 License to Use Merchant Content
Merchant may provide Merchant Content to Blackstone for use in connection with the Blackstone Program. Merchant hereby grants Blackstone a nonexclusive, worldwide, royalty free license to use such Merchant Content in connection with the Blackstone Program.

### 3.8 Compliance With Applicable Law
Merchant will comply with the Participating Blackstone Program terms and conditions, as set forth in Blackstone's Terms of Service, available on the Site, and with all state, federal, and other laws applicable to prepaid cards. Prepaid Cards may expire; incur service or maintenance fees to the purchaser as disclosed by each Participating Carrier. Such terms and conditions shall be printed for customer on receipt at time of sale. Prepaid Products are not redeemable for cash or refundable unless required by law, and will not be replaced by Blackstone if lost or stolen unless required by law. Merchant will allow the recipient of a Prepaid Card to redeem the full value of the card. Merchant is responsible for keeping track of the value and any unredeemed balance. Merchant is solely responsible for complying with any applicable escheat or abandoned or unclaimed property laws.

## Section 4: Confidentiality; Privacy; and Data Security
### 4.1 Confidential Information
Confidential Information provided to Merchant pursuant to this Agreement is provided solely for use in connection with the Blackstone Program. Merchant may not use Confidential Information for any other purpose. Merchant agrees to take reasonable steps to safeguard the confidentiality of all Confidential Information and not to disclose Confidential Information to any other person or entity except as permitted under this Agreement or with Blackstone's prior written consent.

### 4.2 Privacy and Data Security
All User Data relating to Blackstone Users provided by Blackstone, or its agents or partners, to Merchant in connection with the Blackstone Program shall be used by Merchant solely for the purpose of participating in the Blackstone Program. Merchant may not use User Data for any other purpose or combine or associate User Data with any other data it retains about a natural person. Merchant agrees that it will not share, transfer, or transmit User Data to any other person or entity except as permitted under this Agreement or with Blackstone's prior written consent. Merchant is solely responsible for compliance with any laws and regulations applicable to User Data while it is in Merchant's possession, custody, or control. All User Data is subject to Blackstone's privacy practices as described in its Privacy Policy, available on the Site.

### 4.3 Material Breach; Injunctive Relief
Any breach of this section shall be considered a material breach resulting in irreparable harm to Blackstone for which there is no adequate remedy at law. In the event of such a breach, Blackstone shall be entitled to injunctive relief in addition to any other appropriate relief.

## Section 5: Merchant Representations and Warranties
Merchant represents and warrants to Blackstone, now and throughout the term of the Agreement, as set forth below. Merchant will notify Blackstone immediately if any of Merchant's representations or warranties becomes inaccurate or untrue in any material respect during the term of the Agreement.

### 5.1 Authority; Qualification to do Business
Merchant has the right and authority to enter, and perform its obligations under, the Agreement. Merchant is qualified to do business and is in good standing in each jurisdiction where the conduct of its business requires such qualification.

### 5.2 Taxes
Merchant is registered for sales and other tax collection purposes in each jurisdiction in which Merchant's goods or services will be provided.

### 5.3 Merchant Content
Merchant owns all right, title, and interest in the Merchant Content and has the right to grant the licenses provided in this Agreement. The Merchant Content does not violate any applicable laws or infringe any copyright, trademark, other intellectual property, or any other right of any third party.

## Section 6: Disclaimers; Limitation of Liability; Force Majeure
The Blackstone Program, site, and all related content and materials are provided on an "as is" basis. To the fullest extent permitted by law, they are provided without warranties of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, title and non-infringement, and any warranties arising from course of dealing or usage of trade. Blackstone does not warrant that Blackstone Products, site, application or related content and materials are accurate, complete, reliable, current, or error-free, that it will meet your requirements, will be available at any particular time or location or without interruption, that defects or errors will be corrected, or that the site is free of viruses or other harmful components. Use of the Blackstone Program and site is at merchant's own risk and merchant is solely responsible for any loss or damage to property or data that may result. Some state laws do not allow limitations on implied warranties or the exclusion or limitation of certain damages. If these laws apply, some or all of the above disclaimers, exclusions, or limitations may not be applicable.

### 6.2 Limitation of Liability
In no event shall Blackstone be liable for any direct, indirect, consequential, incidental, special, punitive, or exemplary damages, including but not limited to damages for loss of profits, goodwill, or use of property or data resulting from the use, inability to use, or unavailability of the Blackstone Program, or any damages resulting from hacking, tampering, or other unauthorized access to or use of the site or the Blackstone Program. In addition, Blackstone's total cumulative liability shall be limited to the amount actually paid by merchant to Blackstone during the three month period immediately preceding the date on which the claim arose. This limitation of liability applies to the fullest extent permitted by law regardless of the type of claim, whether based on contract, tort, negligence, strict liability, or on any other basis, and even if Blackstone has been advised of the possibility of such damage. Some state laws do not allow limitations on implied warranties or the exclusion or limitation of certain damages. If these laws apply, some or all of the above disclaimers, exclusions, or limitations may not be applicable.

### 6.3 Force Majeure
In addition to, and without limiting, the Limitation of Liability section above, Blackstone shall not be liable for any damage, loss, delay in performance, or nonperformance resulting from conditions beyond its reasonable control, including but not limited to, government action, acts of terrorism, acts of war, acts of third parties, strikes, riots or other civil disturbances, accidents, fire, floods, earthquakes and other natural disasters, power outages, and communications and other system failures.

## Section 7: Remedies for Breach; Indemnification
### 7.1 Remedies for Breach
A "Material Breach" includes, but is not limited to, any breach by Merchant of Sections 3, 4, or 5 of this Agreement. In the event of a Material Breach, Merchant shall be obligated to reimburse Blackstone for any damages suffered by Blackstone, including any actual, incidental, and consequential damages.

### 7.2 Indemnification
Merchant agrees to indemnify and hold harmless Blackstone, and its officers, directors, employees, representatives, affiliates, successors, and assigns, against any and all claims by a third party relating to Merchant's participation in the Blackstone Prepaid Program including, but not limited to, claims relating to: (a) any actual or alleged breach of this Agreement by Merchant, including breach of the representations and warranties herein; (b) any claim for sales tax or any other tax obligation arising from the issuance or redemption of a Prepaid Product or the provision of goods and/or services in connection therewith; (c) any claim by any local, state, or federal government entity for unredeemed Prepaid Products or unredeemed cash values thereof, or any other amounts under any applicable escheat or abandoned or unclaimed property laws; (d) any failure of Merchant to honor a Prepaid Product; (e) any infringement of any patent, trademark, copyright, publicity, privacy, trade secret, or other right of any third party by Merchant, including, without limitation, in connection with the Merchant Content or Blackstone's use thereof; (f) Merchant's provision of goods, services, or information in connection with the Blackstone Products; and (g) Merchant's use or handling of User Data.

## Section 8: Term and Termination; Survival
### 8.1 Term
This Agreement shall commence on the Effective Date and continue until terminated as provided herein.

### 8.2 Termination
Blackstone may terminate Merchant's participation in the Blackstone Program at any time and for any reason by providing Merchant written notice of such termination. Termination shall be effective on the date of delivery of the notice as provided herein. Blackstone may, in its sole discretion, and without liability to Merchant or any third party, terminate the Site or Blackstone Program at any time, for any reason, and without prior notice. This Agreement shall terminate upon termination of the Blackstone Program. Merchant may terminate participation in the Blackstone Program at any time by providing Blackstone prior written notice at least ten (10) business days prior to termination. Termination shall be effective on the tenth business day following the date of delivery of the notice as provided herein. This Agreement may terminate automatically as provided in Section 3 above.

### 8.3 Rights and Obligations Upon Termination; Survival
Except as provided otherwise herein, all rights granted to Merchant under this Agreement shall cease immediately upon termination. Blackstone shall not be obligated to issue any Prepaid Cards on behalf of Merchant after termination. Upon Termination, Merchant shall remain obligated to pay any amounts owed to Blackstone under this Agreement. This section and the following additional sections shall survive termination: 2, 3, 4, 5, 6, 7, 9, 10, and 11.

## Section 9: Notices
### 9.1 Form of Notice; Method of Delivery
Whenever any notice is permitted or required under this Agreement, it shall be in writing and deemed delivered when: (a) delivered by electronic mail to a party at the email address provided below; or (b) actually received or rejected by a party or, if earlier and regardless of whether actually received or not, when deposited in (i) the United States mail, postage prepaid, certified mail, return receipt requested or (ii) a regional or national overnight courier service, addressed to the party at the address provided below.

### 9.2 Notices to Blackstone
Notices to Blackstone must be sent by email support@blackstoneonline.com, or by one of the forms of mail delivery service described above to:
Blackstone America, Inc.,
2620 S.W. 27th Avenue,
Miami, FL 33133, Attn: Legal Dept.

### 9.3 Notices to Merchant
Notices to Merchant must be sent by email to merchant's registered email address with Blackstone on the Blackstone Program or by mail delivery service to the address on record for the Participating Merchant.

## Section 10: Governing Law; Venue
### 10.1 Governing Law
These Terms shall be governed and construed in accordance with applicable federal law and the laws of the State of Florida, without regard to its conflict of law provisions or any other principles that may provide for the application of the laws of another jurisdiction.

### 10.2 Venue
You agree that any action at law or in equity relating to this Agreement shall be filed only in state or federal courts located in Miami-Dade County, Florida, and you hereby irrevocably and unconditionally consent and submit to the exclusive jurisdiction of such courts in any suit, action, or proceeding arising out of these Terms.

## Section 11: Miscellaneous
### 11.1 Independent Contractors
The parties are independent contractors. Nothing in this Agreement shall be deemed or construed by the parties, nor by any third party, as creating a joint venture, partnership, franchise, or agency relationship between the parties. Neither party has the authority, without the other party's prior written approval, to bind or commit the other party in any way.

### 11.2 No Third Party Beneficiaries
This Agreement is not intended, and shall not be construed, to create any rights or remedies in any other party, and no other party shall assert any rights as a third party beneficiary under this Agreement.

### 11.3 Assignment
Merchant may not transfer or assign, by operation of law or otherwise, any rights or obligations under this Agreement without Blackstone's prior written consent, and any attempted transfer or assignment without such consent shall be void. Blackstone may freely transfer or assign its rights and obligations under this Agreement to any third party without notice or consent. Subject to the foregoing, this Agreement shall be binding on and inure to the benefit of the parties and their respective successors and permitted assigns.

### 11.4 Waiver
The failure of a party to exercise any right under, or to enforce any provision of, this Agreement shall not constitute a waiver of such right or provision. Whenever consent to, or approval of, an act by one party is required from the other party, the grant of such consent or approval shall not be deemed to waive or render unnecessary consent to or approval of any subsequent similar act.

### 11.5 Severability
If any provision of this Agreement is declared invalid by a court of competent jurisdiction, the remaining provisions shall not be affected and shall be interpreted and enforced as if the invalid provision had not been included. Upon such declaration of invalidity, the parties will negotiate in good faith to modify the Agreement to affect the original intent of the parties as closely as possible so that the transactions contemplated under the Agreement are fulfilled.

### 11.6 Entire Agreement
Subject to Sections ### 3.7 and ### 4.2, this Agreement sets forth the entire agreement between the parties relating to Merchant's participation in the Blackstone Program and supersedes any prior or contemporaneous understandings or agreements.

### 11.7 Amendments
Except as expressly permitted herein, amendments to this Agreement must be in writing and signed by both parties.

### 11.8 Interpretation of Terms
Both parties have had the opportunity to consult with their respective attorneys regarding the terms of this Agreement and are entering into the Agreement voluntarily. No presumption of interpretation shall be made against either party as drafter of the Agreement.

### 11.9 Counterparts
This Agreement may be executed in counterparts with separate signature pages, which together shall constitute a single document.

### 11.10 Headings
Headings are for convenience only and in no way limit or otherwise affect the meaning or scope of any provision. Whenever used herein, the singular shall include the plural and the plural shall include the singular.

### 11.11 Electronic Communications
## Section 12: SMS Service
### 12.1 Consent
By providing their mobile phone number, the user consents to receive SMS messages related to purchase confirmations, product receipts, promotional campaigns, and important notifications.

### 12.2 Privacy
The use of the SMS service is subject to applicable privacy laws. We will not share or sell the phone numbers provided for the SMS service.

### 12.3 Opt-out Options
Users may opt out of receiving SMS messages at any time by sending the word "STOP" or a similar word to the number from which they received the message. We are committed to respecting such requests.

### 12.4 Limitation of Liability
We are not responsible for delays, errors, or any damage resulting from the use of the SMS service. The service may be interrupted for reasons beyond our control.

## Section 13: Bill Payment and Integration with CheckFreePay
### 13.1 Information Collected
We collect personal information from the user during the registration process, including their full SSN for those who wish to use the bill payment service. This information is essential to provide the service effectively and securely.

### 13.2 Purpose of Data Processing
The collected information is used to verify identity, process payments, comply with legal requirements, and prevent fraud.

### 13.3 Soft Inquiry:
CheckFreePay and Blackstone may perform soft inquiries on the user's credit history to validate eligibility for the bill payment service. This process does not affect the user's credit score.

### 13.4 Sharing Information with Third Parties
The collected information is not shared with third parties except for service provision, legal compliance, and fraud prevention.

### 13.5 Data Protection
We implement security measures to protect the user's personal information from unauthorized access, loss, or alteration.

### 13.6 User Rights
Users have the right to access, correct, or delete their personal information, subject to legal requirements.

### 13.7 Consent
By using the bill payment service, the user consents to the collection and use of their information according to this privacy policy.

### 13.8 Policy Updates
This privacy policy may be updated. Users will be notified of any relevant changes via in-app notices.
''';
