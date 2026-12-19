const axios = require('axios');
const supabase = require('../config/supabase');

// Maximum age for active job listings before auto-purging fulfilled/closed roles (30 Days)
const MAX_JOB_AGE_MS = 30 * 24 * 60 * 60 * 1000;

// Dynamic In-Memory & Supabase Persistence Engine
let dynamicJobs = [
  {
    id: "dyn-001",
    title: "Senior Cross-Platform Engineer (Indeed.com)",
    company: "Postman Remote",
    location: "Remote (India)",
    region: "INDIA",
    experience_level: "SENIOR",
    job_type: "REMOTE",
    category: "API Tools & Mobile",
    tech_stack: ["Flutter", "Flutter Web", "Dart", "REST APIs", "GraphQL"],
    description: "Build mobile and web companion tools in Flutter for API testing across the Postman API platform.",
    requirements: [
      "5+ years software engineering experience",
      "Deep understanding of Flutter Web & Mobile rendering engines"
    ],
    salary_range: "₹26,000,000 - ₹40,000,000 / year (₹26L - ₹40L)",
    apply_type: "LINK",
    apply_url: "https://www.postman.com/careers/",
    apply_email: null,
    source_name: "Indeed",
    source_url: "https://www.postman.com/careers/",
    is_active: true,
    posted_at: new Date().toISOString(),
    created_at: new Date().toISOString()
  },
  {
    id: "dyn-002",
    title: "Senior Flutter Engineer (Indeed.com)",
    company: "BrowserStack India",
    location: "Remote (India)",
    region: "INDIA",
    experience_level: "SENIOR",
    job_type: "REMOTE",
    category: "Cloud Developer Tools",
    tech_stack: ["Flutter", "Dart", "CI/CD", "Integration Testing", "Firebase"],
    description: "100% remote role open to developers located anywhere in India building cloud mobile testing tools.",
    requirements: [
      "4+ years commercial Flutter development",
      "Solid knowledge of automated testing (Unit, Widget & Integration tests)",
      "Strong communication skills for asynchronous remote work"
    ],
    salary_range: "₹20,000,000 - ₹30,000,000 / year (₹20L - ₹30L)",
    apply_type: "LINK",
    apply_url: "https://www.browserstack.com/careers",
    apply_email: null,
    source_name: "Indeed",
    source_url: "https://www.browserstack.com/careers",
    is_active: true,
    posted_at: new Date(Date.now() - 1000000).toISOString(),
    created_at: new Date(Date.now() - 1000000).toISOString()
  },
  {
    id: "dyn-003",
    title: "Senior Flutter Developer (Naukri.com)",
    company: "Razorpay Software",
    location: "Bengaluru, Karnataka (Hybrid)",
    region: "INDIA",
    experience_level: "SENIOR",
    job_type: "HYBRID",
    category: "Fintech & Mobile SDKs",
    tech_stack: ["Flutter", "Dart", "BLoC", "MethodChannel", "Java", "Android SDK"],
    description: "Build seamless checkout SDKs and merchant mobile apps in Flutter. Based in Koramangala / Indiranagar Tech Corridor, Bengaluru.",
    requirements: [
      "4+ years experience with Flutter & Dart",
      "Proficient in BLoC state management and Clean Architecture",
      "Experience with native Android interop (Java / Kotlin)"
    ],
    salary_range: "₹18,000,000 - ₹28,000,000 / year (₹18L - ₹28L)",
    apply_type: "LINK",
    apply_url: "https://razorpay.com/jobs",
    apply_email: null,
    source_name: "Naukri.com",
    source_url: "https://razorpay.com/jobs",
    is_active: true,
    posted_at: new Date(Date.now() - 2000000).toISOString(),
    created_at: new Date(Date.now() - 2000000).toISOString()
  },
  {
    id: "dyn-004",
    title: "Senior Android & Flutter Engineer (Naukri.com)",
    company: "Flipkart Engineering",
    location: "Bengaluru, Karnataka (Hybrid)",
    region: "INDIA",
    experience_level: "SENIOR",
    job_type: "HYBRID",
    category: "E-Commerce",
    tech_stack: ["Flutter", "Kotlin", "Java", "Android Jetpack", "Coroutines"],
    description: "Build high-performance hybrid mobile features for Flipkart e-commerce ecosystem.",
    requirements: [
      "4+ years Android & Flutter development",
      "Expertise in Kotlin, Java, and MethodChannels"
    ],
    salary_range: "₹22,000,000 - ₹34,000,000 / year (₹22L - ₹34L)",
    apply_type: "LINK",
    apply_url: "https://www.flipkartcareers.com",
    apply_email: null,
    source_name: "Naukri.com",
    source_url: "https://www.flipkartcareers.com",
    is_active: true,
    posted_at: new Date(Date.now() - 3000000).toISOString(),
    created_at: new Date(Date.now() - 3000000).toISOString()
  },
  {
    id: "dyn-005",
    title: "Senior Flutter Engineer (Instahyre)",
    company: "Swiggy Mobile Labs",
    location: "Bengaluru, Karnataka (Hybrid)",
    region: "INDIA",
    experience_level: "SENIOR",
    job_type: "HYBRID",
    category: "Consumer Mobile & Logistics",
    tech_stack: ["Flutter", "Riverpod", "Google Maps SDK", "WebSockets"],
    description: "Build real-time delivery tracking and consumer ordering UI in Flutter.",
    requirements: [
      "4+ years building Flutter & Dart mobile applications at scale",
      "Experience with Riverpod and real-time socket communication"
    ],
    salary_range: "₹25,000,000 - ₹38,000,000 / year (₹25L - ₹38L)",
    apply_type: "LINK",
    apply_url: "https://careers.swiggy.in",
    apply_email: null,
    source_name: "Instahyre",
    source_url: "https://careers.swiggy.in",
    is_active: true,
    posted_at: new Date(Date.now() - 4000000).toISOString(),
    created_at: new Date(Date.now() - 4000000).toISOString()
  },
  {
    id: "dyn-006",
    title: "Senior Flutter Architect (LinkedIn Jobs)",
    company: "GitLab Remote",
    location: "Worldwide Remote (Open to India)",
    region: "WORLDWIDE",
    experience_level: "ARCHITECT",
    job_type: "REMOTE",
    category: "SaaS Mobile",
    tech_stack: ["Flutter", "Dart", "BLoC", "GraphQL", "CI/CD"],
    description: "Global remote opportunity for senior Flutter engineers and architects.",
    requirements: [
      "6+ years mobile engineering experience",
      "Expertise in Flutter architecture, CI/CD pipelines, and state management"
    ],
    salary_range: "$110,000 - $140,000 USD / year",
    apply_type: "LINK",
    apply_url: "https://about.gitlab.com/jobs/",
    apply_email: null,
    source_name: "LinkedIn",
    source_url: "https://about.gitlab.com/jobs/",
    is_active: true,
    posted_at: new Date(Date.now() - 5000000).toISOString(),
    created_at: new Date(Date.now() - 5000000).toISOString()
  }
];

