// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../simulation.dart';

/// Mutable state of one Terra Vitae campaign. All tables, actors, site
/// maps and random streams are owned by this instance.
final class TerraSimulation extends _Session {
  TerraSimulation(
    super.host,
    super.content, {
    super.restored,
    super.initialSeed,
  }) {
    // The original global actors are constructed before the main RNG is
    // seeded. Preserve their ID allocations without consuming campaign draws.
    encounters = List.generate(18, (_) => Creature(this), growable: false);
    uniqueCreatures = UniqueCreatures(this);
    rng = CampaignRandom(initialSeed);
  }

  CampaignRules rules = CampaignRules();
  late List<Creature> encounters;
  late UniqueCreatures uniqueCreatures;
  List<SiteMap> siteMaps = <SiteMap>[];
  bool multipleCityMode = false;
  List<ClipType> clipTypes = <ClipType>[];
  List<WeaponType> weaponTypes = <WeaponType>[];
  List<ArmorType> armorTypes = <ArmorType>[];
  List<LootType> lootTypes = <LootType>[];
  List<CreatureType> creatureTypes = <CreatureType>[];
  List<VehicleType> vehicleTypes = <VehicleType>[];
  int curCreatureId = 0;
  List<Item> groundLoot = <Item>[];
  List<Location> locations = <Location>[];
  List<Vehicle> vehicles = <Vehicle>[];
  int showCarPrefs = 1;
  int oldMapMode = 0;
  List<List<List<SiteBlock>>> levelMap = List<List<List<SiteBlock>>>.generate(
    70,
    (_) => List<List<SiteBlock>>.generate(
      23,
      (_) => List<SiteBlock>.generate(10, (_) => SiteBlock(), growable: false),
      growable: false,
    ),
    growable: false,
  );
  Chase chase = Chase();
  bool escapingSite = false;
  FixedText slogan = FixedText(80);
  List<Creature> pool = <Creature>[];
  List<Child> children = <Child>[];
  List<Squad> squads = <Squad>[];
  Squad? activeSquad;
  int nextSquadId = 0;
  List<Movie> films = <Movie>[];
  List<MovieCharacter> movieActors = <MovieCharacter>[];
  List<Lobby> lobbies = <Lobby>[];
  int globalViolenceCounter = 0;
  int globalViolenceThreshold = VIOLENCE_CIVILWAR_NORMAL;
  int disbanding = 0;
  int disbandtime = 0;
  int cantseereason = 0;
  List<int> activeSortingChoice = List<int>.filled(11, 0);
  int loaded = 0;
  int mode = GAMEMODE_TITLE;
  int offendedCorps = 0;
  int offendedCia = 0;
  int offendedAmradio = 0;
  int offendedCablenews = 0;
  int offendedFiremen = 0;
  int offendedChurch = 0;
  int offendedSuperheroes = 0;
  int offendedSupercriminals = 0;
  int offendedMafia = 0;
  int offendedGangs = 0;
  int offendedTerravitae = 0;
  int contractedGangs = 0;
  int contractedMafia = 0;
  int contractedIca = 0;
  int offendedMurderers = 0;
  int offendedSportsteams = 0;
  int engenderedTerravitae = 0;
  int corpsVersusTv = 0;
  int policeHeat = 0;
  List<int> attorneySeed = List<int>.filled(4, 0);
  int selectedSiege = -1;
  FixedText localCityName = FixedText(80);
  int lcsCherryBusted = 0;
  int ccsCherryBusted = 0;
  int month = 1;
  int year = 2009;
  int amendNum = 28;
  bool termLimits = false;
  bool reaganified = false;
  bool stalinized = false;
  bool deagle = false;
  bool m249 = false;
  List<int> attitude = List<int>.filled(38, 0);
  List<int> publicInterest = List<int>.filled(38, 0);
  List<int> backgroundLiberalInfluence = List<int>.filled(38, 0);
  List<int> laws = List<int>.filled(27, 0);
  List<int> house = List<int>.filled(435, 0);
  List<int> senate = List<int>.filled(100, 0);
  List<int> court = List<int>.filled(9, 0);
  List<FixedText> courtName = List<FixedText>.generate(
    9,
    (_) => FixedText(80),
    growable: false,
  );
  List<int> executive = List<int>.filled(4, 0);
  int execTerm = 1;
  List<FixedText> execName = List<FixedText>.generate(
    4,
    (_) => FixedText(80),
    growable: false,
  );
  int presParty = CONSERVATIVE_PARTY;
  FixedText oldPresidentName = FixedText(80);
  int statRecruits = 0;
  int statKidnappings = 0;
  int statDead = 0;
  int statKills = 0;
  int statBuys = 0;
  int statBurns = 0;
  int ustatRecruits = 0;
  int ustatKidnappings = 0;
  int ustatDead = 0;
  int ustatKills = 0;
  int ustatFunds = 0;
  int ustatSpent = 0;
  int ustatBuys = 0;
  int ustatBurns = 0;
  int locx = 0;
  int locy = 0;
  int locz = 0;
  int siteType = 0;
  int siteAlienate = 0;
  int siteAlarm = 0;
  int siteAlarmTimer = 0;
  int postAlarmTimer = 0;
  int siteOnFire = 0;
  int siteCrime = 0;
  int curSite = 0;
  bool mapShowing = false;
  bool encounterWarnings = false;
  int foughtThisRound = 0;
  bool autosave = true;
  int day = 1;
  Ledger ledger = Ledger();
  int partyStatus = -1;
  int winCondition = WINCONDITION_ELITE;
  int fieldSkillRate = FIELDSKILLRATE_FAST;
  int movieFrequency = MOVIENUMBER_FREQUENT;
  int movieDetails = 0;
  bool noTermLimit = false;
  bool noCourtPurge = false;
  bool stalinMode = false;
  int endGameState = ENDGAME_NONE;
  int ccsExposure = CCSEXPOSURE_NONE;
  int necState = NEC_DORMANT;
  int necStrength = 0;
  List<int> necDefeats = List<int>.filled(34, 0);
  int terraVitaeHealth = 0;
  int terraVitaeJuice = 0;
  int wildernessHealth = 0;
  int vivianPinesSpawned = 0;
  List<int> supervillainsexposed = List<int>.filled(3, 0);
  int ccsKills = 0;
  int ccsSiegeKills = 0;
  int ccsBossKills = 0;
  int supervillainKills = 0;
  List<DatingSession> dates = <DatingSession>[];
  List<Recruitment> recruits = <Recruitment>[];
  List<NewsStory> newsStories = <NewsStory>[];
  NewsStory? siteStory;
  List<HighScore> scores = List<HighScore>.generate(
    5,
    (_) => HighScore(),
    growable: false,
  );
  int yourScore = -1;
  int autoCongress = 0;
  int autoCourt = 0;
  int autoElection = 0;
  int houseLiberal = 0;
  int houseStalin = 0;
  int senateLiberal = 0;
  int senateStalin = 0;
  int primaryLiberal = 0;
  int primaryConservative = 0;
  int presLiberal = 0;
  int presStalin = 0;
  int courtLiberal = 0;
  int courtStalin = 0;
  int amradioattacktarget = -1;
  int cablenewsattacktarget = -1;
  int churchattacktarget = -1;
  int globalDisableCriminalization = 0;
  int preventnewmovies = 0;
  bool cheatShowPools = false;
  GameFile? terraVitaeRecord;
  int globalDifficultyCounter = 0;
  List<int> regionOccupation = List<int>.filled(56, 0);
  List<RevolutionaryArmy> revolutionaryArmies = <RevolutionaryArmy>[];
  List<int> lawHeat = List<int>.filled(27, 0);
  int civilwarcherry = 0;
  int classlist = 0;
  List<RecruitData> recruitableCreatures = <RecruitData>[
    RecruitData(CREATURE_VETERAN, FixedText.fromString("Army Veteran"), 4),
    RecruitData(CREATURE_ATHLETE, FixedText.fromString("Athlete"), 4),
    RecruitData(
      CREATURE_COLLEGESTUDENT,
      FixedText.fromString("College Student"),
      1,
    ),
    RecruitData(
      CREATURE_PROGRAMMER,
      FixedText.fromString("Computer Programmer"),
      4,
    ),
    RecruitData(CREATURE_DANCER, FixedText.fromString("Dancer"), 4),
    RecruitData(CREATURE_DOCTOR, FixedText.fromString("Doctor"), 4),
    RecruitData(
      CREATURE_FASHIONDESIGNER,
      FixedText.fromString("Fashion Designer"),
      6,
    ),
    RecruitData(CREATURE_GANGMEMBER, FixedText.fromString("Gang Member"), 2),
    RecruitData(CREATURE_HIPPIE, FixedText.fromString("Hippie"), 1),
    RecruitData(CREATURE_JOURNALIST, FixedText.fromString("Journalist"), 4),
    RecruitData(CREATURE_JUDGE_LIBERAL, FixedText.fromString("Judge"), 6),
    RecruitData(CREATURE_LAWYER, FixedText.fromString("Lawyer"), 4),
    RecruitData(CREATURE_LOCKSMITH, FixedText.fromString("Locksmith"), 6),
    RecruitData(
      CREATURE_MARTIALARTIST,
      FixedText.fromString("Martial Artist"),
      4,
    ),
    RecruitData(CREATURE_MUSICIAN, FixedText.fromString("Musician"), 4),
    RecruitData(CREATURE_MUTANT, FixedText.fromString("Mutant"), 4),
    RecruitData(CREATURE_PROSTITUTE, FixedText.fromString("Prostitute"), 2),
    RecruitData(CREATURE_PSYCHOLOGIST, FixedText.fromString("Psychologist"), 4),
    RecruitData(CREATURE_TAXIDRIVER, FixedText.fromString("Taxi Driver"), 4),
    RecruitData(CREATURE_TEACHER, FixedText.fromString("Teacher"), 4),
  ];
  bool playerAttack = false;
  int nextVehicleId = 0;
  int vehicleTypeCount = 0;
  int itemTypeCount = 0;
  int creatureTypeCount = 0;
  late FixedText anyCityName = FixedText(400);
  int initanycityname = 0;
  bool tvLeaderAlreadyDied = false;
  Creature? localCreature;
  late FixedText myList = FixedText(4096);
  int moviesCreated = -1;
  int swatCounter = 0;
}
