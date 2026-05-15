const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

exports.uploadSoilCard = (req, res) => {
  if (!req.file) {
    return res.status(400).json({ success: false, message: 'A soil card file is required.' });
  }

  try {
    const uploadsPath = path.join(__dirname, '../uploads');
    if (!fs.existsSync(uploadsPath)) {
      fs.mkdirSync(uploadsPath, { recursive: true });
    }

    const sourcePath = req.file.path;
    const savePath = path.join(uploadsPath, `${Date.now()}_${req.file.originalname}`);
    fs.copyFileSync(sourcePath, savePath);

    const scriptPath = path.join(__dirname, '../ml/extract_soil_data.py');
    const result = spawnSync('python3', [scriptPath, savePath], {
      encoding: 'utf-8',
    });

    if (result.error) {
      return res.status(500).json({ success: false, message: 'Python execution failed.', error: result.error.message });
    }

    if (result.status !== 0 || !result.stdout) {
      return res.status(500).json({
        success: false,
        message: 'Soil data extraction failed.',
        error: result.stderr || 'No output from OCR script.',
      });
    }

    let payload;
    try {
      payload = JSON.parse(result.stdout);
    } catch (parseError) {
      return res.status(500).json({ success: false, message: 'Failed to parse OCR output.', error: parseError.message });
    }

    return res.status(200).json({ success: true, data: payload });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Unexpected upload error.', error: error.message });
  }
};
