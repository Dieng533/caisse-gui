const { User } = require("../models")
const bcrypt = require("bcrypt")
const jwt = require("jsonwebtoken")

exports.loginSuperAdmin = async (req, res) => {

    try {

        const { email, password } = req.body

        const user = await User.findOne({
            where: { email, role: "super_admin" }
        })

        if (!user) {
            return res.status(404).json({ message: "Admin introuvable" })
        }

        const match = await bcrypt.compare(password, user.password)

        if (!match) {
            return res.status(401).json({ message: "Mot de passe incorrect" })
        }

        const token = jwt.sign(
            { id: user.id, role: user.role },
            process.env.JWT_SECRET,
            { expiresIn: "1d" }
        )

        res.json({
            message: "Connexion réussie",
            token
        })

    } catch (error) {
        res.status(500).json(error)
    }

}

const { Cotisation } = require("../models")
const { Sequelize } = require("sequelize")

exports.totalCommission = async(req,res)=>{

try{

const total = await Cotisation.sum("commission")

res.json({
commissionTotale: total || 0
})

}catch(error){
res.status(500).json(error)
}

}