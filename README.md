# 🚀 FlutterJobs Platform (Phase 1)

**FlutterJobs** is a common job search, resume builder, and multi-platform application ecosystem designed for software developers, starting with the **Flutter & Cross-Platform** ecosystem and scaling generically across all tech stacks.

---

## 🌟 Key Features (Phase 1 Complete)

* **🌐 Multi-Platform Aggregated Job Feed**: Aggregates job postings from major job portals and platforms including **Naukri.com**, **Indeed**, **LinkedIn Jobs**, **Instahyre**, **Foundit**, **Remotive**, and **WeWorkRemotely**.
* **🎯 Location & Work Policy**:
  * **India Hybrid / Full-Time**: Focused on **Bengaluru (Bangalore), KA**.
  * **Other Indian Cities**: 100% **Remote (India)**.
  * **Worldwide Remote**: Open to candidates globally and in India.
* **🌱 Career Level Coverage**: Full spectrum support across **Junior / Intern** (0-2 yrs), **Mid-Level** (2-5 yrs), **Senior** (5-8 yrs), **Lead Engineer** (8+ yrs), and **Solutions Architect** (10+ yrs).
* **🎛️ Multi-Select Filters**: Filter simultaneously by multiple Career Levels, Regions, and Job Types (`REMOTE`, `FULLTIME`, `HYBRID`, `CONTRACT`).
* **🕒 Human-Readable Posted Dates**: Real-time relative posting timestamps on job cards and detail pages (e.g. `2h ago`, `Yesterday`).
* **⚡ Real-Time Automated Sync**: Node.js background timer continuously fetches and links new job arrivals from external feeds every 10 minutes.
* **🔗 Direct 1-Click Company Apply**: Direct redirect to verified **HTTP 200 OK** company career portals (Razorpay, Postman, Flipkart, Swiggy, BrowserStack, Google, Amazon, etc.) or prefilled recruiter email client drafts.
* **🤖 Continuous Deployment via Git**: Includes GitHub Actions workflow (`.github/workflows/deploy.yml`) that automatically builds and deploys your Flutter Web app live online whenever you push to `main`!
* **📄 Master Resume Builder**: Profile management for candidate skills, work history, projects, and contact info.

---

## 🏗️ Tech Stack & System Architecture

```
                               ┌──────────────────────────┐
                               │  Job Feeds & APIs        │
                               │ (Naukri, LinkedIn, etc.) │
                               └────────────┬─────────────┘
                                            │ (Real-time Ingestion)
                                            ▼
┌──────────────────┐           ┌──────────────────────────┐
│  Flutter Web     │ ◄────────►│ Node.js + Express API    │
│ (Web Portal)     │           │ (Port 5001 REST Service) │
└──────────────────┘           └────────────┬─────────────┘
                                            │
┌──────────────────┐                        ├──► Supabase PostgreSQL DB
│ Flutter Android  │ ◄──────────────────────┤──► Automated Sync Timer
│ & iOS Mobile App │                        └──► Master Resume Storage
└──────────────────┘
```

* **Backend API**: Node.js + Express.js REST API (`backend/`).
* **Database**: Supabase PostgreSQL (`database/schema.sql`).
* **Frontend App**: Flutter Multiplatform (`flutter_app/`) for Web, Android, and iOS.
* **CI/CD Deployment**: GitHub Actions & GitHub Pages (`.github/workflows/deploy.yml`).

---

## 📂 Project Structure

```
flutterJobs/
├── .github/workflows/        # CI/CD GitHub Actions for auto-deploying Web to GitHub Pages
│   └── deploy.yml
├── backend/                  # Node.js + Express REST API Server
│   ├── src/
│   │   ├── config/           # Supabase client setup
│   │   ├── routes/           # REST endpoints (/api/jobs, /api/resumes)
│   │   ├── services/         # Job aggregator and feed sync engine
│   │   ├── app.js            # Express application setup
│   │   └── server.js         # Entry point with 10-min background sync
│   ├── .env.example          # Environment variable template
│   └── package.json          # Node dependencies
├── database/
│   └── schema.sql            # Supabase PostgreSQL database schema
├── flutter_app/              # Flutter Multiplatform Client (Android, iOS, Web)
│   ├── lib/
│   │   ├── models/           # Dart data models (Job, Resume)
│   │   ├── screens/          # UI Screens (Feed, Detail, Resume Builder)
│   │   ├── services/         # API HTTP Client Service
│   │   ├── utils/            # Relative Date Formatter
│   │   └── main.dart         # Flutter entry point with Web Scroll Behavior
│   └── pubspec.yaml          # Flutter dependencies
├── run.sh                    # Unified startup script (Backend + Flutter Web)
├── skills.md                 # Architecture, Tech Matrix & Context Reference
└── README.md                 # Project Documentation
```

---

## 🌐 Automated Web Deployment via Git

Every time you push code to `main` branch (`git push -u origin main`), GitHub Actions will automatically:
1. Compile your Flutter Web application.
2. Publish it live on **GitHub Pages**: `https://kalpeshsomani007.github.io/flutterJobs/`

---

## 🚀 How to Run Locally

### Quick Start (One Command)
Run the executable startup script:
```bash
./run.sh
```
*This installs dependencies, starts the Node.js API on port `5001`, and launches the Flutter App in Google Chrome.*

### Manual Setup
1. **Start Backend API**:
   ```bash
   cd backend
   npm install
   npm start
   ```
2. **Start Flutter App**:
   ```bash
   cd flutter_app
   flutter run -d chrome
   ```

---

## 🗺️ Future Roadmap
* **Phase 2**: AI-Powered Resume Tailoring Engine (matching Job Descriptions to bullet points & ATS optimization).
* **Phase 3**: Push Notifications & Native Android/iOS extensions.
