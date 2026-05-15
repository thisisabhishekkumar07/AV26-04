const { spawn } = require('child_process');
const path = require('path');

exports.generateVirtualSoilCard = (req, res) => {
  try {
    const { lat, lon, state, district, last_crop, irrigation } = req.body;

    // Validate required fields
    if (!lat || !lon || !district) {
      return res.status(400).json({
        success: false,
        message: 'Latitude, longitude, and district are required.'
      });
    }

    // Prepare input for Python script
    const inputData = {
      lat: parseFloat(lat),
      lon: parseFloat(lon),
      state: state || 'Unknown',
      district: district,
      last_crop: last_crop || 'Unknown',
      irrigation: irrigation || 'Unknown'
    };

    // Execute Python script - try multiple python commands
    const scriptPath = path.join(__dirname, '../ml/virtual_soil_card.py');
    const pythonCommands = [
      '/Library/Frameworks/Python.framework/Versions/3.13/bin/python3',
      'python3',
      'python',
      '/usr/bin/python3',
      '/usr/local/bin/python3'
    ];

    let pythonProcess = null;
    let commandUsed = '';

    for (const cmd of pythonCommands) {
      try {
        pythonProcess = spawn(cmd, [scriptPath, JSON.stringify(inputData)], {
          cwd: path.dirname(scriptPath),
          stdio: ['pipe', 'pipe', 'pipe']
        });
        commandUsed = cmd;
        break;
      } catch (e) {
        continue;
      }
    }

    if (!pythonProcess) {
      console.error('No Python interpreter found');
      return res.status(200).json(getFallbackResponse(lat, lon, district));
    }

    let stdout = '';
    let stderr = '';
    let responseSent = false;

    pythonProcess.stdout.on('data', (data) => {
      stdout += data.toString();
    });

    pythonProcess.stderr.on('data', (data) => {
      stderr += data.toString();
    });

    pythonProcess.on('close', (code) => {
      if (responseSent) return; // Prevent multiple responses
      responseSent = true;

      try {
        if (code !== 0) {
          console.error('Python script error:', stderr);
          return res.status(200).json(getFallbackResponse(lat, lon, district));
        }

        // Parse Python output
        const result = JSON.parse(stdout.trim());

        if (result.success) {
          return res.status(200).json(result);
        } else {
          console.error('Python script returned error:', result.error);
          return res.status(200).json(getFallbackResponse(lat, lon, district));
        }

      } catch (parseError) {
        console.error('Failed to parse Python output:', parseError);
        console.error('Raw output:', stdout);
        return res.status(200).json(getFallbackResponse(lat, lon, district));
      }
    });

    pythonProcess.on('error', (error) => {
      if (responseSent) return; // Prevent multiple responses
      responseSent = true;

      console.error('Failed to start Python process:', error);
      return res.status(200).json(getFallbackResponse(lat, lon, district));
    });

    // Timeout after 30 seconds
    setTimeout(() => {
      if (responseSent) return; // Prevent multiple responses
      responseSent = true;

      if (pythonProcess) {
        pythonProcess.kill();
      }
      console.error('Python script timeout');
      return res.status(200).json(getFallbackResponse(lat, lon, district));
    }, 30000);

  } catch (error) {
    console.error('Virtual soil card generation error:', error);
    return res.status(200).json(getFallbackResponse(
      req.body.lat || 20.0059,
      req.body.lon || 73.7898,
      req.body.district || 'Nashik'
    ));
  }
};

// Fallback response when Python fails
function getFallbackResponse(lat, lon, district) {
  return {
    success: true,
    source: "fallback",
    confidence: 0.60,
    soil_card: {
      N: 0.65,
      P: 22.5,
      K: 180.0,
      pH: 6.8,
      organic_carbon: 0.75,
      cec: 18.2
    },
    recommendations: [
      {
        nutrient: "Nitrogen",
        status: "Medium",
        action: "Apply Urea @ 60-80 kg/ha"
      },
      {
        nutrient: "Phosphorus",
        status: "Medium",
        action: "Apply Single Super Phosphate @ 150-200 kg/ha"
      },
      {
        nutrient: "Potassium",
        status: "Medium",
        action: "Apply Muriate of Potash @ 75-100 kg/ha"
      },
      {
        nutrient: "pH",
        status: "Optimal",
        action: "No pH correction needed"
      },
      {
        nutrient: "Organic Carbon",
        status: "Medium",
        action: "Apply Farm Yard Manure @ 5-10 tonnes/ha"
      }
    ],
    metadata: {
      latitude: parseFloat(lat),
      longitude: parseFloat(lon),
      district: district,
      note: "Using fallback data due to API unavailability"
    }
  };
}