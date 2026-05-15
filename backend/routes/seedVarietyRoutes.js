const express = require('express');
const router = express.Router();
const seedVarietyController = require('../controllers/seedVarietyController');

// POST /api/seed-variety/recommend
router.post('/recommend', seedVarietyController.recommendSeedVariety);

module.exports = router;