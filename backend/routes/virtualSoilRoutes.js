const express = require('express');
const { generateVirtualSoilCard } = require('../controllers/virtualSoilController');

const router = express.Router();

// POST /api/virtual-soil/generate
router.post('/generate', generateVirtualSoilCard);

module.exports = router;