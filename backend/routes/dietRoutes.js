const express = require('express');
const router = express.Router();
const { generateDietPlan, scanFoodImage } = require('../controllers/dietController');

router.get('/generate/:uid', generateDietPlan);
router.post('/scan', scanFoodImage);

module.exports = router;
