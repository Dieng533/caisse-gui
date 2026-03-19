const express = require("express")
const router = express.Router()

const paiementController = require("../controllers/paiementController")
const authMiddleware = require("../middlewares/authMiddleware")

router.post("/mock-wave", authMiddleware, paiementController.mockPayment)

module.exports = router