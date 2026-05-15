const express = require('express');
const cors = require('cors');
const soilRoutes = require('./routes/soilRoutes');
const yieldRoutes = require('./routes/yieldRoutes');
const seedVarietyRoutes = require('./routes/seedVarietyRoutes');
const virtualSoilRoutes = require('./routes/virtualSoilRoutes');

const app = express();

// ✅ Use dynamic port safely
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Routes
app.use('/api/soil', soilRoutes);
app.use('/api/yield', yieldRoutes);
app.use('/api/seed-variety', seedVarietyRoutes);
app.use('/api/virtual-soil', virtualSoilRoutes);

// ✅ Safe server start (prevents crash if port is busy)
const server = app.listen(port, () => {
  console.log(`🚀 AgriSense AI backend running on port ${port}`);
});

// ✅ Handle port already in use error gracefully
server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.log(`❌ Port ${port} is busy. Trying port ${port + 1}...`);
    app.listen(port + 1, () => {
      console.log(`🚀 Server restarted on port ${port + 1}`);
    });
  } else {
    console.error(err);
  }
});