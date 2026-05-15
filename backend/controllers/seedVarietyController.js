const { spawn } = require('child_process');
const path = require('path');

const recommendSeedVariety = async (req, res) => {
  try {
    const {
      crop,
      soil,
      weather = {},
      predicted_yield,
      water_availability,
      risk_tolerance,
    } = req.body;

    // Validate input
    if (!crop || !soil || !predicted_yield || !water_availability || !risk_tolerance) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    // Prepare input for Python script
    const inputData = {
      crop,
      soil,
      weather,
      predicted_yield: parseFloat(predicted_yield),
      water_availability,
      risk_tolerance
    };

    // Call Python script
    const pythonProcess = spawn('python3', [path.join(__dirname, '../../ml/seed_variety_engine.py')], {
      cwd: path.join(__dirname, '../..')
    });

    let result = '';
    let errorOutput = '';

    pythonProcess.stdout.on('data', (data) => {
      result += data.toString();
    });

    pythonProcess.stderr.on('data', (data) => {
      errorOutput += data.toString();
    });

    pythonProcess.on('close', (code) => {
      if (code !== 0) {
        console.error('Python script error:', errorOutput);
        return res.status(500).json({ error: 'Failed to process recommendation' });
      }

      try {
        const recommendation = JSON.parse(result);
        res.json(recommendation);
      } catch (parseError) {
        console.error('JSON parse error:', parseError);
        res.status(500).json({ error: 'Invalid response from engine' });
      }
    });

    // Send input to Python script
    pythonProcess.stdin.write(JSON.stringify(inputData));
    pythonProcess.stdin.end();

  } catch (error) {
    console.error('Controller error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
};

module.exports = {
  recommendSeedVariety
};