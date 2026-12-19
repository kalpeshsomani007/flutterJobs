class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String region; // INDIA, WORLDWIDE
  final String experienceLevel; // JUNIOR, MID, SENIOR, LEAD, ARCHITECT
  final String jobType; // REMOTE, FULLTIME, HYBRID, CONTRACT
  final String category;
  final List<String> techStack;
  final String description;
  final List<String> requirements;
  final String salaryRange;
  final String applyType; // LINK or EMAIL
  final String? applyUrl;
  final String? applyEmail;
  final String sourceName;
  final String postedAt;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    this.region = 'WORLDWIDE',
    this.experienceLevel = 'MID',
    required this.jobType,
    required this.category,
    required this.techStack,
    required this.description,
    required this.requirements,
    required this.salaryRange,
    required this.applyType,
    this.applyUrl,
    this.applyEmail,
    required this.sourceName,
    required this.postedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Flutter Developer',
      company: json['company'] ?? 'Unknown Company',
      location: json['location'] ?? 'Remote',
      region: (json['region'] ?? 'WORLDWIDE').toString().toUpperCase(),
      experienceLevel: (json['experience_level'] ?? 'MID').toString().toUpperCase(),
      jobType: (json['job_type'] ?? 'REMOTE').toString().toUpperCase(),
      category: json['category'] ?? 'Mobile Development',
      techStack: json['tech_stack'] != null
          ? List<String>.from(json['tech_stack'])
          : ['Flutter', 'Dart'],
      description: json['description'] ?? '',
      requirements: json['requirements'] != null
          ? List<String>.from(json['requirements'])
          : [],
      salaryRange: json['salary_range'] ?? 'Competitive',
      applyType: (json['apply_type'] ?? 'LINK').toString().toUpperCase(),
      applyUrl: json['apply_url'],
      applyEmail: json['apply_email'],
      sourceName: json['source_name'] ?? 'Direct',
      postedAt: json['posted_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'location': location,
      'region': region,
      'experience_level': experienceLevel,
      'job_type': jobType,
      'category': category,
      'tech_stack': techStack,
      'description': description,
      'requirements': requirements,
      'salary_range': salaryRange,
      'apply_type': applyType,
      'apply_url': applyUrl,
      'apply_email': applyEmail,
      'source_name': sourceName,
      'posted_at': postedAt,
    };
  }
}