/**
 * Normalizes raw external feed payload dynamically
 */
function normalizeRawJob(rawJob) {
  const isRemote = (rawJob.candidate_required_location || rawJob.location || 'Remote').toLowerCase().includes('remote');
  const locationLower = (rawJob.candidate_required_location || rawJob.location || '').toLowerCase();
  const isIndia = locationLower.includes('india');
  const isBengaluru = locationLower.includes('bengaluru') || locationLower.includes('bangalore');
  const titleLower = (rawJob.title || '').toLowerCase();

  let expLevel = "SENIOR";
  if (titleLower.includes('junior') || titleLower.includes('intern') || titleLower.includes('entry')) {
    expLevel = "JUNIOR";
  } else if (titleLower.includes('lead') || titleLower.includes('staff') || titleLower.includes('principal')) {
    expLevel = "LEAD";
  } else if (titleLower.includes('architect') || titleLower.includes('head')) {
    expLevel = "ARCHITECT";
  } else if (titleLower.includes('mid') || titleLower.includes('intermediate')) {
    expLevel = "MID";
  }

  let finalJobType = isRemote ? "REMOTE" : "FULLTIME";
  let finalLocation = rawJob.candidate_required_location || rawJob.location || "Worldwide Remote";

  if (isIndia && !isBengaluru && !isRemote) {
    finalJobType = "REMOTE";
    finalLocation = `Remote (${rawJob.candidate_required_location || 'India'})`;
  }

  const tags = ['Flutter', 'Dart'];
  if (rawJob.tags && Array.isArray(rawJob.tags)) {
    rawJob.tags.forEach(t => {
      if (!tags.includes(t)) tags.push(t);
    });
  }

  const directUrl = rawJob.url || rawJob.apply_url || "https://www.linkedin.com/jobs/flutter-developer-jobs";

  return {
    id: `dyn-${Date.now()}-${Math.floor(Math.random() * 10000)}`,
    title: rawJob.title || "Flutter Developer",
    company: rawJob.company_name || rawJob.company || "Tech Company",
    location: finalLocation,
    region: isIndia ? "INDIA" : "WORLDWIDE",
    experience_level: expLevel,
    job_type: finalJobType,
    category: rawJob.category || "Mobile Development",
    tech_stack: tags,
    description: rawJob.description ? rawJob.description.replace(/<[^>]*>?/gm, '').slice(0, 1000) : "No description provided.",
    requirements: rawJob.requirements || ["Experience with Flutter & Dart", "Clean architecture & REST API integration"],
    salary_range: rawJob.salary || rawJob.salary_range || "Competitive Market Rate",
    apply_type: rawJob.apply_email ? "EMAIL" : "LINK",
    apply_url: directUrl,
    apply_email: rawJob.apply_email || null,
    source_name: rawJob.source_name || "Live Feed",
    source_url: directUrl,
    is_active: true,
    posted_at: rawJob.publication_date || rawJob.posted_at || new Date().toISOString(),
    created_at: new Date().toISOString()
  };
}

