const { Cotisation } = require("../models");

exports.payerCotisation = async(req,res)=>{

try{

const { membreId, montant } = req.body

let commission = 0

if(montant == 500){
commission = 50
}else if(montant > 500){
commission = 100
}

const cotisation = await Cotisation.create({

MembreId:membreId,
montant,
commission,
datePaiement:new Date(),
statut:"payé"

})

res.json({
message:"Paiement réussi",
cotisation
})

}catch(error){

res.status(500).json(error)

}

}