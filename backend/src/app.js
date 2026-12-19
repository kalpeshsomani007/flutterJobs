const express = require('express');
const cors = require('cors');
const jobsRoutes = require('./routes/jobsRoutes');
const resumesRoutes = require('./routes/resumesRoutes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Base Route
app.get('/', (req, res) => {
  res.json({
    message: "Welcome to FlutterJobs API Server",
    status: "healthy",
    endpoints: {
      jobs: "/api/jobs",
      syncJobs: "/api/jobs/sync",
      masterResume: "/api/resumes"
    }
  });
});

// API Routes
app.use('/api/jobs', jobsRoutes);
app.use('/api/resumes', resumesRoutes);

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ success: false, error: "Endpoint not found" });
});

module.exports = app;
