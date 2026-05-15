const express = require('express');
const multer = require('multer');
const path = require('path');
const { uploadSoilCard } = require('../controllers/soilController');

const uploadsDir = path.join(__dirname, '../uploads');
const upload = multer({ dest: uploadsDir });
const router = express.Router();

router.post('/upload', upload.single('file'), uploadSoilCard);

module.exports = router;
