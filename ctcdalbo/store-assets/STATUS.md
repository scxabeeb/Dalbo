# CTC DALBO store release status

## Apple App Store

- Version 1.0.0, build 4 was submitted, then rejected under Guideline 2.1 (Information Needed). Apple requested a physical-device walkthrough and additional review notes; a response/resubmission remains pending.
- Review submission: https://appstoreconnect.apple.com/apps/6843904075/distribution/reviewsubmissions/details/2c1f8652-ef72-4156-99cc-eb3715de3ac2
- Free download availability is limited to the United States, United Kingdom and Kenya, as selected by the owner. Automatic release after approval is enabled.
- iPhone and iPad screenshots, listing, reviewer access, support contacts, content rights, age rating, privacy disclosures and export-compliance answers were completed.
- Twelve account-linked data categories are disclosed for app functionality, with no advertising tracking. Privacy disclosures were published with the owner's confirmation.

## Google Play

- Version 1.0.0 (4), closed testing Alpha release, was submitted successfully. Submission 1 shows "In review" and automated checks completed successfully.
- Review submission: https://play.google.com/console/u/0/developers/5975093459988751145/app/4974790184052900218/publishing/submission-activity/1/details
- Closed test country is Somalia. CTC DALBO Owner Testing currently contains one owner email.
- Production access still requires at least 12 opted-in testers for 14 consecutive days; the dashboard reported zero opted-in testers at submission.
- Closed test joining link (available after approval and rollout): https://play.google.com/apps/testing/com.localpro.localpro
- Internal testing release is also published: https://play.google.com/apps/internaltest/4700624358097136982
- Listing, icon, feature graphic, two authentic Android phone screenshots, IARC rating, data safety, account deletion links, app-content declarations and reviewer access were completed. The feature graphic was labeled as AI-assisted.

Reviewer credentials are kept separately in ignored local storage and must not be committed. Store submission does not mean review approval or public availability.

## Review demonstration and login repair

- The malformed administrator password record was replaced with an ASP.NET Identity-generated credential; existing sessions were revoked. Credentials are private local files, not repository content.
- Login now rejects malformed stored password records without an unhandled exception; regression checks passed and Railway deployment 5127d6a4-2814-4391-b5ab-2df4f2401817 succeeded.
- Request #2 belongs to the store reviewer and is assigned to the clearly labeled Apple Review Demo Professional. No real visit or payment is arranged.
- Two-way chat, reporting, message blocking, denied access while blocked, and unblocking were functionally verified. Native iPhone screens were also checked.
- The owner-approved temporary Railway SSH key and its SSH-agent entry were removed after maintenance.
- Physical iPhone recordings are prepared locally for the Guideline 2.1 response. The original phone recording shows registration/request creation/account deletion; the cropped supplemental MP4 shows login, assigned chat, reporting, blocking and unblocking (4:25, 664x1440, no audio). Raw desktop captures must not be uploaded because they include unrelated private windows.
