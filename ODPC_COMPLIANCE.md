# Kenya privacy and biometric processing gate — DO NOT SKIP

This project is a development scaffold. Do not invite real members or upload real verification selfies until the operator has completed the compliance work below.

The Office of the Data Protection Commissioner (ODPC) 2025 Guidance Note on Biometric Data says:
- Entities processing biometric data are expected to register with the ODPC as data controllers and/or processors.
- The privacy notice must specifically explain biometric processing, its purpose, recipients, safeguards, operator contacts, whether it is voluntary/mandatory and the consequences of not providing it.
- Sensitive personal data transfers outside Kenya require informed consent and appropriate safeguards.
- At least one full, up-to-date serving copy of biometric data must be stored in a data centre located in Kenya.
- Biometric processing is high-risk; a DPIA must be conducted and submitted to ODPC at least 60 days before biometric processing begins.
- A biometric-data breach must be reported to ODPC within 72 hours and affected data subjects without undue delay.

Official sources:
- ODPC 2025 Guidance Note on Biometric Data: https://www.odpc.go.ke/wp-content/uploads/2025/11/ODPC-%E2%80%93-Guidance-Note-on-Biometric-Data.pdf
- ODPC registration FAQ: https://odpc.go.ke/faqs/
- ODPC Data Protection Laws: https://odpc.go.ke/data-protection-laws-kenya/

## Required before production biometric verification
1. Identify the legal person/entity operating Matchiva and appoint a responsible privacy contact.
2. Register with ODPC as required for biometric processing (controller and any processor roles as applicable).
3. Conduct and submit the DPIA at least 60 days before starting biometric processing.
4. Choose a compliant Kenyan data-centre arrangement for at least one full, current serving copy of biometric data. Do not assume a generic free Supabase region satisfies this requirement. Obtain provider location and processor-contract details in writing.
5. Document a lawful basis and explicit, informed consent where applicable; explain refusal/withdrawal consequences and offer a non-biometric alternative if feasible.
6. Sign processor agreements, map cross-border transfers, document safeguards and retention/deletion periods.
7. Implement encryption, strict role access, audit logs, retention jobs, subject-access/deletion/export workflows and a breach response plan.
8. Have a Kenyan privacy lawyer review the privacy notice, terms and consent screens before launch.

The current MediaPipe implementation performs face-landmark analysis in the browser and captures a selfie. This is a development demonstration only. Do not use it to process real members' biometric data before the above requirements are met. A face-action liveness check is not identity proof and cannot guarantee anti-spoofing.