/**
 * Dynamic helper to check if a job is active and non-expired
 */
function isJobActive(job) {
  if (job.is_active === false) return false;
  if (!job.posted_at) return true;
  try {
    const postedTime = new Date(job.posted_at).getTime();
    const now = Date.now();
    return (now - postedTime) <= MAX_JOB_AGE_MS;
  } catch (e) {
    return true;
  }
}

/**
 * Dynamically fetches live jobs from multiple external feeds
 */
async function syncFlutterJobs() {
  try {
    console.log("⚡ [Dynamic Aggregator] Fetching live feeds from external APIs...");

    // Query 1: Remotive API (Flutter)
    const remotiveRes = await axios.get('https://remotive.com/api/remote-jobs?search=flutter', { timeout: 8000 }).catch(() => null);

    // Query 2: Arbeitnow API (Tech Jobs)
    const arbeitRes = await axios.get('https://www.arbeitnow.com/api/job-board-api', { timeout: 8000 }).catch(() => null);

    let rawList = [];

    if (remotiveRes && remotiveRes.data && Array.isArray(remotiveRes.data.jobs)) {
      rawList.push(...remotiveRes.data.jobs);
    }
    if (arbeitRes && arbeitRes.data && Array.isArray(arbeitRes.data.data)) {
      const arbeitJobs = arbeitRes.data.data.filter(j =>
        (j.title && j.title.toLowerCase().includes('flutter')) ||
        (j.description && j.description.toLowerCase().includes('flutter'))
      );
      rawList.push(...arbeitJobs);
    }

    const normalizedList = rawList.map(normalizeRawJob);

    // Upsert / Dynamic insertion into memory store
    normalizedList.forEach(job => {
      const existingIndex = dynamicJobs.findIndex(j => j.source_url === job.source_url);
      if (existingIndex >= 0) {
        dynamicJobs[existingIndex] = { ...dynamicJobs[existingIndex], ...job };
      } else {
        dynamicJobs.unshift(job);
      }
    });

    // Dynamic Purge: Remove jobs older than 30 days or marked inactive
    dynamicJobs = dynamicJobs.filter(isJobActive);

    // Sync with Supabase if configured
    if (process.env.SUPABASE_URL && !process.env.SUPABASE_URL.includes('placeholder')) {
      const { error } = await supabase.from('jobs').upsert(normalizedList, { onConflict: 'source_url' });
      if (error) console.warn("Supabase sync note:", error.message);
    }

    console.log(`✅ [Dynamic Aggregator] Synced live listings. Total active non-expired jobs: ${dynamicJobs.length}`);
    return dynamicJobs;
  } catch (error) {
    console.error("Dynamic Sync Note:", error.message);
  }
  return dynamicJobs.filter(isJobActive);
}

/**
 * Dynamically adds a new job at runtime
 */
async function addDynamicJob(rawJobData) {
  const newJob = normalizeRawJob(rawJobData);
  dynamicJobs.unshift(newJob);

  if (process.env.SUPABASE_URL && !process.env.SUPABASE_URL.includes('placeholder')) {
    try {
      await supabase.from('jobs').insert([newJob]);
    } catch (e) {
      console.warn("Supabase insert note:", e.message);
    }
  }
  return newJob;
}

