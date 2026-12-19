import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/job.dart';
import '../services/api_service.dart';
import '../utils/date_formatter.dart';
import 'job_detail_screen.dart';
import 'resume_builder_screen.dart';

class JobFeedScreen extends StatefulWidget {
  const JobFeedScreen({Key? key}) : super(key: key);

  @override
  State<JobFeedScreen> createState() => _JobFeedScreenState();
}

class _JobFeedScreenState extends State<JobFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _realtimeRefreshTimer;

  // Multi-select state sets
  Set<String> _selectedTypes = {'ALL'};
  Set<String> _selectedRegions = {'ALL'};
  Set<String> _selectedLevels = {'ALL'};

  List<Job> _jobs = [];
  bool _isLoading = true;

  final List<String> _typeFilters = ['ALL', 'REMOTE', 'FULLTIME', 'HYBRID', 'CONTRACT'];
  final List<Map<String, String>> _regionFilters = [
    {'code': 'ALL', 'label': 'All Locations'},
    {'code': 'INDIA', 'label': '🇮🇳 India Jobs'},
    {'code': 'WORLDWIDE', 'label': '🌐 Global Remote'},
  ];
  final List<Map<String, String>> _levelFilters = [
    {'code': 'ALL', 'label': 'All Career Levels'},
    {'code': 'JUNIOR', 'label': '🌱 Junior / Intern (0-2 yrs)'},
    {'code': 'MID', 'label': '⚡ Mid-Level (2-5 yrs)'},
    {'code': 'SENIOR', 'label': '🚀 Senior (5-8 yrs)'},
    {'code': 'LEAD', 'label': '👑 Lead Engineer (8+ yrs)'},
    {'code': 'ARCHITECT', 'label': '🏛️ Solutions Architect'},
  ];

  @override
  void initState() {
    super.initState();
    _loadJobs();

    // Real-time periodic auto-refresh timer every 3 minutes
    _realtimeRefreshTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      _loadJobs(silent: true);
    });
  }

  @override
  void dispose() {
    _realtimeRefreshTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  /// Toggles multi-selection for a given filter set
  void _toggleFilter(Set<String> filterSet, String code) {
    setState(() {
      if (code == 'ALL') {
        filterSet.clear();
        filterSet.add('ALL');
      } else {
        filterSet.remove('ALL');
        if (filterSet.contains(code)) {
          filterSet.remove(code);
        } else {
          filterSet.add(code);
        }
        if (filterSet.isEmpty) {
          filterSet.add('ALL');
        }
      }
    });
    _loadJobs();
  }

  Future<void> _loadJobs({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final jobs = await ApiService.fetchJobs(
      search: _searchController.text.trim(),
      jobType: _selectedTypes.join(','),
      region: _selectedRegions.join(','),
      experienceLevel: _selectedLevels.join(','),
    );
    setState(() {
      _jobs = jobs;
      _isLoading = false;
    });
  }

  Future<void> _directApply(Job job) async {
    try {
      if (job.applyType == 'EMAIL' && job.applyEmail != null && job.applyEmail!.isNotEmpty) {
        final emailUri = Uri(
          scheme: 'mailto',
          path: job.applyEmail,
          queryParameters: {
            'subject': 'Application for ${job.title} - FlutterJobs',
            'body': 'Dear Hiring Team at ${job.company},\n\nI am writing to express my interest in the ${job.title} role.\n\nPlease find my resume attached.\n\nBest regards,'
          },
        );
        if (!await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
          await launchUrl(emailUri);
        }
      } else if (job.applyUrl != null && job.applyUrl!.isNotEmpty) {
        final url = Uri.parse(job.applyUrl!);
        bool launched = await launchUrl(url, mode: LaunchMode.externalApplication);
        if (!launched) {
          launched = await launchUrl(url, mode: LaunchMode.platformDefault);
        }
        if (!launched) {
          _showSnackBar("Opening portal link: ${job.applyUrl}");
        }
      } else {
        _showSnackBar("Application link unavailable for this listing.");
      }
    } catch (e) {
      if (job.applyUrl != null) {
        _showSnackBar("Direct application URL: ${job.applyUrl}");
      }
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
    );
  }

  Color _getBadgeColor(String type) {
    switch (type.toUpperCase()) {
      case 'REMOTE':
        return Colors.green.shade700;
      case 'HYBRID':
        return Colors.orange.shade800;
      case 'FULLTIME':
        return Colors.blue.shade700;
      case 'CONTRACT':
        return Colors.purple.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Widget _getExpBadge(String level) {
    String label = level;
    Color color = Colors.blue.shade700;

    switch (level.toUpperCase()) {
      case 'JUNIOR':
        label = "🌱 Junior";
        color = Colors.teal.shade700;
        break;
      case 'MID':
        label = "⚡ Mid-Level";
        color = Colors.indigo.shade700;
        break;
      case 'SENIOR':
        label = "🚀 Senior";
        color = Colors.deepPurple.shade700;
        break;
      case 'LEAD':
        label = "👑 Lead";
        color = Colors.amber.shade900;
        break;
      case 'ARCHITECT':
        label = "🏛️ Architect";
        color = Colors.brown.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue.shade800,
        title: Row(
          children: const [
            Icon(Icons.work_history_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text(
              "FlutterJobs Platform",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Master Resume Builder",
            icon: const Icon(Icons.description_rounded, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ResumeBuilderScreen()),
              );
            },
          ),
          IconButton(
            tooltip: "Refresh Job Feed",
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadJobs,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Banner & Search Box
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.blue.shade800,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Expanded(
                      child: Text(
                        "Aggregated Jobs from Naukri, Indeed, LinkedIn, Instahyre & Global Feeds",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.sync_rounded, color: Colors.greenAccent, size: 18),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _loadJobs(),
                  decoration: InputDecoration(
                    hintText: "Search Naukri, Indeed, BLoC, Bengaluru, Senior...",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: _loadJobs,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Experience Level Multi-Select Filter Bar
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.blue.shade50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _levelFilters.length,
              itemBuilder: (context, index) {
                final lvl = _levelFilters[index];
                final code = lvl['code']!;
                final isSelected = _selectedLevels.contains(code);

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    avatar: isSelected && code != 'ALL' ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                    label: Text(
                      lvl['label']!,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.blue.shade900,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.blue.shade800,
                    backgroundColor: Colors.white,
                    onSelected: (selected) {
                      _toggleFilter(_selectedLevels, code);
                    },
                  ),
                );
              },
            ),
          ),

          // Region & Job Type Multi-Select Filter Bar
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.grey.shade100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // Multi-select Region choices
                ..._regionFilters.map((reg) {
                  final code = reg['code']!;
                  final isSelected = _selectedRegions.contains(code);
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: FilterChip(
                      avatar: isSelected && code != 'ALL' ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                      label: Text(
                        reg['label']!,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 11,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.teal.shade700,
                      backgroundColor: Colors.white,
                      onSelected: (selected) {
                        _toggleFilter(_selectedRegions, code);
                      },
                    ),
                  );
                }).toList(),

                const VerticalDivider(indent: 8, endIndent: 8),

                // Multi-select Type choices
                ..._typeFilters.map((type) {
                  final isSelected = _selectedTypes.contains(type);
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: FilterChip(
                      avatar: isSelected && type != 'ALL' ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                      label: Text(
                        type == 'ALL' ? 'All Types' : type,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 11,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.blue.shade700,
                      backgroundColor: Colors.white,
                      onSelected: (selected) {
                        _toggleFilter(_selectedTypes, type);
                      },
                    ),
                  );
                }).toList(),
              ],
            ),
          ),

          // Job Listings Section
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _jobs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.work_off_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              "No matching Flutter jobs found for these filters.",
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : Scrollbar(
                        controller: _scrollController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        child: RefreshIndicator(
                          onRefresh: _loadJobs,
                          child: ListView.builder(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(12),
                            itemCount: _jobs.length,
                            itemBuilder: (context, index) {
                              final job = _jobs[index];
                              final isIndia = job.region == 'INDIA' || job.location.toLowerCase().contains('india') || job.location.toLowerCase().contains('bengaluru') || job.location.toLowerCase().contains('hyderabad') || job.location.toLowerCase().contains('pune') || job.location.toLowerCase().contains('gurgaon');

                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => JobDetailScreen(jobId: job.id),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Row 1: Title, Experience Badge & Type Badge
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                job.title,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            _getExpBadge(job.experienceLevel),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: _getBadgeColor(job.jobType).withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: _getBadgeColor(job.jobType)),
                                              ),
                                              child: Text(
                                                job.jobType,
                                                style: TextStyle(
                                                  color: _getBadgeColor(job.jobType),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),

                                        // Source Badge & Date of Posting
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                "Via ${job.sourceName}",
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey.shade800,
                                                ),
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Icon(Icons.schedule_rounded, size: 14, color: Colors.grey.shade600),
                                                const SizedBox(width: 4),
                                                Text(
                                                  DateFormatter.formatPostedDate(job.postedAt),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade700,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),

                                        // Row 2: Company & Location Flag
                                        Row(
                                          children: [
                                            Icon(Icons.business_rounded, size: 16, color: Colors.grey.shade600),
                                            const SizedBox(width: 4),
                                            Text(
                                              job.company,
                                              style: TextStyle(
                                                color: Colors.grey.shade800,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(isIndia ? "🇮🇳" : "🌐"),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                job.location,
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontWeight: isIndia ? FontWeight.w500 : FontWeight.normal,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),

                                        // Tech Stack Chips
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: job.techStack.map((tech) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade50,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                tech,
                                                style: TextStyle(
                                                  color: Colors.blue.shade900,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                        const SizedBox(height: 12),

                                        // Salary & Direct Apply Action Button
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              job.salaryRange,
                                              style: TextStyle(
                                                color: Colors.green.shade800,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => _directApply(job),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade700,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      job.applyType == 'EMAIL' ? "Apply Email" : "Apply on ${job.sourceName}",
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Icon(
                                                      job.applyType == 'EMAIL' ? Icons.email_outlined : Icons.open_in_new_rounded,
                                                      size: 13,
                                                      color: Colors.white,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
