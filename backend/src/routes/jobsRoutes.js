const express = require('express');
const router = express.Router();
const jobAggregator = require('../services/jobAggregator');

// GET /api/jobs - Query active jobs dynamically with multi-select filters
router.get('/', async (req, res) => {
  try {
    const { search, job_type, tech_stack, region, experience_level, source_name } = req.query;
    const jobs = await jobAggregator.getJobs({ search, job_type, tech_stack, region, experience_level, source_name });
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

// POST /api/jobs - Dynamically add a new job posting
router.post('/', async (req, res) => {
  try {
    if (!req.body.title || !req.body.company) {
      return res.status(400).json({ success: false, error: "Job title and company are required" });
    }
    const addedJob = await jobAggregator.addDynamicJob(req.body);
    res.status(201).json({
      success: true,
      message: "Job dynamically posted successfully",
      data: addedJob
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// DELETE /api/jobs/:id - Dynamically remove or mark a job as fulfilled
router.delete('/:id', async (req, res) => {
  try {
    const removed = await jobAggregator.removeDynamicJob(req.params.id);
    if (!removed) {
      return res.status(404).json({ success: false, error: "Job not found or already removed" });
    }
    res.json({
      success: true,
      message: "Job dynamically removed/fulfilled successfully",
      data: removed
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// POST /api/jobs/sync - Trigger dynamic live feed sync on demand
router.post('/sync', async (req, res) => {
  try {
    const syncedJobs = await jobAggregator.syncFlutterJobs();
    res.json({
      success: true,
      message: "Dynamic job aggregation sync completed successfully",
      count: syncedJobs.length
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

module.exports = router;
