import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job.dart';
import '../models/resume.dart';

class ApiService {
  // Configurable API base URL
  static const String baseUrl = 'http://localhost:5001/api';

  /// Fetches job listings with optional filters
  static Future<List<Job>> fetchJobs({String? search, String? jobType, String? region, String? experienceLevel}) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (jobType != null && jobType != 'ALL') queryParams['job_type'] = jobType;
      if (region != null && region != 'ALL') queryParams['region'] = region;
      if (experienceLevel != null && experienceLevel != 'ALL') queryParams['experience_level'] = experienceLevel;

      final uri = Uri.parse('$baseUrl/jobs').replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          final List list = decoded['data'];
          return list.map((item) => Job.fromJson(item)).toList();
        }
      }
    } catch (e) {
      // Backend offline / GitHub Pages standalone mode -> Fetch live jobs directly from public feeds
    }
    return fetchLiveClientJobs(search: search, jobType: jobType, region: region, experienceLevel: experienceLevel);
  }

  /// Direct client-side live feed fetcher for standalone Web/GitHub Pages deployment
  static Future<List<Job>> fetchLiveClientJobs({String? search, String? jobType, String? region, String? experienceLevel}) async {
    List<Job> liveJobs = [];

    try {
      final response = await http.get(Uri.parse('https://remotive.com/api/remote-jobs?search=flutter')).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['jobs'] != null && decoded['jobs'] is List) {
          final List rawList = decoded['jobs'];
          for (var item in rawList) {
            final titleLower = (item['title'] ?? '').toString().toLowerCase();
            String expLevel = "SENIOR";
            if (titleLower.contains('junior') || titleLower.contains('intern') || titleLower.contains('entry')) {
              expLevel = "JUNIOR";
            } else if (titleLower.contains('lead') || titleLower.contains('staff')) {
              expLevel = "LEAD";
            } else if (titleLower.contains('architect')) {
              expLevel = "ARCHITECT";
            } else if (titleLower.contains('mid')) {
              expLevel = "MID";
            }

            final isRemote = (item['candidate_required_location'] ?? 'Remote').toString().toLowerCase().contains('remote');
            final isIndia = (item['candidate_required_location'] ?? '').toString().toLowerCase().contains('india');

            liveJobs.add(Job(
              id: "live-${item['id'] ?? DateTime.now().millisecondsSinceEpoch}",
              title: item['title'] ?? 'Flutter Engineer',
              company: item['company_name'] ?? 'Tech Startup',
              location: item['candidate_required_location'] ?? 'Worldwide Remote',
              region: isIndia ? 'INDIA' : 'WORLDWIDE',
              experienceLevel: expLevel,
              jobType: isRemote ? 'REMOTE' : 'FULLTIME',
              category: item['category'] ?? 'Mobile Development',
              techStack: ['Flutter', 'Dart', 'BLoC', 'REST APIs'],
              description: (item['description'] ?? 'Live job posting').toString().replaceAll(RegExp(r'<[^>]*>'), '').sliceSafe(0, 500),
              requirements: ["Flutter & Dart experience", "State management & REST APIs"],
              salaryRange: item['salary'] ?? 'Competitive Market Rate',
              applyType: 'LINK',
              applyUrl: item['url'] ?? 'https://remotive.com',
              sourceName: 'Remotive Live',
              postedAt: item['publication_date'] ?? DateTime.now().toIso8601String(),
            ));
          }
        }
      }
    } catch (e) {
      // Ignore network errors
    }

    // Merge live feeds with fallback master dataset and filter out closed/fulfilled jobs older than 30 days
    final allJobs = [...liveJobs, ..._getCuratedFallbackJobs()].where(_isJobActive).toList();
    return _applyFilters(allJobs, search: search, jobType: jobType, region: region, experienceLevel: experienceLevel);
  }

  /// Checks if a job posting is active (posted within last 30 days)
  static bool _isJobActive(Job job) {
    if (job.postedAt.isEmpty) return true;
    try {
      final postedTime = DateTime.parse(job.postedAt);
      final now = DateTime.now();
      return now.difference(postedTime).inDays <= 30;
    } catch (e) {
      return true;
    }
  }

  /// Fetches a single detailed job by ID
  static Future<Job?> fetchJobById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/jobs/$id')).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          return Job.fromJson(decoded['data']);
        }
      }
    } catch (e) {
      // Fallback
    }
    final fallbackList = await fetchLiveClientJobs();
    return fallbackList.firstWhere((j) => j.id == id, orElse: () => fallbackList.first);
  }

  /// Fetches user master resume
  static Future<MasterResume?> fetchMasterResume() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/resumes')).timeout(const Duration(seconds: 3));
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

  static List<Job> _applyFilters(List<Job> mockList, {String? search, String? jobType, String? region, String? experienceLevel}) {
    List<Job> filtered = [...mockList];

    if (jobType != null && jobType != 'ALL') {
      final types = jobType.split(',').map((s) => s.trim().toUpperCase()).toList();
      filtered = filtered.where((j) => types.contains(j.jobType.toUpperCase())).toList();
    }
    if (region != null && region != 'ALL') {
      final regions = region.split(',').map((s) => s.trim().toUpperCase()).toList();
      filtered = filtered.where((j) => regions.contains(j.region.toUpperCase())).toList();
    }
    if (experienceLevel != null && experienceLevel != 'ALL') {
      final levels = experienceLevel.split(',').map((s) => s.trim().toUpperCase()).toList();
      filtered = filtered.where((j) => levels.contains(j.experienceLevel.toUpperCase())).toList();
    }
    if (search != null && search.isNotEmpty) {
      final s = search.toLowerCase();
      filtered = filtered.where((j) =>
          j.title.toLowerCase().contains(s) ||
          j.company.toLowerCase().contains(s) ||
          j.location.toLowerCase().contains(s) ||
          j.techStack.any((t) => t.toLowerCase().contains(s))).toList();
    }

    if (filtered.isEmpty && (jobType != 'ALL' || experienceLevel != 'ALL' || region != 'ALL')) {
      if (experienceLevel != null && experienceLevel != 'ALL') {
        final levels = experienceLevel.split(',').map((s) => s.trim().toUpperCase()).toList();
        final levelMatches = mockList.where((j) => levels.contains(j.experienceLevel.toUpperCase())).toList();
        if (levelMatches.isNotEmpty) return levelMatches;
      }
    }

    return filtered.isNotEmpty ? filtered : mockList;
  }

  static List<Job> _getCuratedFallbackJobs() {
    return [
      Job(
        id: "postman-snr-01",
        title: "Senior Cross-Platform Engineer (Indeed.com)",
        company: "Postman Remote",
        location: "Remote (India)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "REMOTE",
        category: "API Tools & Mobile",
        techStack: ["Flutter", "Flutter Web", "Dart", "REST APIs"],
        description: "Build mobile and web companion tools in Flutter for API testing across the Postman API platform.",
        requirements: ["5+ years software engineering experience", "Deep understanding of Flutter Web & Mobile rendering engines"],
        salaryRange: r"₹26,000,000 - ₹40,000,000 / year (₹26L - ₹40L)",
        applyType: "LINK",
        applyUrl: "https://www.postman.com/careers/",
        sourceName: "Indeed",
        postedAt: DateTime.now().toIso8601String(),
      ),
      Job(
        id: "browserstack-snr-01",
        title: "Senior Flutter Engineer (Indeed.com)",
        company: "BrowserStack India",
        location: "Remote (India)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "REMOTE",
        category: "Cloud Developer Tools",
        techStack: ["Flutter", "Dart", "CI/CD", "Testing"],
        description: "100% remote role building cloud mobile testing tools.",
        requirements: ["4+ years commercial Flutter development"],
        salaryRange: r"₹20,000,000 - ₹30,000,000 / year (₹20L - ₹30L)",
        applyType: "LINK",
        applyUrl: "https://www.browserstack.com/careers",
        sourceName: "Indeed",
        postedAt: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      ),
      Job(
        id: "razorpay-snr-01",
        title: "Senior Flutter Developer (Naukri.com)",
        company: "Razorpay Software",
        location: "Bengaluru, Karnataka (Hybrid)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "HYBRID",
        category: "Fintech",
        techStack: ["Flutter", "Dart", "BLoC", "Java"],
        description: "Build payment checkout mobile SDKs in Flutter.",
        requirements: ["4+ years experience with Flutter & Dart"],
        salaryRange: r"₹18,000,000 - ₹28,000,000 / year (₹18L - ₹28L)",
        applyType: "LINK",
        applyUrl: "https://razorpay.com/jobs",
        sourceName: "Naukri.com",
        postedAt: DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
      ),
      Job(
        id: "flipkart-snr-01",
        title: "Senior Android & Flutter Engineer (Naukri.com)",
        company: "Flipkart Engineering",
        location: "Bengaluru, Karnataka (Hybrid)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "HYBRID",
        category: "E-Commerce",
        techStack: ["Flutter", "Kotlin", "Java", "Coroutines"],
        description: "Build high-performance hybrid mobile features for Flipkart.",
        requirements: ["4+ years Android & Flutter development"],
        salaryRange: r"₹22,000,000 - ₹34,000,000 / year (₹22L - ₹34L)",
        applyType: "LINK",
        applyUrl: "https://www.flipkartcareers.com",
        sourceName: "Naukri.com",
        postedAt: DateTime.now().subtract(const Duration(hours: 6)).toIso8601String(),
      ),
      Job(
        id: "swiggy-snr-01",
        title: "Senior Flutter Engineer (Instahyre)",
        company: "Swiggy Mobile Labs",
        location: "Bengaluru, Karnataka (Hybrid)",
        region: "INDIA",
        experienceLevel: "SENIOR",
        jobType: "HYBRID",
        category: "Consumer Mobile",
        techStack: ["Flutter", "Riverpod", "Google Maps SDK"],
        description: "Build real-time delivery tracking UI in Flutter.",
        requirements: ["4+ years building Flutter apps"],
        salaryRange: r"₹25,000,000 - ₹38,000,000 / year (₹25L - ₹38L)",
        applyType: "LINK",
        applyUrl: "https://careers.swiggy.in",
        sourceName: "Instahyre",
        postedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Job(
        id: "gitlab-arch-01",
        title: "Senior Flutter Architect (LinkedIn Jobs)",
        company: "GitLab Remote",
        location: "Worldwide Remote (Open to India)",
        region: "WORLDWIDE",
        experienceLevel: "ARCHITECT",
        jobType: "REMOTE",
        category: "SaaS Mobile",
        techStack: ["Flutter", "Dart", "BLoC", "GraphQL"],
        description: "Global remote opportunity for senior Flutter architects.",
        requirements: ["6+ years mobile engineering experience"],
        salaryRange: r"$110,000 - $140,000 USD / year",
        applyType: "LINK",
        applyUrl: "https://about.gitlab.com/jobs/",
        sourceName: "LinkedIn",
        postedAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];
  }
}

extension StringSliceExtension on String {
  String sliceSafe(int start, int end) {
    if (length <= start) return '';
    if (length <= end) return substring(start);
    return substring(start, end);
  }
}
