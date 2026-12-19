const express = require('express');
const router = express.Router();
const supabase = require('../config/supabase');

// In-memory fallback resume store
let sampleMasterResume = {
  id: "resume-001",
  userId: "user-123",
  title: "Flutter & Mobile Developer Master Resume",
  summary: "Results-driven Software Engineer specializing in cross-platform mobile app development with Flutter & Dart. Experienced in building clean UI, integrating state management (BLoC/Riverpod), and connecting REST APIs.",
  contactEmail: "developer@example.com",
  phone: "+1 (555) 019-2834",
  githubUrl: "https://github.com/developer",
  linkedinUrl: "https://linkedin.com/in/developer",
  portfolioUrl: "https://developer.dev",
  skills: [
    "Flutter", "Dart", "BLoC", "Riverpod", "Java", "Kotlin",
    "MethodChannels", "REST APIs", "Firebase", "Git", "CI/CD"
  ],
  experiences: [
    {
      company: "Tech Solutions Inc.",
      role: "Flutter Developer",
      duration: "2022 - Present",
      bullets: [
        "Architected and deployed a multi-platform Flutter app for 50K+ active users.",
        "Implemented BLoC state management to separate business logic from UI.",
        "Reduced app load time by 35% through dynamic image caching and lazy loading."
      ]
    },
    {
      company: "Mobile Software Labs",
      role: "Android Developer",
      duration: "2020 - 2022",
      bullets: [
        "Developed native Android apps using Java and Kotlin with MVVM architecture.",
        "Built REST API client integrations using Retrofit and Room database persistence."
      ]
    }
  ],
  projects: [
    {
      name: "FlutterJob Aggregator App",
      link: "https://github.com/developer/flutterjobs",
      description: "Cross-platform app fetching remote Flutter jobs, building resumes, and enabling 1-click application triggers."
    }
  ],
  education: [
    {
      degree: "B.S. in Computer Science",
      institution: "Tech University",
      year: "2020"
    }
  ]
};

// GET /api/resumes - Get master resume profile
router.get('/', async (req, res) => {
  res.json({
    success: true,
    data: sampleMasterResume
  });
});

// POST /api/resumes - Create or update master resume
router.post('/', async (req, res) => {
  const updatedResume = { ...sampleMasterResume, ...req.body, updatedAt: new Date().toISOString() };
  sampleMasterResume = updatedResume;
  res.json({
    success: true,
    message: "Master resume updated successfully",
    data: updatedResume
  });
});

module.exports = router;
