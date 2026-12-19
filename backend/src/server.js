const app = require('./app');
const jobAggregator = require('./services/jobAggregator');
require('dotenv').config();

const PORT = process.env.PORT || 5001;
const SYNC_INTERVAL_MS = 10 * 60 * 1000; // Real-time background sync every 10 minutes

app.listen(PORT, async () => {
  console.log(`==================================================`);
  console.log(`🚀 FlutterJobs Backend API running on port ${PORT}`);
  console.log(`📍 Base URL: http://localhost:${PORT}`);
  console.log(`==================================================`);

  // Initial Sync on boot
  try {
    await jobAggregator.syncFlutterJobs();
  } catch (e) {
    console.warn("Initial job sync note:", e.message);
  }

  // Real-time periodic background sync timer
  setInterval(async () => {
    console.log(`🔄 [${new Date().toLocaleTimeString()}] Running automated background sync for new jobs...`);
    try {
      await jobAggregator.syncFlutterJobs();
    } catch (e) {
      console.warn("Real-time background sync note:", e.message);
    }
  }, SYNC_INTERVAL_MS);
});
