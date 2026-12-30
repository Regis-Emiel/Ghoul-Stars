/mob/living/carbon
	var/immunity 		= 100		//current immune system strength
	var/immunity_norm 	= 100		//it will regenerate to this value
	var/panimune_course

/mob/living/carbon/proc/handle_viruses()
	if(status_flags & GODMODE)	return 0	//godmode

	if(immunity > 0.2 * immunity_norm && immunity < immunity_norm)
		var/recovery = 0.25
		if(chem_effects[CE_ANTIVIRAL] >= VIRUS_ENGINEERED && ishuman(src))
			var/mob/living/carbon/human/H = src
			if(H.oolitic_filtration() == 1)
				recovery *= 2
		immunity = min(immunity + recovery, immunity_norm)

/mob/living/carbon/proc/virus_immunity()
	var/antibiotic_boost = reagents.get_reagent_amount(/datum/reagent/spaceacillin) / (REAGENTS_OVERDOSE/2)
	return max(immunity/100 * (1+antibiotic_boost), antibiotic_boost)

/mob/living/carbon/proc/immunity_weakness()
	return max(2-virus_immunity(), 0)

#include "plagues.dm"
#include "plague_zombies.dm"
