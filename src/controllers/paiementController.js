const { Cotisation, Membre, Tour, Groupe } = require("../models")

exports.mockPayment = async (req,res)=>{

try{

const { membreId, groupeId, montant } = req.body

// vérifier membre
const membre = await Membre.findByPk(membreId)

if(!membre){
return res.status(404).json({message:"Membre introuvable"})
}

// simuler paiement wave
const fakeTransaction = {
transactionId: "WAVE_"+Date.now(),
status: "success"
}

// enregistrer cotisation
const cotisation = await Cotisation.create({
montant,
statut:"paye",
MembreId:membreId,
GroupeId:groupeId,
transactionId:fakeTransaction.transactionId
})

res.json({
message:"Paiement simulé avec succès",
transaction:fakeTransaction,
cotisation
})

}catch(err){

res.status(500).json({message:err.message})

}

}