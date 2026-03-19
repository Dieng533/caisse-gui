const express = require("express");
const router = express.Router();
const cotisationController = require("../controllers/cotisationController");
const auth = require("../middlewares/authMiddleware");

router.post("/", auth, cotisationController.payerCotisation);

module.exports = router;