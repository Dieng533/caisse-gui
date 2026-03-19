const express = require("express")
const router = express.Router()

const membreController = require("../controllers/membreController")
const authMiddleware = require("../middlewares/authMiddleware")

router.post("/", authMiddleware, membreController.createMembre)

router.get("/:groupeId", authMiddleware, membreController.getMembres)

module.exports = router