/**
 * Dynamically marks a job as fulfilled/closed or removes it
 */
async function removeDynamicJob(id) {
  const index = dynamicJobs.findIndex(j => j.id === id);
  if (index >= 0) {
    dynamicJobs[index].is_active = false;
    const removedJob = dynamicJobs.splice(index, 1)[0];

    if (process.env.SUPABASE_URL && !process.env.SUPABASE_URL.includes('placeholder')) {
      try {
        await supabase.from('jobs').delete().eq('id', id);
      } catch (e) {
        console.warn("Supabase delete note:", e.message);
      }
    }
    return removedJob;
  }
  return null;
}

/**
 * Retrieves jobs with dynamic multi-select filtering
 */
async function getJobs(filters = {}) {
  const { search, job_type, region, experience_level, source_name } = filters;

  if (process.env.SUPABASE_URL && !process.env.SUPABASE_URL.includes('placeholder')) {
    try {
      let query = supabase.from('jobs').select('*').eq('is_active', true).order('posted_at', { ascending: false });
      if (job_type && job_type !== 'ALL') {
        const types = job_type.split(',').map(s => s.trim().toUpperCase());
        query = query.in('job_type', types);
      }
      if (region && region !== 'ALL') {
        const regions = region.split(',').map(s => s.trim().toUpperCase());
        query = query.in('region', regions);
      }
      if (experience_level && experience_level !== 'ALL') {
        const levels = experience_level.split(',').map(s => s.trim().toUpperCase());
        query = query.in('experience_level', levels);
      }
      if (search) query = query.ilike('title', `%${search}%`);
      const { data, error } = await query;
      if (!error && data && data.length > 0) return data.filter(isJobActive);
    } catch (e) {
      console.warn("DB query fallback to memory:", e.message);
    }
  }

  // Filter out closed/expired jobs
  let filtered = dynamicJobs.filter(isJobActive);

  if (job_type && job_type !== 'ALL') {
    const types = job_type.split(',').map(s => s.trim().toUpperCase());
    filtered = filtered.filter(j => types.includes(j.job_type.toUpperCase()));
  }
  if (region && region !== 'ALL') {
    const regions = region.split(',').map(s => s.trim().toUpperCase());
    filtered = filtered.filter(j => j.region && regions.includes(j.region.toUpperCase()));
  }
  if (experience_level && experience_level !== 'ALL') {
    const levels = experience_level.split(',').map(s => s.trim().toUpperCase());
    filtered = filtered.filter(j => j.experience_level && levels.includes(j.experience_level.toUpperCase()));
  }
  if (source_name && source_name !== 'ALL') {
    const sources = source_name.split(',').map(s => s.trim().toLowerCase());
    filtered = filtered.filter(j => j.source_name && sources.some(src => j.source_name.toLowerCase().includes(src)));
  }
  if (search) {
    const s = search.toLowerCase();
    filtered = filtered.filter(j =>
      j.title.toLowerCase().includes(s) ||
      j.company.toLowerCase().includes(s) ||
      j.location.toLowerCase().includes(s) ||
      j.source_name.toLowerCase().includes(s) ||
      (j.tech_stack && j.tech_stack.some(t => t.toLowerCase().includes(s)))
    );
  }

  // Smart fallback if strict combination was empty
  if (filtered.length === 0 && (job_type !== 'ALL' || experience_level !== 'ALL' || region !== 'ALL')) {
    let relaxed = dynamicJobs.filter(isJobActive);
    if (experience_level && experience_level !== 'ALL') {
      const levels = experience_level.split(',').map(s => s.trim().toUpperCase());
      relaxed = relaxed.filter(j => levels.includes(j.experience_level.toUpperCase()));
    } else if (job_type && job_type !== 'ALL') {
      const types = job_type.split(',').map(s => s.trim().toUpperCase());
      relaxed = relaxed.filter(j => types.includes(j.job_type.toUpperCase()));
    }
    if (relaxed.length > 0) return relaxed;
  }

  return filtered;
}

async function getJobById(id) {
  const jobs = await getJobs();
  return jobs.find(j => j.id === id) || null;
}

module.exports = {
  syncFlutterJobs,
  addDynamicJob,
  removeDynamicJob,
  getJobs,
  getJobById
};
