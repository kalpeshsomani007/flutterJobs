const express = require('express');
const router = express.Router();
const jobAggregator = require('../services/jobAggregator');

// GET /api/jobs - Query jobs with filters (search, job_type, tech_stack)
router.get('/', async (req, res) => {
  try {
    const { search, job_type, tech_stack, region, experience_level } = req.query;
    const jobs = await jobAggregator.getJobs({ search, job_type, tech_stack, region, experience_level });
    res.json({
      success: true,
      count: jobs.length,
      data: jobs
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// GET /api/jobs/:id - Get detailed job view
router.get('/:id', async (req, res) => {
  try {
    const job = await jobAggregator.getJobById(req.params.id);
    if (!job) {
      return res.status(404).json({ success: false, error: "Job not found" });
    }
    res.json({ success: true, data: job });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// POST /api/jobs/sync - Trigger manual job sync
router.post('/sync', async (req, res) => {
  try {
    const syncedJobs = await jobAggregator.syncFlutterJobs();
    res.json({
      success: true,
      message: "Job aggregation sync completed successfully",
      count: syncedJobs.length
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

module.exports = router;
