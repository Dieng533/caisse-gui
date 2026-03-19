const { Membre, Groupe } = require("../models")

// Ajouter un membre
exports.createMembre = async (req,res)=>{

try{

const { nom, telephone, GroupeId } = req.body

const groupe = await Groupe.findByPk(GroupeId)

if(!groupe){
return res.status(404).json({message:"Groupe introuvable"})
}

const membre = await Membre.create({
nom,
telephone,
GroupeId
})

res.json(membre)

}catch(err){

res.status(500).json({message:err.message})

}

}


// Liste des membres d'un groupe
exports.getMembres = async (req,res)=>{

try{

const { groupeId } = req.params

const membres = await Membre.findAll({
where:{GroupeId:groupeId}
})

res.json(membres)

}catch(err){

res.status(500).json({message:err.message})

}

}