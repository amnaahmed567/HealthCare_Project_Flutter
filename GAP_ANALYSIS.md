# Healthcare App — Competitor Gap Analysis
> **Date:** May 2026 | **Based on:** `PROJECT_AUDIT_REPORT.md` + live competitor research  
> **Purpose:** Identify feature, design, and technical gaps vs. leading healthcare apps to inform the next development sprint

---

## Table of Contents
1. [Executive Summary](#1-executive-summary)
2. [Our App — Current State Snapshot](#2-our-app--current-state-snapshot)
3. [Competitor Profiles](#3-competitor-profiles)
   - 3.1 [oladoc (Pakistan)](#31-oladoc-pakistan)
   - 3.2 [Practo (India/APAC)](#32-practo-indiaapac)
   - 3.3 [Zocdoc (USA)](#33-zocdoc-usa)
   - 3.4 [Ada Health (Global)](#34-ada-health-global)
   - 3.5 [Doctor On Demand (USA)](#35-doctor-on-demand-usa)
   - 3.6 [MyChart by Epic (Global)](#36-mychart-by-epic-global)
4. [Master Feature Comparison Matrix](#4-master-feature-comparison-matrix)
5. [Design System Comparison](#5-design-system-comparison)
6. [Competitive Weakness Map — Opportunities for Us](#6-competitive-weakness-map--opportunities-for-us)
7. [Prioritized Gap Register](#7-prioritized-gap-register)
8. [Recommended Roadmap](#8-recommended-roadmap)

---

## 1. Executive Summary

Our **Healthcare** app is a well-animated Flutter prototype that successfully establishes a visual identity and navigation skeleton. It covers onboarding, authentication UI, a home dashboard, doctor discovery, a medical snapshot view, health reports, notifications, and a profile screen — all with polished micro-animations.

However, it is **100% a frontend prototype**. Every value is hardcoded, no backend exists, no real authentication is performed, and no data persists. Compared to the six competitors analysed, our app currently delivers **roughly 15–20% of the features** a production healthcare app is expected to have.

The most critical gap is the **complete absence of a real appointment booking flow** — the single most-used feature in every competitor app. The second most critical gap is **no real authentication or session management**, meaning the app cannot retain a user at all.

On the positive side, our app's **animation quality and visual polish significantly exceed** what most competitors offer in their booking/home flows. Our `DraggableScrollableSheet` home, staggered list animations, shake-on-error form, and Hero transitions are best-in-class for this category. This is a genuine differentiation point if we carry it through to the full feature set.

**Primary recommendation:** Fix the three P0 blockers first (real auth, real API layer, real appointment booking), then iterate to P1 and P2 while maintaining the animation/design quality advantage.

---

## 2. Our App — Current State Snapshot

| Dimension | Status |
|---|---|
| **Framework** | Flutter, Dart SDK ^3.10.0 |
| **Backend** | None |
| **Authentication** | Frontend validation only — any credentials accepted |
| **State Management** | `setState()` only, no global state |
| **Data** | 100% hardcoded static data |
| **Persistence** | None — no session, no storage |
| **Screens** | 11 (Splash, Onboarding, Auth, SignIn/Up, Home Shell, Home, TopDoctors, Medical, Reports, Notifications, Profile) |
| **Features Implemented** | ~35 complete, ~22 UI-only, ~30+ missing |
| **Animation Quality** | ★★★★★ — Elite for this category |
| **Design Consistency** | ★★★☆☆ — Good color choices but no theme system |
| **Feature Depth** | ★☆☆☆☆ — Prototype only |
| **Production Readiness** | 0% |

### What We Have That Is Genuinely Good
- Elastic pop-in splash + staggered fade content
- Auto-advancing onboarding with `AnimationController` fade crossfade
- Hero transitions: logo (Auth → SignIn) and avatar (Home → Profile)
- Shake-on-error + success-pop-then-navigate in the auth form
- `DraggableScrollableSheet` home with animated header name emphasis
- Staggered `ScaleTransition` + `FadeTransition` quick action buttons
- `TweenAnimationBuilder` chevron rotation on expand/collapse cards
- Custom `CustomPainter` trend line chart with progressive path draw
- `AnimatedCrossFade` expandable tip and symptoms cards
- `Dismissible` notifications with animated entry stagger
- `AnimatedContainer` medication take/untake with animated scale check icon
- Vitals card with tri-state color-coded theme cycling

---

## 3. Competitor Profiles

### 3.1 oladoc (Pakistan)

> **Most Relevant Competitor** — Pakistan-specific, same regional market as our app's implicit target (names: Rehman, Dr. Ayesha Khan, Dr. Hamza Ali etc.)

| Field | Data |
|---|---|
| **Market** | Pakistan (Karachi, Lahore, Islamabad + 20+ cities) |
| **Scale** | 25,000+ doctors, 9M+ tele-consultations, 50M+ patients served |
| **Rating** | High (positive user testimonials) |
| **Business Model** | Free to use; doctors pay for listing; in-app wallet (Rs. 200 sign-up bonus) |
| **Partners** | Easypaisa, Jazz, Zong, HBL, Faysal Bank, USAID, Jubilee Insurance |

**Core Features:**
- Online consultation (video/chat/call) — 13+ doctors online at any time
- In-clinic appointment booking by city, specialty, or condition
- Lab test ordering (MRI, CT scan, Ultrasound, X-Ray, etc.)
- Pharmacy / medicine ordering
- Surgical procedures booking
- Doctor search by condition name (fever, blood pressure, pregnancy, etc.)
- PMDC-verified doctor profiles (official Pakistan medical authority)
- Health blog (50+ topics)
- Oladoc wallet (in-app currency)
- Helpline (phone: 04238900939) — 7 days/week
- SSL-secured payments
- Doctor login / separate doctor app

**Specialties Covered:** Dermatologist, Gynecologist, Urologist, Gastroenterologist, Dentist, ENT, Orthopedic, Sexologist, Neurologist, Child Specialist, Cardiologist, Pulmonologist, Psychiatrist, Psychologist, Nutritionist, Physiotherapist

**User Sentiment:**
- ✅ "Most easiest way of booking appointments in Pakistan"
- ✅ "Helpline staff very cooperative"
- ✅ "I do all my scheduling through oladoc now"

**UX Observations:**
- Search-first UX (find doctor, then book)
- Prominent "Online Now" badge with live doctor count
- Location-aware (auto-detects city)
- Doctor profiles include fees, experience, and patient reviews

**Gaps/Weaknesses:**
- UI is functional but not visually polished (no rich animations)
- No AI symptom assessment
- No wearable integration
- No mental health-specific section (psychiatry listed but not featured)

---

### 3.2 Practo (India/APAC)

| Field | Data |
|---|---|
| **Market** | India (T1 + T2 cities), expanding APAC |
| **Downloads** | 10M+ |
| **Rating** | 3.5★ (273K reviews — high volume but mixed) |
| **Business Model** | Freemium; doctors pay for premium listing |

**Core Features:**
- Video/chat consultations — 24/7, 25+ specialties
- Appointment booking — 200,000+ doctors, 70,000+ clinics/hospitals
- Find hospitals by criteria
- Symptom-based doctor matching
- Health articles and tips
- Free follow-up chat after consultation
- Patient stories and doctor experience profiles

**Specialties:** General Physician, Gynecologist, Dentist, Pediatrician, Dermatologist, Orthopedist, Psychiatrist, Urologist, Sexologist + more

**User Sentiment (May 2026 reviews):**
- ❌ "No choice of doctors — they assign arbitrarily"
- ❌ "Doctor cancels last minute, no refund, no accountability"
- ❌ "No option to connect with customer support"
- ❌ "Allow calendar sync for appointment reminders" (requested)

**UX Observations:**
- 3-step booking flow: Find → Explore → Book
- Doctor profiles include patient stories, fees, location
- Consultation modes: private call, chat, or video

**Gaps/Weaknesses (= our opportunities):**
- No free doctor choice in some flows (assigned randomly) — users hate this
- Zero customer support contact within app
- No calendar sync / reminder
- No refund automation — manual process
- Rating dropped significantly due to service quality issues

---

### 3.3 Zocdoc (USA)

| Field | Data |
|---|---|
| **Market** | United States |
| **Downloads** | 1M+ |
| **Rating** | Not prominently listed on Play Store |
| **Business Model** | Free for patients; providers pay per booking |

**Core Features:**
- Search by specialty, symptom, insurance, location, availability, distance, gender
- Real-time appointment availability (book 24/7, see a doctor within 24–72 hours)
- 100,000 providers, 250+ specialties
- Insurance network verification (18,000+ insurance plans including Cigna, UHC, Aetna, BCBS)
- In-person + telehealth appointment booking
- Intake forms completed before the visit (in-app)
- Verified patient reviews and provider profiles (education, professional statement, photo)
- Appointment reminders (automatic)
- Care team view and easy rebooking
- Personalized preventive care recommendations

**Specialties (examples):** Dentist, Therapist, Primary Care, OB-GYN, Dermatologist, Psychiatrist, Pediatrician, Eye Doctor, Orthopedic, Cardiologist + 240+ more

**UX Observations:**
- Insurance-first search flow (differentiator for US market)
- "Book instantly" — real-time slots, no phone calls
- Pre-visit intake forms reduce waiting room time
- Provider profiles are photo-rich with full education background
- Care team section allows tracking all your providers

**Gaps/Weaknesses:**
- US-centric (insurance matching irrelevant for Pakistan/South Asia)
- No AI symptom assessment
- No health vitals tracking
- No pharmacy/lab test ordering
- No chronic care management tools

---

### 3.4 Ada Health (Global)

| Field | Data |
|---|---|
| **Market** | Global (English, German, French, Portuguese, Spanish) |
| **Downloads** | 10M+ |
| **Rating** | 4.6★ (341K reviews — best rating among all analysed) |
| **Business Model** | Free app; B2B licensing to health systems |
| **Certifications** | CE-marked medical device, ISO 27001, EN ISO 13485 |

**Core Features:**
- AI-powered symptom checker (24/7 availability)
- Conversational Q&A flow — answers questions about symptoms
- Evaluates against medical knowledge base of thousands of disorders
- Returns top 3 probable conditions with descriptions and related conditions
- Personalized assessment reports
- Historical assessment report storage (recent versions — users complained this was removed)
- Report sharing — export and share with doctor
- Medical library — articles about conditions, symptoms (doctor-written)
- 5 language support with in-app language switching
- Privacy-first: GDPR compliant, strict data regulations

**UX Observations:**
- Single main action — "Start assessment" — zero cognitive overload
- Conversational UI, not a form
- Clear disclaimer: "not a medical diagnosis, contact urgent care in emergency"
- Medical library is deeply linked (e.g., condition → article → assessment)

**User Sentiment (2026 reviews):**
- ✅ "Gave me a 6-in-10 likelihood of Rheumatoid Arthritis — doctors took 18 months to confirm"
- ✅ "Asks detailed questions, gives top 3 conditions"
- ❌ "Recent update removed saved reports — can't go back to view 2nd/3rd condition"
- ❌ "Less thorough and more clearly AI (the inaccurate kind)" post-update
- ❌ "Previously gave thorough assessments; now feels like a chatbot shortcut"

**Gaps/Weaknesses (= our opportunities):**
- No doctor booking integration (assessment ends with generic "see a doctor" advice)
- No medication reminders or health tracking
- No appointment management
- Recent AI downgrade is alienating loyal users — opportunity to differentiate with more thorough, transparent assessments
- Historical report deletion was a major UX regression

---

### 3.5 Doctor On Demand (USA)

| Field | Data |
|---|---|
| **Market** | United States |
| **Downloads** | 1M+ |
| **Rating** | 4.0★ (84K reviews) / self-reports 4.9★ |
| **Business Model** | Insurance-covered (some $0/visit) or self-pay |
| **Compliance** | HIPAA-compliant, no controlled substances |

**Core Features:**
- **Urgent Care** (24/7): Cold/flu, COVID, sinus, UTI, STD/BV, strep throat, pink eye, skin conditions, ear infections (with digital otoscope)
- **Therapy**: Anxiety, depression, stress, grief, postpartum, PTSD, couples therapy, EMDR, CBT, youth mental health
- **Psychiatry**: Mood disorders, evaluations, medication management, bipolar, ADHD, prescriptions
- **Virtual Primary Care**: Chronic disease management, annual checkups, preventive care, Rx refills
- Board-certified US-based doctors (avg. 15 years experience)
- Choose first-available or schedule ahead
- Prescriptions sent to nearest pharmacy (where medically appropriate)
- Doctor's notes for work/school
- Insurance or self-pay (upfront cost visibility before booking)
- 3-step flow: Create account → Choose provider or schedule → Start video visit
- Visit cost shown upfront (no surprise bills)
- No membership required

**UX Observations:**
- 3-step onboarding + booking flow
- State selector → see average wait time before committing
- Insurance verification integrated into sign-up
- Pre-visit questionnaire for context
- Visit cost always shown before booking

**User Sentiment (2024–2025 reviews):**
- ❌ "Biometric login removed in an update — users furious" (massive UX regression)
- ❌ "New interface: appointment history gone, diagnoses/medication notes vanished"
- ❌ "Support unreachable, long hold times"
- ❌ "Error connecting with provider for child visit"
- ✅ When working, highly rated for speed and quality of care

**Gaps/Weaknesses (= our opportunities):**
- Interface redesigns have destroyed familiar UX — users demand stability
- Biometric login removal is a dealbreaker for repeat users
- Post-visit appointment summary missing in recent versions
- Support channel is unavailable inside the app

---

### 3.6 MyChart by Epic (Global)

| Field | Data |
|---|---|
| **Market** | US primarily, global presence via Epic hospital network |
| **Downloads** | 10M+ |
| **Users** | 190M+ patients |
| **Business Model** | Free for patients at Epic-connected organizations |
| **Powered By** | Epic Systems Corporation (world's largest hospital EHR) |

**Core Features (exhaustive — from official feature list):**

**Health Records:**
- Test results (past + real-time push notification)
- Medications list with instructions
- Allergy list (editable)
- Current health issues
- Immunization history (+ manual additions)
- Preventive care reminders (flu shots, physicals, etc.)
- Health summary dashboard
- Plan of care (condition-specific: meds, tests, goals)
- Medical + family history
- Growth charts (children)
- Health trends (vitals + lab results graphed over time)
- Questionnaires from provider
- Track My Health — device/app linking (Fitbit, Withings, Apple Health) for weight, BP, steps
- EyeCare prescription
- Genetic profile / results
- End-of-life planning documents

**Messaging:**
- Secure messaging with doctor (medical advice)
- Customer service messages
- Medication refill requests
- Specialist referral requests
- Letters from provider
- Call history (care advice + customer service)

**Scheduling & Appointments:**
- After Visit Summary for all past appointments
- Clinical notes from doctor
- Self-scheduling + clinic-contact requests
- Open scheduling (direct slot selection)
- Favorite appointments (shortcuts)
- Fast Pass / waitlist for earlier availability
- eCheck-In (pay copay, verify info, sign documents from home)
- E-Visits (submit symptoms + photos/videos, provider reviews async)
- Video Visits (telehealth)
- Labor/delivery registration
- Find nearest urgent care / ER
- Hello Patient (auto check-in via location tracking)
- Upcoming tests and procedures tracker

**Payments:**
- Billing account summary
- Paperless billing
- Bill payment (bank or credit card)
- Payment plans (auto-monthly)
- Cost estimates before procedures
- Financial assistance application
- Insurance summary (coverages, claims, referrals, benefits)
- Insurance ID card view
- Insurance premium payments

**Preferences:**
- Personal info (language, preferred name, gender identity)
- 2FA (SMS / email numeric code)
- Multi-org account linking (see records across all healthcare orgs)
- Multi-language interface

**Mobile-Specific:**
- Biometric login (fingerprint, Face ID, or 4-digit passcode)
- Apple Watch integration (notifications, appointments, messages, meds)
- MyChart Bedside (in-hospital: schedule, care team messaging, vitals/labs live)
- MyChart Care Companion (care plan: med reminders, educational content, check-ins)

**Family:**
- Proxy access — manage care for children and family members
- Children's growth chart tracking

**UX Observations:**
- Personalized homepage (recently updated May 2026)
- Single sign-on via "MyChart Central" for multi-org access
- Feature availability varies by hospital's Epic configuration

**Gaps/Weaknesses:**
- Feature-bloated for general consumers (designed for Epic hospital network users)
- Requires a healthcare organization that uses Epic — not open sign-up
- Not applicable to self-pay or informal care markets (Pakistan context)
- UI is functional but not visually inspirational

---

## 4. Master Feature Comparison Matrix

**Legend:** ✅ Full | ⚠️ Partial | ❌ Absent | N/A = Not applicable to market

### 4.1 Authentication & Onboarding

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Email/password login | ⚠️ UI only | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Social login (Google/Facebook) | ⚠️ UI only | ❌ | ✅ | ✅ | ✅ | ✅ | ❌ |
| Phone / OTP login | ❌ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Biometric login (Face/Touch ID) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (removed!) | ✅ |
| 2-Factor Authentication | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Session persistence / remember me | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Onboarding slides | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Skip onboarding | ✅ | N/A | N/A | N/A | N/A | N/A | N/A |
| Remember onboarding seen | ❌ | N/A | N/A | N/A | N/A | N/A | N/A |
| Terms & Conditions checkbox | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Forgot password | ⚠️ SnackBar | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

### 4.2 Doctor Discovery

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Doctor listing | ✅ (5 static) | ✅ 25K+ | ✅ 200K+ | ✅ 100K+ | ❌ | ✅ | ✅ (care team) |
| Search by name | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Search by specialty | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Search by condition/symptom | ❌ | ✅ | ✅ | ✅ | ✅ (AI) | ✅ | ✅ |
| Filter by location / city | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Filter by gender | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ |
| Filter by insurance | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ |
| Filter by availability | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ |
| Filter by rating | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ |
| Doctor detail page | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Doctor ratings + reviews | ⚠️ (stars only) | ✅ | ✅ | ✅ (verified) | ❌ | ✅ | ❌ |
| Doctor photo | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Doctor education/credentials | ❌ | ✅ PMDC | ✅ | ✅ | ❌ | ✅ (board-cert) | ✅ |
| Consultation fee shown upfront | ❌ | ✅ | ✅ | ✅ | N/A | ✅ | ✅ |
| Favorite/save doctor | ✅ (in-memory) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| PMDC / license verification | ❌ | ✅ | ❌ | ✅ (US board) | ❌ | ✅ | ✅ |

### 4.3 Appointments

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Book appointment | ⚠️ SnackBar | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Real-time availability calendar | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Appointment reminders / push | ❌ | ✅ | ❌ | ✅ | ❌ | ✅ | ✅ |
| Calendar sync | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Cancel / reschedule | ❌ | ✅ | ⚠️ | ✅ | ❌ | ✅ | ✅ |
| Appointment history | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Pre-visit intake forms | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ eCheck-in |
| eCheck-in / digital check-in | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| After-visit summary | ❌ | ❌ | ✅ | ❌ | ❌ | ⚠️ (removed) | ✅ |
| Waitlist / Fast Pass | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| In-person + telehealth both | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Refund policy | ❌ | ✅ | ⚠️ | ✅ | N/A | ✅ | N/A |

### 4.4 Telemedicine & Communication

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Video consultation | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Chat with doctor | ⚠️ icon only | ✅ | ✅ | ❌ | ❌ | ❌ | ✅ (messaging) |
| Voice call consultation | ❌ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Free follow-up chat | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ | ✅ |
| 24/7 availability | ❌ | ✅ (partial) | ✅ | ✅ | ✅ | ✅ | ❌ |
| E-visit (async: photo + symptoms) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Doctor's note (work/school) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ |
| Prescription sent to pharmacy | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ |
| Specialist referral request | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

### 4.5 AI & Symptom Assessment

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| AI symptom checker | ❌ | ❌ | ⚠️ | ⚠️ | ✅ (flagship) | ❌ | ✅ (basic) |
| Conversational symptom Q&A | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Condition probability report | ❌ | ❌ | ❌ | ❌ | ✅ (top 3) | ❌ | ❌ |
| Assessment report export | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ |
| Assessment history | ❌ | ❌ | ❌ | ❌ | ⚠️ (removed) | ❌ | ✅ |
| Medical article library | ✅ (static) | ✅ | ✅ | ❌ | ✅ | ❌ | ✅ |

### 4.6 Health Monitoring & Records

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Vitals display (HR, weight) | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (real data) |
| Real-time / live vitals | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Wearable sync (Fitbit, Apple Health) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Health trends graphs | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Lab results | ❌ | ✅ (book tests) | ❌ | ❌ | ❌ | ✅ (orders) | ✅ |
| Immunization records | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Medical history (personal/family) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Allergy list | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Preventive care reminders | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ✅ |
| Genetic profile | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

### 4.7 Medications

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Medication list view | ✅ (2 static) | ✅ (order) | ❌ | ❌ | ❌ | ✅ | ✅ |
| Take / skip tracking | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Medication reminders (push) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Prescription upload | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Rx refill request | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ |
| Pharmacy order / delivery | ❌ | ✅ | ✅ | ❌ | ❌ | ✅ (send to pharma) | ✅ |
| Medication instructions | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

### 4.8 Reports & Documents

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Heart rate card | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Weekly progress chart | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Blood group / weight cards | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Report file list | ✅ (2 static) | ✅ | ✅ | ❌ | ✅ (assessment) | ✅ | ✅ |
| Report download / export | ❌ | ✅ | ✅ | ❌ | ✅ | ✅ | ✅ |
| Share report | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| Lab results viewer | ❌ | ✅ (book) | ❌ | ❌ | ❌ | ✅ | ✅ |
| Upload lab results | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Dynamic / real data | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

### 4.9 Notifications

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| In-app notification list | ✅ (4 static) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Push notifications | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Appointment reminders | ❌ | ✅ | ❌ | ✅ | ❌ | ✅ | ✅ |
| Medication reminders | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Test result alerts | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Swipe to dismiss | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Mark as read | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Mark all read | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Empty state with illustration | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Notification categories | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Deep-link on tap | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

### 4.10 Profile & Settings

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| User profile screen | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Edit profile | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Profile photo upload/change | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Health stats summary | ✅ (static) | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Profile completion progress | ✅ (static 70%) | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Family member management | ❌ | ✅ | ✅ | ❌ | ❌ | ✅ | ✅ |
| Logout | ⚠️ no-op | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Dark mode | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Language selection | ❌ | ❌ | ❌ | ❌ | ✅ (5 langs) | ❌ | ✅ |
| Settings screen | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Saved/bookmarked doctors | ⚠️ in-memory | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |

### 4.11 Payments & Insurance

| Feature | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| In-app payment | ❌ | ✅ (wallet+SSL) | ✅ | ✅ | ❌ | ✅ | ✅ |
| Consultation fee shown upfront | ❌ | ✅ | ✅ | ✅ | N/A | ✅ | ✅ |
| Insurance integration | ❌ | ✅ (Jubilee, etc.) | ❌ | ✅ (18K plans) | ❌ | ✅ | ✅ |
| In-app wallet | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Refund policy | ❌ | ✅ | ⚠️ | ✅ | N/A | ✅ | N/A |
| Payment history | ❌ | ✅ | ✅ | ✅ | N/A | ✅ | ✅ |
| Bill pay | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

### 4.12 Design & UX Quality

| Dimension | **Our App** | **oladoc** | **Practo** | **Zocdoc** | **Ada** | **DoctorOD** | **MyChart** |
|---|---|---|---|---|---|---|---|
| Micro-animations | ✅✅✅ Elite | ⚠️ Basic | ⚠️ Basic | ⚠️ Basic | ⚠️ Basic | ⚠️ Basic | ❌ None |
| Hero/shared transitions | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Custom page transitions | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Staggered list animation | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| DraggableScrollableSheet | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Consistent color system | ⚠️ Good but inline | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Custom typography / font | ❌ | ⚠️ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Design token system | ❌ | ⚠️ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Dark mode | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Skeleton / shimmer loading | ❌ | ❌ | ✅ | ✅ | ⚠️ | ✅ | ✅ |
| Empty state illustrations | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ❌ |
| Pull-to-refresh | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Accessibility (screen reader) | ❌ | ⚠️ | ⚠️ | ✅ | ⚠️ | ⚠️ | ✅ |
| Responsive / tablet layout | ❌ | ⚠️ | ⚠️ | ✅ | ✅ | ✅ | ✅ |

---

## 5. Design System Comparison

### 5.1 Color Philosophy

| App | Approach | Primary Color | Notes |
|---|---|---|---|
| **Our App** | Inline hardcoded hex | `#3D7BF7` Blue | Good palette, no `ThemeData` |
| **oladoc** | Brand blue/white | Dark blue | Consistent but flat |
| **Practo** | Green-dominant | `#3DC178` Green | Health/trust associations |
| **Zocdoc** | Teal/white | `#00A699` Teal | Clean, clinical |
| **Ada** | Purple-dark | `#4A1572` Purple | Calm, sophisticated |
| **Doctor OD** | Blue | `#0070D2` Blue | Corporate, trustworthy |
| **MyChart** | Red-white (Epic) | `#E31837` Red | Strong brand, hospital-grade |

**Verdict:** Our `#3D7BF7` blue is a strong, modern, and medically appropriate choice. **Advantage: we can keep it.** The weakness is it's not in a `ThemeData` — any future team member can accidentally diverge.

### 5.2 Typography

| App | Custom Font | Body Size | Heading Weight |
|---|---|---|---|
| **Our App** | ❌ System default | 14–16px | w900 (very heavy) |
| **oladoc** | System | 14px | Bold |
| **Practo** | Custom (Inter) | 14px | SemiBold |
| **Zocdoc** | Custom | 14px | Bold |
| **Ada** | Custom | 15px | Medium |
| **Doctor OD** | Custom | 14px | Bold |
| **MyChart** | System | 14px | SemiBold |

**Gap:** No custom font loaded. `FontWeight.w900` headings in our app are unusually heavy and not consistent with industry norms. Most competitors use `SemiBold (w600)` for headings, `Regular (w400)` for body.

### 5.3 Component Reuse

| App | Shared Widget Library | Design Tokens | Component Docs |
|---|---|---|---|
| **Our App** | ❌ All inline | ❌ Hardcoded | ❌ |
| **oladoc** | ⚠️ Partial | ⚠️ Partial | ❌ |
| **Practo** | ✅ | ✅ | ❌ |
| **Zocdoc** | ✅ | ✅ | ❌ |
| **Ada** | ✅ | ✅ | ❌ |
| **Doctor OD** | ✅ | ✅ | ❌ |
| **MyChart** | ✅ Epic Design | ✅ | ✅ |

**Gap:** The most impactful engineering improvement before scaling the feature set is creating a `lib/shared/widgets/` folder and extracting the app's repeated UI components (button, card, text field, avatar, chip) into reusable widgets with consistent props.

### 5.4 Animation vs. Competitors

This is where our app **stands out against every single competitor.**

| Capability | Our App | Any Competitor |
|---|---|---|
| `AnimationController` stagger on list entry | ✅ | ⚠️ (rare) |
| Hero transitions | ✅ | ❌ (none) |
| Custom page slide + fade | ✅ | ⚠️ (basic) |
| `DraggableScrollableSheet` home | ✅ | ❌ |
| Shake-on-error form | ✅ | ❌ |
| `CustomPainter` animated chart | ✅ | ⚠️ (chart libs) |
| Vitals card tri-state cycling | ✅ | ❌ |
| `AnimatedCrossFade` inline | ✅ | ❌ |
| Elastic splash pop-in | ✅ | ❌ |

**Strategic insight:** None of the 6 competitors have invested in this level of motion design in their patient-facing apps. This is a genuine differentiator worth **preserving and expanding** into the full feature set.

---

## 6. Competitive Weakness Map — Opportunities for Us

These are real pain points from actual user reviews on Google Play, which represent **addressable product opportunities** for our next version.

### 6.1 oladoc Weaknesses → Our Opportunities
| Their Weakness | Our Opportunity |
|---|---|
| Flat, unanimated UI with no delight | Maintain our animation advantage — this directly converts to better first impressions |
| No symptom-based AI assessment | Add a lightweight symptom checker to distinguish from booking-only apps |
| No mental health section | Add a dedicated mental health category with therapist/psychiatrist booking |

### 6.2 Practo Weaknesses → Our Opportunities
| Their Weakness (from real reviews) | Our Opportunity |
|---|---|
| Arbitrary doctor assignment — users can't choose | Give users **full control over doctor selection** with filters and manual pick |
| Doctor cancels last minute, no refund | Build a **transparent cancellation + auto-refund** flow from day one |
| No customer support inside app | Include **in-app support chat / helpline** link prominently |
| No calendar sync for reminders | Add **calendar export (ICS)** for all appointments immediately |
| 77K one-star reviews — trust crisis | Establish trust with **verified doctor badges** (PMDC), transparent bios, and fee clarity |

### 6.3 Ada Health Weaknesses → Our Opportunities
| Their Weakness (from real reviews) | Our Opportunity |
|---|---|
| Assessment reports no longer saved after recent update | Build **persistent assessment history** and make it a highlighted feature |
| AI accuracy degraded — users feel "shortcuts" taken | If we add a symptom checker, keep it **thorough and transparent** (explain why each question is asked) |
| No direct booking after assessment | Bridge the gap: after a symptom assessment, directly offer **"Book a doctor for this condition"** |

### 6.4 Doctor On Demand Weaknesses → Our Opportunities
| Their Weakness (from real reviews) | Our Opportunity |
|---|---|
| Biometric login removed in update | **Never remove biometric login once added** — treat it as a must-have commitment |
| New interface removed appointment history | Commit to preserving **appointment history persistently** |
| Post-visit summary missing after redesign | Design **after-visit summary** as a first-class screen from day one |
| Support unreachable inside app | Provide an **in-app support shortcut** (phone, chat, or email) on the profile screen |

### 6.5 MyChart Weaknesses → Our Opportunities
| Their Weakness | Our Opportunity |
|---|---|
| Requires an Epic-connected hospital — not self-serve | Our app can target **any patient** without needing a hospital partnership |
| UI is purely functional, zero visual delight | Our animation advantage is a clear win in a category where MyChart looks dated |
| Feature-bloated for casual users | Offer a **progressive disclosure** UX: simple for new users, depth for power users |

---

## 7. Prioritized Gap Register

Each gap is rated on two axes:
- **Impact** — How much value does filling this gap deliver to a user? (H/M/L)
- **Effort** — How complex is it to build? (H/M/L)

Priority tiers:
- **P0** — App is broken/unusable without this. Must fix before anything else.
- **P1** — Core healthcare value. App cannot compete without this.
- **P2** — Engagement/retention. Users will churn without this.
- **P3** — Competitive parity. Expected by users who've used competitors.
- **P4** — Differentiators. Things that make us better than competitors.

---

### P0 — Critical Blockers (Zero Users Can Be Retained Without These)

| # | Gap | Impact | Effort | Notes |
|---|---|---|---|---|
| P0-1 | **Real authentication backend** | H | M | Firebase Auth is the fastest path: `firebase_auth`. Supports email/password + Google + phone OTP out of the box. |
| P0-2 | **Session persistence** | H | L | Once auth exists, use `firebase_auth`'s `authStateChanges` — auto-solved. |
| P0-3 | **State management layer** | H | M | Without this, every screen beyond auth needs a full rewrite later. Add `riverpod` (`flutter_riverpod`) before building any backend-connected screen. |
| P0-4 | **Remember onboarding seen** | M | L | `shared_preferences` — store a single bool. Prevents every launch resetting to onboarding. |
| P0-5 | **Logout actually works** | H | L | Wire the logout `ListTile` in Profile to `FirebaseAuth.instance.signOut()` → navigate to Auth. |

---

### P1 — Core Healthcare Features (Cannot Call This a Healthcare App Without These)

| # | Gap | Impact | Effort | Notes |
|---|---|---|---|---|
| P1-1 | **Real appointment booking flow** | H | H | Core product. Needs: doctor detail page → date/time picker → confirmation → backend write. Use `table_calendar` + Firestore. |
| P1-2 | **Doctor detail page** | H | M | Full screen with photo, bio, credentials, fee, available slots, reviews. Currently a SnackBar. |
| P1-3 | **Real doctor data from API** | H | M | Replace the 5 hardcoded `_Doctor` objects. Either fetch from a backend or mock a Firestore collection. |
| P1-4 | **Appointment history screen** | H | M | Listed in Profile → "Appointment" menu item. Firestore query `appointments` collection filtered by user ID. |
| P1-5 | **Real notification delivery (push)** | H | M | `firebase_messaging` + FCM. Appointment confirmations, medication reminders, report-ready alerts. |
| P1-6 | **Search bar actually works** | H | M | The search bar in Home is currently a `TextField` decoration with no logic. Wire to a search query on the doctor list. |
| P1-7 | **Specialty filter / category tabs** | M | M | On the TopDoctors page: add `TabBar` or a horizontal chip row for specialty filtering. |

---

### P2 — Engagement & Retention (Users Will Stop Coming Back Without These)

| # | Gap | Impact | Effort | Notes |
|---|---|---|---|---|
| P2-1 | **Medication reminders** | H | M | `flutter_local_notifications` + time-based scheduling. The medication list already exists — just needs trigger logic. |
| P2-2 | **Real health data for Reports screen** | H | H | Connect Reports screen to actual user data (Firestore stored vitals, weight, HR). Charts already exist — just need real data sources. |
| P2-3 | **Notification deep-linking** | M | M | Tapping a notification should navigate to the relevant screen (appointment, report, medication). Use `go_router` for named routes + deep-link handling. |
| P2-4 | **Edit profile** | M | M | Profile screen has no edit button. Add: name, photo (camera/gallery via `image_picker`), age, gender, blood group. |
| P2-5 | **Bookmark articles** | M | L | Articles have a `Icons.bookmark_border` icon with no state. Wire to Firestore `savedArticles` subcollection under user doc. |
| P2-6 | **Profile completion — make it real** | M | M | The 70% ring is static. Make it calculate based on actual filled fields (name, photo, blood group, weight, etc.). |
| P2-7 | **Appointment reminders** | H | M | Push notification via FCM 24h and 1h before appointment time. |

---

### P3 — Competitive Parity (Expected by Users Who've Used Any Competitor)

| # | Gap | Impact | Effort | Notes |
|---|---|---|---|---|
| P3-1 | **Doctor fee shown on card** | M | L | Add a fee field to the `_Doctor` model and display on the card. Users expect it before booking. |
| P3-2 | **Refund / cancellation policy** | M | L | A static info sheet is sufficient for now. Link from appointment confirmation screen. |
| P3-3 | **In-app support contact** | M | L | Add a "Help / Contact Us" list item in Profile → opens `url_launcher` to email or helpline URL. |
| P3-4 | **Verified doctor badge** | M | L | Visual badge on doctor card (e.g., "PMDC Verified"). Can be a flag on the data model. Competitor oladoc does this. |
| P3-5 | **Ambulance quick action works** | M | M | The "Ambulance" button currently does nothing. Link to `url_launcher` → `tel:1122` (Pakistan emergency) or a mapped nearest hospital. |
| P3-6 | **Skeleton / shimmer loading states** | M | M | `shimmer` package. Show while fetching doctor list, reports, notifications — eliminates the "empty screen flash." |
| P3-7 | **Pull-to-refresh** | M | L | `RefreshIndicator` wrapper on all list screens. |
| P3-8 | **Named routes / go_router** | M | M | Replace all `Navigator.push` calls with `go_router` named routes. Enables deep-linking and prevents navigation spaghetti at scale. |

---

### P4 — Differentiators (Things That Would Make Us Better Than Any Competitor)

| # | Gap / Opportunity | Impact | Effort | Notes |
|---|---|---|---|---|
| P4-1 | **Symptom checker → book doctor bridge** | H | H | After running an assessment, offer "Book a [specialty] doctor for this condition" — no competitor connects symptom assessment directly to booking. |
| P4-2 | **Saved assessment history** | H | M | Ada removed this and users are furious. We can win those users by guaranteeing it's always available. |
| P4-3 | **Transparent after-visit summary** | H | M | Doctor On Demand removed this and users left. Build it as a permanent record. |
| P4-4 | **User-chosen doctor (no arbitrary assignment)** | H | M | Practo's #1 complaint. Our filter + manual select approach already starts this journey. |
| P4-5 | **In-app helpline / live chat support** | M | H | Every competitor except oladoc has poor in-app support. A simple floating "Chat with Support" shortcut would stand out. |
| P4-6 | **Dark mode** | M | M | No competitor currently offers it. In `ThemeData`, add a dark theme and wire to `MediaQuery.platformBrightness`. |
| P4-7 | **Custom font (Poppins or Inter)** | M | L | Add to `pubspec.yaml`. Takes 30 minutes, immediately elevates perceived quality above all competitors except Zocdoc/Practo. |
| P4-8 | **ThemeData centralization** | M | L | Extract all inline colors to a `AppTheme` class with `ThemeData`. Prevents future color drift. 2-hour job now vs. days later. |
| P4-9 | **Shared widget library** | M | M | `lib/shared/widgets/` — extract `AppButton`, `AppCard`, `AppTextField`, `DoctorAvatarWidget`. Foundation for all P1–P3 work. |
| P4-10 | **Calendar export (ICS) for appointments** | M | M | Practo users requested this. `add2calendar` package. Allows native calendar reminders without push infrastructure. |

---

## 8. Recommended Roadmap

> Dependencies flow downward. Each milestone builds on the previous.

---

### Milestone 0 — Foundation Sprint (Before Any Feature Work)
**Estimated scope: ~1–2 weeks**

These items unlock everything else. Skip them and every subsequent feature will need a rewrite.

| Task | Why First | Package |
|---|---|---|
| Add `flutter_riverpod` | All state management depends on this | `flutter_riverpod ^2.x` |
| Add `go_router` | All navigation deep-linking depends on this | `go_router ^14.x` |
| Add `firebase_core` + `firebase_auth` | Auth is P0-1 | `firebase_core`, `firebase_auth` |
| Add `cloud_firestore` | Data layer for all P1 features | `cloud_firestore` |
| Create `AppTheme` class | Design token centralization | (no package — dart class) |
| Create `lib/shared/widgets/` | Reusable button, card, text field | (no package) |
| Add custom font (Poppins/Inter) | Instant quality lift, 30-min job | `pubspec.yaml` font entry |
| Wire `shared_preferences` for onboarding flag | P0-4 | `shared_preferences` |

---

### Milestone 1 — Auth & User Session
**Depends on:** Milestone 0

| Task | Gap | 
|---|---|
| Real email/password sign up/in via Firebase Auth | P0-1 |
| Google Sign In via Firebase | P0-1 |
| Session persistence via `authStateChanges` | P0-2 |
| Functional logout in Profile | P0-5 |
| Remember onboarding flag | P0-4 |
| Forgot password → Firebase email reset | (existing SnackBar) |
| User document created in Firestore on signup | Prerequisite for P1 features |

---

### Milestone 2 — Real Doctor Data + Booking Core
**Depends on:** Milestone 1

| Task | Gap |
|---|---|
| Seed Firestore with doctor data (or build admin panel) | P1-3 |
| TopDoctors page reads from Firestore | P1-3 |
| Specialty filter tabs on TopDoctors | P1-7 |
| Doctor search bar works | P1-6 |
| Doctor detail page (full screen) | P1-2 |
| Date/time picker → availability calendar | P1-1 |
| Appointment booking writes to Firestore | P1-1 |
| Appointment confirmation screen | P1-1 |
| Doctor fee displayed on card | P3-1 |
| Verified doctor badge | P3-4 |

---

### Milestone 3 — Post-Booking Experience
**Depends on:** Milestone 2

| Task | Gap |
|---|---|
| Appointment history screen (Profile → Appointment) | P1-4 |
| After-visit summary screen | P4-3 |
| Cancellation flow + refund policy info | P3-2 |
| Push notifications via FCM | P1-5 |
| Appointment reminder push (24h + 1h before) | P2-7 |
| Notification deep-linking via `go_router` | P2-3 |
| Calendar export (ICS) | P4-10 |

---

### Milestone 4 — Health Data & Reports
**Depends on:** Milestone 1

| Task | Gap |
|---|---|
| Edit profile (name, photo, blood group, weight, DOB) | P2-4 |
| `image_picker` for profile photo upload | P2-4 |
| Profile completion calculated from real fields | P2-6 |
| Health data stored in Firestore (weight, HR, etc.) | P2-2 |
| Reports screen reads real user data | P2-2 |
| Medication list stored in Firestore | — |
| Medication take/untake synced | — |
| Medication reminder notifications | P2-1 |
| Pull-to-refresh on all list screens | P3-7 |
| Shimmer loading on all data screens | P3-6 |

---

### Milestone 5 — Polish & Differentiation
**Depends on:** Milestones 2–4

| Task | Gap |
|---|---|
| Symptom checker UI (conversational Q&A) | P4-1 |
| Symptom assessment → "Book for this condition" CTA | P4-1 |
| Assessment history (persistent) | P4-2 |
| Bookmark articles (save to Firestore) | P2-5 |
| In-app support / helpline shortcut | P3-3 |
| Ambulance button → `url_launcher` to emergency | P3-5 |
| Dark mode (`ThemeData.dark()`) | P4-6 |
| Full accessibility pass (`Semantics` labels) | — |
| Localization (Urdu for Pakistan market) | — |

---

### Recommended Flutter Package Summary

| Category | Package | Version |
|---|---|---|
| State management | `flutter_riverpod` | ^2.6.x |
| Navigation | `go_router` | ^14.x |
| Auth | `firebase_auth` | ^5.x |
| Database | `cloud_firestore` | ^5.x |
| Storage | `firebase_storage` | ^12.x |
| Push notifications | `firebase_messaging` | ^15.x |
| Local notifications | `flutter_local_notifications` | ^18.x |
| Shared preferences | `shared_preferences` | ^2.x |
| Image picker | `image_picker` | ^1.x |
| URL launcher | `url_launcher` | ^6.x |
| Calendar | `table_calendar` | ^3.x |
| Calendar export | `add2calendar` | ^3.x |
| Shimmer loading | `shimmer` | ^3.x |
| Chart library | `fl_chart` | ^0.x |
| HTTP client | `dio` | ^5.x |

---

## Appendix — Feature Count Summary

| App | Estimated Implemented Features (of ~70 surveyed) | Notes |
|---|---|---|
| **Our App** | ~35 complete / ~22 UI-only | World-class animations, zero backend |
| **oladoc** | ~50 | Best regional fit; functional UI, no animation |
| **Practo** | ~55 | Large scale but trust/support issues |
| **Zocdoc** | ~60 | US-focused; insurance-first; strong booking |
| **Ada Health** | ~25 (narrow scope) | Best-in-class AI symptom checker |
| **Doctor On Demand** | ~50 | Strong telemedicine; UX regressions hurting it |
| **MyChart** | ~85+ | Most feature-complete; requires Epic hospital |

---

*End of Gap Analysis — Healthcare App v1.0 → v2.0 Planning Document*  
*Sources: Google Play Store listings (May 2026), oladoc.com, ada.com, doctorondemand.com, mychart.org/Features, project source code audit (`PROJECT_AUDIT_REPORT.md`)*
