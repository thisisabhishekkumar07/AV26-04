const path = require('path');
const { spawnSync } = require('child_process');

exports.predictYield = (req, res) => {
  const input = req.body;
  if (!input || typeof input !== 'object') {
    return res.status(400).json({ success: false, message: 'Request body must be valid JSON.' });
  }

  try {
    const scriptPath = path.join(__dirname, '../ml/predict.py');
    const result = spawnSync('python3', [scriptPath, JSON.stringify(input)], {
      encoding: 'utf-8',
    });

    if (result.error) {
      return res.status(500).json({ success: false, message: 'Python execution failed.', error: result.error.message });
    }

    if (result.status !== 0 || !result.stdout) {
      return res.status(500).json({
        success: false,
        message: 'Yield prediction failed.',
        error: result.stderr || 'No output from prediction script.',
      });
    }

    let payload;
    try {
      payload = JSON.parse(result.stdout);
    } catch (parseError) {
      return res.status(500).json({ success: false, message: 'Failed to parse prediction output.', error: parseError.message });
    }

    return res.status(200).json({ success: true, ...payload });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Unexpected prediction error.', error: error.message });
  }
};
