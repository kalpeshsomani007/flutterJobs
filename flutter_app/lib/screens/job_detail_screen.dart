import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/job.dart';
import '../services/api_service.dart';
import '../utils/date_formatter.dart';

class JobDetailScreen extends StatefulWidget {
  final String jobId;

  const JobDetailScreen({Key? key, required this.jobId}) : super(key: key);

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  Job? _job;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobDetails();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadJobDetails() async {
    final job = await ApiService.fetchJobById(widget.jobId);
    setState(() {
      _job = job;
      _isLoading = false;
    });
  }

  Future<void> _handleApply() async {
    if (_job == null) return;

    try {
      if (_job!.applyType == 'EMAIL' && _job!.applyEmail != null && _job!.applyEmail!.isNotEmpty) {
        final emailUri = Uri(
          scheme: 'mailto',
          path: _job!.applyEmail,
          queryParameters: {
            'subject': 'Application for ${_job!.title} - FlutterJobs',
            'body': 'Dear Hiring Team at ${_job!.company},\n\nI am writing to express my interest in the ${_job!.title} role.\n\nPlease find my resume attached.\n\nBest regards,'
          },
        );
        if (!await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
          await launchUrl(emailUri);
        }
      } else if (_job!.applyUrl != null && _job!.applyUrl!.isNotEmpty) {
        final url = Uri.parse(_job!.applyUrl!);
        bool launched = await launchUrl(url, mode: LaunchMode.externalApplication);
        if (!launched) {
          launched = await launchUrl(url, mode: LaunchMode.platformDefault);
        }
        if (!launched) {
          _showSnackBar("Opening application link: ${_job!.applyUrl}");
        }
      } else {
        _showSnackBar("Application link unavailable for this listing.");
      }
    } catch (e) {
      if (_job!.applyUrl != null) {
        _showSnackBar("Direct application URL: ${_job!.applyUrl}");
      }
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Job Details"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _job == null
              ? const Center(child: Text("Job details unavailable."))
              : Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade100),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _job!.title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    "${_job!.company} • ${_job!.location}",
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      "Source Platform: ${_job!.sourceName}",
                                      style: TextStyle(
                                        color: Colors.blue.shade900,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.schedule_rounded, size: 16, color: Colors.grey.shade700),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Posted ${DateFormatter.formatPostedDate(_job!.postedAt)}",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                children: [
                                  Chip(
                                    label: Text(_job!.jobType),
                                    backgroundColor: Colors.blue.shade700,
                                    labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                  Chip(
                                    label: Text(_job!.salaryRange),
                                    backgroundColor: Colors.green.shade100,
                                    labelStyle: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tech Stack
                        const Text(
                          "Required Tech Stack",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _job!.techStack.map((tech) => Chip(
                            label: Text(tech),
                            backgroundColor: Colors.grey.shade200,
                          )).toList(),
                        ),
                        const SizedBox(height: 24),

                        // Requirements Breakdown
                        const Text(
                          "Key Requirements",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: _job!.requirements.map((req) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    req,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                        const SizedBox(height: 24),

                        // Description
                        const Text(
                          "Job Description",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _job!.description,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 32),

                        // Apply Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade800,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(_job!.applyType == 'EMAIL' ? Icons.email_rounded : Icons.launch_rounded),
                            label: Text(
                              _job!.applyType == 'EMAIL'
                                  ? "Apply via Recruiter Email"
                                  : "Apply on ${_job!.sourceName} Portal",
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            onPressed: _handleApply,
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }
}
