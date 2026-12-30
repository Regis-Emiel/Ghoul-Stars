#define QUALITY_POOR 1
#define QUALITY_AVERAGE 2
#define QUALITY_GOOD 3
#define QUALITY_MASTERWORK 4
#define QUALITY_RELIC 5

#define QUALITY_MELEE (1<<0)
#define QUALITY_ACCURACY (1<<1)
#define QUALITY_RECOIL (1<<2)
#define QUALITY_DAMAGE (1<<3)
#define QUALITY_SPREAD (1<<4)
#define QUALITY_ARMOUR (1<<5)

// Projectile ratings are per layer. Add fitted protection before comparing with AP.
#define  ARMOR_BALLISTIC_BASIC		23
#define  ARMOR_BALLISTIC_PRIMAL		25
#define  ARMOR_BALLISTIC_FLAK		28
#define  ARMOR_BALLISTIC_CARAPACE	31
#define  ARMOR_BALLISTIC_XENOS		33
#define  ARMOR_BALLISTIC_POWER_ARMOUR			35
#define  ARMOR_BALLISTIC_ASTARTES		39

#define  ARMOR_LASER_BASIC			23
#define  ARMOR_LASER_PRIMAL			25
#define  ARMOR_LASER_FLAK		28
#define  ARMOR_LASER_CARAPACE			31
#define  ARMOR_LASER_POWER_ARMOUR			35
#define  ARMOR_LASER_ASTARTES			39

#define  ARMOR_MELEE_BASIC			7
#define  ARMOR_MELEE_PRIMAL			9 // Heavy clothing
#define  ARMOR_MELEE_FLAK			10 // Flak armor. Machetes. Knives.
#define  ARMOR_MELEE_CARAPACE		12 // Medieval armor. Swords.
#define  ARMOR_MELEE_POWER_ARM			14 // Power Armor.
#define  ARMOR_MELEE_ASTARTES		15 // Astartes Power armor.

#define  ARMOR_BIO_THIRTY			15
#define  ARMOR_BIO_SMALL			35
#define  ARMOR_BIO_FIFTY		50
#define  ARMOR_BIO_STRONG			75
#define  ARMOR_BIO_SHIELDED			99

#define  ARMOR_RAD_THIRTY			30
#define  ARMOR_RAD_SMALL			45
#define  ARMOR_RAD_FIFTY		50
#define  ARMOR_RAD_SHIELDED			99

#define  ARMOR_BOMB_TEN			10
#define  ARMOR_BOMB_THIRTY			30
#define  ARMOR_BOMB_RESISTANT		55
#define  ARMOR_BOMB_SHIELDED		70

#define  ARMOR_ENERGY_TEN			10
#define  ARMOR_ENERGY_SMALL			25
#define  ARMOR_ENERGY_RESISTANT		40
#define  ARMOR_ENERGY_STRONG		55
#define  ARMOR_ENERGY_SHIELDED		65
