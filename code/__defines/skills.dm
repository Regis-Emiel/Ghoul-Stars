#define SKILL_UNSKILLED   1
#define SKILL_BASIC       2
#define SKILL_TRAINED     3
#define SKILL_EXPERIENCED 4
#define SKILL_MASTER      5
#define SKILL_LEGEND      6
#define SKILL_PRIMARIS    7
#define SKILL_DEMIGOD     8
#define ATTRIBUTE_MIN 1
#define ATTRIBUTE_TRAINING_MAX 30
#define ATTRIBUTE_GODLIKE 36 // Display only. Training still ends at Demigod.
#define ATTRIBUTE_MAX 40
#define ATTRIBUTE_PER_RANK 4
#define RANK_SCORE(RANK) (2 + ((RANK) - SKILL_UNSKILLED) * ATTRIBUTE_PER_RANK)
#define HAS_PERK          SKILL_TRAINED

/// Min skill value selectable
#define SKILL_MIN      SKILL_BASIC
/// Max skill value selectable
#define SKILL_MAX      SKILL_DEMIGOD
/// Default skill value for mobs
#define SKILL_DEFAULT  SKILL_EXPERIENCED
#define EXPERIENCED_MELEE_FORCE 1.64
/// Baseline skill level used for determining mechanical skill multipliers.
#define SKILL_BASELINE SKILL_TRAINED
/// Basic characters take a quarter of the listed failure chance.
#define SKILL_BASIC_FAILURE_MULTIPLIER 0.25

#define SKILL_EASY     SKILL_UNSKILLED
#define SKILL_AVERAGE  SKILL_BASIC
#define SKILL_HARD     SKILL_EXPERIENCED

#define SKILL_BUREAUCRACY   /singleton/hierarchy/skill/organizational/bureaucracy
#define SKILL_FINANCE       /singleton/hierarchy/skill/organizational/finance
#define SKILL_EVA           /singleton/hierarchy/skill/general/EVA
#define SKILL_MECH          /singleton/hierarchy/skill/general/EVA/mech
#define SKILL_PILOT         /singleton/hierarchy/skill/general/pilot
#define SKILL_WILLPOWER     /singleton/hierarchy/skill/general/willpower
#define SKILL_STRENGTH      /singleton/hierarchy/skill/general/strength
#define SKILL_VIGOR         /singleton/hierarchy/skill/general/vigor
#define SKILL_DEXTERITY     /singleton/hierarchy/skill/general/dexterity
#define SKILL_COMPUTER      /singleton/hierarchy/skill/general/computer
#define SKILL_BOTANY        /singleton/hierarchy/skill/service/botany
#define SKILL_COOKING       /singleton/hierarchy/skill/service/cooking
#define SKILL_COMBAT        /singleton/hierarchy/skill/security/combat
#define SKILL_GUNS          /singleton/hierarchy/skill/security/guns
#define SKILL_FORENSICS     /singleton/hierarchy/skill/security/forensics
#define SKILL_CONSTRUCTION  /singleton/hierarchy/skill/engineering/construction
#define SKILL_ELECTRICAL    /singleton/hierarchy/skill/engineering/electrical
#define SKILL_ATMOS         /singleton/hierarchy/skill/engineering/atmos
#define SKILL_ENGINES       /singleton/hierarchy/skill/engineering/engines
#define SKILL_DEVICES       /singleton/hierarchy/skill/research/devices
#define SKILL_SCIENCE       /singleton/hierarchy/skill/research/science
#define SKILL_MEDICAL       /singleton/hierarchy/skill/medical/medical
#define SKILL_ANATOMY       /singleton/hierarchy/skill/medical/anatomy
#define SKILL_CHEMISTRY     /singleton/hierarchy/skill/medical/chemistry
