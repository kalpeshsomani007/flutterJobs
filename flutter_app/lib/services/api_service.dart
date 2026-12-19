import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job.dart';
import '../models/resume.dart';

class ApiService {
  // Configurable API base URL (Default: localhost for web/desktop, use 10.0.2.2 for Android Emulator)
  static const String baseUrl = 'http://localhost:5001/api';

  /// Fetches job listings with optional filters (search keyword, job type filter, region, experience level)
  static Future<List<Job>> fetchJobs({String? search, String? jobType, String? region, String? experienceLevel}) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (jobType != null && jobType != 'ALL') queryParams['job_type'] = jobType;
      if (region != null && region != 'ALL') queryParams['region'] = region;
      if (experienceLevel != null && experienceLevel != 'ALL') queryParams['experience_level'] = experienceLevel;

      final uri = Uri.parse('$baseUrl/jobs').replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          final List list = decoded['data'];
          return list.map((item) => Job.fromJson(item)).toList();
        }
      }
    } catch (e) {
      // Fallback to initial seed jobs if server is offline
    }
    return _getFallbackJobs(search: search, jobType: jobType, region: region, experienceLevel: experienceLevel);
  }

  /// Fetches a single detailed job by ID
  static Future<Job?> fetchJobById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/jobs/$id')).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          return Job.fromJson(decoded['data']);
        }
      }
    } catch (e) {
      // Fallback
    }
    final fallbackList = _getFallbackJobs();
    return fallbackList.firstWhere((j) => j.id == id, orElse: () => fallbackList.first);
  }

  /// Fetches user master resume
  static Future<MasterResume?> fetchMasterResume() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/resumes')).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          return MasterResume.fromJson(decoded['data']);
        }
      }
    } catch (e) {
      // Fallback
    }
    return MasterResume(
      id: "resume-001",
      title: "Flutter & Mobile Engineer Resume",
      summary: "Passionate cross-platform developer specializing in Flutter, Dart, BLoC, and Native Android integration.",
      contactEmail: "candidate@example.com",
      phone: "+1 (555) 019-2834",
      githubUrl: "https://github.com/flutterdev",
      linkedinUrl: "https://linkedin.com/in/flutterdev",
      skills: ["Flutter", "Dart", "BLoC", "Riverpod", "Java", "Kotlin", "REST APIs", "Firebase"],
      experiences: [
        WorkExperience(
          company: "AppStudio Tech",
          role: "Flutter Developer",
          duration: "2022 - Present",
          bullets: [
            "Built and scaled multiplatform app with 50K+ downloads.",
            "Integrated BLoC architecture and custom Native plugins."
          ],
        )
      ],
      projects: [
        ProjectItem(
          name: "FlutterJobs Platform",
          link: "https://github.com/flutterjobs",
          description: "Cross-platform job finder and resume tailoring app.",
        )
      ],
    );
  }

  static List<Job> _getFallbackJobs({String? search, String? jobType, String? region, String? experienceLevel}) {
    List<Job> mockList = [
      Job(
        id: "jun-001",
        title: "Junior Flutter Developer (Remote India)",
        company: "AppStudio Remote",
        location: "Remote (India)",
        region: "INDIA",
        experienceLevel: "JUNIOR",
        jobType: "REMOTE",
        category: "Mobile Development",
        techStack: ["Flutter", "Dart", "Provider", "REST APIs"],
        description: "Entry-level role for junior developers passionate about Flutter.",
        requirements: ["0 - 2 years experience with Flutter & Dart"],
        salaryRange: r"₹6,000,000 - ₹10,000,000 / year (₹6L - ₹10L)",
        applyType: "LINK",
        applyUrl: "https://appstudio.io",
        sourceName: "Remote India",
        postedAt: "Just now",
      ),
      Job(
        id: "mid-001",
        title: "Mid-Level Flutter Engineer (Remote - India)",
        company: "BrowserStack",
        location: "Remote (India)",
        region: "INDIA",
        experienceLevel: "MID",
        jobType: "REMOTE",
        category: "Developer Tools",
        techStack: ["Flutter", "Dart", "CI/CD", "Testing"],
        description: "Work 100% remotely from anywhere in India.",
        requirements: ["2 - 4 years experience in Flutter development"],
        salaryRange: r"₹15,000,000 - ₹22,000,000 / year (₹15L - ₹22L)",
        applyType: "LINK",
        applyUrl: "https://browserstack.com",
        sourceName: "Remote India",
        postedAt: "1 day ago",
      ),
      Job(
        id: "snr-001",
        title: "Senior Flutter Engineer (Worldwide Remote)",
        company: "GitLab Remote",
        location: "Worldwide Remote (Open to India)",
        region: "WORLDWIDE",
        experienceLevel: "SENIOR",
        jobType: "REMOTE",
        category: "SaaS Mobile",
        techStack: ["Flutter", "Dart", "BLoC", "MethodChannel"],
        description: "Senior 100% remote Flutter developer position.",
        requirements: ["5+ years mobile engineering background"],
        salaryRange: r"$100,000 - $130,000 USD / year",
        applyType: "LINK",
        applyUrl: "https://gitlab.com",
        sourceName: "GitLab",
        postedAt: "2 days ago",
      ),
      Job(
        id: "snr-002",
        title: "Senior Flutter Developer (Hybrid - Bengaluru)",
        company: "Razorpay Partner",
        location: "Bengaluru, KA (Hybrid)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "HYBRID",
        category: "Fintech",
        techStack: ["Flutter", "Dart", "BLoC", "Java"],
        description: "Build payment checkout mobile SDKs in Flutter.",
        requirements: ["4+ years experience with Flutter & Dart"],
        salaryRange: r"₹18,000,000 - ₹28,000,000 / year (₹18L - ₹28L)",
        applyType: "LINK",
        applyUrl: "https://razorpay.com",
        sourceName: "Direct",
        postedAt: "Just now",
      ),
      Job(
        id: "lead-001",
        title: "Lead Flutter Engineer (Hybrid)",
        company: "Swiggy Mobile Labs",
        location: "Hyderabad, TS (Hybrid)",
        region: "INDIA",
        experienceLevel: "LEAD",
        jobType: "HYBRID",
        category: "Consumer Mobile",
        techStack: ["Flutter", "Riverpod", "Google Maps SDK"],
        description: "Lead mobile feature development for consumer apps.",
        requirements: ["6+ years total mobile application experience"],
        salaryRange: r"₹24,000,000 - ₹35,000,000 / year (₹24L - ₹35L)",
        applyType: "EMAIL",
        applyEmail: "careers@swiggy.in",
        sourceName: "Swiggy",
        postedAt: "3 days ago",
      ),
      Job(
        id: "arch-001",
        title: "Mobile Solutions Architect (Worldwide Remote)",
        company: "Enterprise Cloud",
        location: "Worldwide Remote",
        region: "WORLDWIDE",
        experienceLevel: "ARCHITECT",
        jobType: "REMOTE",
        category: "Enterprise Architecture",
        techStack: ["Flutter Architecture", "Java", "Kotlin"],
        description: "Define multi-platform mobile strategy.",
        requirements: ["8+ years architecture experience"],
        salaryRange: r"$130,000 - $160,000 USD / year",
        applyType: "LINK",
        applyUrl: "https://enterprisecloud.com",
        sourceName: "Global Tech",
        postedAt: "4 days ago",
      ),
    ];

    List<Job> filtered = [...mockList];
    if (jobType != null && jobType != 'ALL') {
      filtered = filtered.where((j) => j.jobType == jobType).toList();
    }
    if (region != null && region != 'ALL') {
      filtered = filtered.where((j) => j.region == region).toList();
    }
    if (experienceLevel != null && experienceLevel != 'ALL') {
      filtered = filtered.where((j) => j.experienceLevel == experienceLevel).toList();
    }
    if (search != null && search.isNotEmpty) {
      final s = search.toLowerCase();
      filtered = filtered.where((j) =>
          j.title.toLowerCase().contains(s) ||
          j.company.toLowerCase().contains(s) ||
          j.techStack.any((t) => t.toLowerCase().contains(s))).toList();
    }

    // Smart fallback if strict combination was empty
    if (filtered.isEmpty && (jobType != 'ALL' || experienceLevel != 'ALL' || region != 'ALL')) {
      if (experienceLevel != null && experienceLevel != 'ALL') {
        final levelMatches = mockList.where((j) => j.experienceLevel == experienceLevel).toList();
        if (levelMatches.isNotEmpty) return levelMatches;
      }
      if (jobType != null && jobType != 'ALL') {
        final typeMatches = mockList.where((j) => j.jobType == jobType).toList();
        if (typeMatches.isNotEmpty) return typeMatches;
      }
    }

    return filtered.isNotEmpty ? filtered : mockList;
  }
}
