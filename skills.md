# FlutterJobs - Platform Skills & Architecture Context

## 📌 Project Overview
FlutterJobs is a common job search, resume builder, and automated application platform.
- **Initial Focus**: Flutter / Dart ecosystem jobs.
- **Location Preference Rules**:
  - **India Office/Hybrid Roles**: Strictly located in **Bengaluru (Bangalore), Karnataka**.
  - **Other Indian Cities (Pune, NCR, Hyderabad, etc.)**: Strictly **Remote Only**.
  - **Worldwide Remote**: Open to candidates in India & Global Remote.
- **Career Level Coverage**: All levels from **Junior / Intern**, **Mid-Level**, **Senior**, **Lead Engineer**, to **Solutions Architect**.
- **Future Scope**: Generic multi-stack platform (Java, Kotlin, React, Python, etc.).
- **Core Goal**: Aggregate jobs, build resumes, tailor resumes dynamically based on job requirements, and assist users in directly applying via web links or recruiter emails.

---

## 🏗️ Architecture Stack
* **Database**: Supabase PostgreSQL (Relational schema with JSONB support & RLS).
* **Backend API**: Node.js + Express.js REST API server.
* **Frontend Client**: Flutter Multiplatform App (Android + iOS + Web).

---

## 🛠️ Supported Tech Stacks & Skill Matrix

### 1. Flutter / Dart (Initial Niche)
* **Core Concepts**: Dart 3.0+, Flutter SDK, Cross-platform (Android, iOS, Web, Desktop).
* **State Management**: BLoC / Cubit, Riverpod, Provider, GetX.
* **Architecture**: Clean Architecture, MVVM, Feature-first architecture.
* **Native Integration**: MethodChannel, EventChannel, FFI, Platform Views.
* **Networking & DB**: Dio, Http, Hive, Isar, Drift (SQLite), Supabase Client.
* **CI/CD & Testing**: Codemagic, Fastlane, GitHub Actions, Unit / Widget / Integration Tests.

### 2. Future Generic Expansion Stacks
* **Java & Kotlin (Android)**: Android SDK, Jetpack Compose, Views, Coroutines, Hilt/Dagger, Room, Retrofit.
* **Frontend / Web**: React, Vue, TypeScript, HTML/CSS.
* **Backend**: Node.js (Express), Python (FastAPI/Django), Go, Java (Spring Boot).

---

## 🎯 Job Aggregation & Filtering Criteria

* **Location Policy**:
  * `Bengaluru, KA`: Preferred location for Hybrid & Full-Time office roles in India.
  * `Remote (India)`: 100% remote roles for candidates anywhere across India.
  * `Worldwide Remote`: Global remote roles open to India candidates.
* **Career Experience Levels**:
  * `🌱 JUNIOR`: Internships, Fresh Graduates, Entry-Level Developers (0 - 2 years).
  * `⚡ MID`: Mid-Level Software Engineers (2 - 5 years).
  * `🚀 SENIOR`: Senior Flutter Engineers (5 - 8 years).
  * `👑 LEAD`: Lead / Staff Engineers & Team Leads (8+ years).
  * `🏛️ ARCHITECT`: Mobile & Cross-Platform Solutions Architects (10+ years).
* **Job Types**:
  * `REMOTE`
  * `FULLTIME`
  * `HYBRID`
  * `CONTRACT`

---

## 📄 Resume Builder & AI Tailoring System

1. **Master Profile**: Stores comprehensive user experience, skills inventory, projects, and achievements.
2. **Requirement Extraction**: Parses Job Descriptions (JDs) for core required skills and responsibilities.
3. **Dynamic Resume Generator**:
   * Rewrites/reorders experience bullet points to emphasize JD matching keywords.
   * Highlights relevant tech stack skills for ATS (Applicant Tracking System) optimization.
   * Generates exportable PDF/HTML tailored resumes.
4. **Application Dispatcher**:
   * Direct application link redirection (Lever, Greenhouse, Workday, etc.).
   * One-click email application drafting with tailored resume attached.

---

## 🗺️ Execution Strategy & System Roadmap

1. **Web Portal & Backend API (Phase 1)**:
   * Node.js + Express REST API with Supabase PostgreSQL integration.
   * Automated job fetcher for Flutter remote, hybrid, and fulltime jobs enforcing Bengaluru for hybrid/office and Remote for other cities.
   * Flutter Multiplatform App (Android, iOS, Web) for job feed, job details, and resume builder.
2. **AI Resume Engine & Application Automation (Phase 2)**:
   * JD parsing and keyword-matching tailored resume builder.
   * Automated email dispatcher service.
3. **Android Client Enhancements & Notifications (Phase 3)**:
   * Java / Kotlin Android native extensions if needed.
   * Push notifications for targeted job alerts and quick application triggers.
