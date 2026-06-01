const express = require('express');
const router = express.Router();
const { registerUser, loginUser, logDay, getAnalytics } = require('../controllers/userController');

router.post('/register', registerUser);
router.post('/login', loginUser);
router.post('/log-day', logDay);
router.get('/analytics/:champId', getAnalytics);

module.exports = router;
