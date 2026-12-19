class WorkExperience {
  final String company;
  final String role;
  final String duration;
  final List<String> bullets;

  WorkExperience({
    required this.company,
    required this.role,
    required this.duration,
    required this.bullets,
  });

  factory WorkExperience.fromJson(Map<String, dynamic> json) {
    return WorkExperience(
      company: json['company'] ?? '',
      role: json['role'] ?? '',
      duration: json['duration'] ?? '',
      bullets: json['bullets'] != null ? List<String>.from(json['bullets']) : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'company': company,
        'role': role,
        'duration': duration,
        'bullets': bullets,
      };
}

class ProjectItem {
  final String name;
  final String link;
  final String description;

  ProjectItem({
    required this.name,
    required this.link,
    required this.description,
  });

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
        name: json['name'] ?? '',
        link: json['link'] ?? '',
        description: json['description'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'link': link,
        'description': description,
      };
}

class MasterResume {
  final String id;
  final String title;
  final String summary;
  final String contactEmail;
  final String phone;
  final String githubUrl;
  final String linkedinUrl;
  final List<String> skills;
  final List<WorkExperience> experiences;
  final List<ProjectItem> projects;

  MasterResume({
    required this.id,
    required this.title,
    required this.summary,
    required this.contactEmail,
    required this.phone,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.skills,
    required this.experiences,
    required this.projects,
  });

  factory MasterResume.fromJson(Map<String, dynamic> json) {
    return MasterResume(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Master Resume',
      summary: json['summary'] ?? '',
      contactEmail: json['contactEmail'] ?? '',
      phone: json['phone'] ?? '',
      githubUrl: json['githubUrl'] ?? '',
      linkedinUrl: json['linkedinUrl'] ?? '',
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      experiences: json['experiences'] != null
          ? (json['experiences'] as List)
              .map((e) => WorkExperience.fromJson(e))
              .toList()
          : [],
      projects: json['projects'] != null
          ? (json['projects'] as List)
              .map((p) => ProjectItem.fromJson(p))
              .toList()
          : [],
    );
  }
}
