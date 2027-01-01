// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

const _attributeNames = [
  'Strength',
  'Intelligence',
  'Wisdom',
  'Agility',
  'Health',
  'Charisma',
  'Heart',
];
const _baseStats = [4, 3, 1, 5, 6, 4, 8];

/// The same deltas drive both the preview and the actual founder.
class _Answer {
  const _Answer(
    this.text,
    this.movie, {
    this.stats = const {},
    this.skills = const {},
    this.juice = 0,
    this.extra,
    this.lighter,
  });
  final String text;
  final (int, int, int, int) movie;
  final Map<int, int> stats, skills;
  final int juice;
  final String? extra, lighter;

  void apply(Creature founder) {
    founder.juice += founder.game.rules.originJuice(juice);
    stats.forEach(founder.adjustAttribute);
    skills.forEach(
      (id, bonus) => founder.setSkill(id, founder.getSkill(id) + bonus),
    );
  }

  Iterable<String> effects(CampaignRules rules) sync* {
    String signed(int value) => value > 0 ? '+$value' : '$value';
    for (final entry in stats.entries) {
      yield '${_attributeNames[entry.key]} ${signed(entry.value)}';
    }
    for (final entry in skills.entries) {
      yield '${Skill.getName(entry.key)} ${signed(entry.value)}';
    }
    if (extra != null) yield extra!;
    if (juice != 0) yield '+${rules.originJuice(juice)} Juice';
  }
}

extension _ChildhoodScreen on TerraSimulation {
  void _drawQuestion(
    int q,
    Creature? founder,
    int? fate, {
    CampaignRules? preview,
  }) {
    erase();
    final (prompt, answers) = _childhood[q];
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(0, 0, 'Insight into a Revolution: My Traumatic Childhood');
    textAt(0, 66, '${q + 1} of ${_childhood.length}');
    if (founder != null) {
      setColor(COLOR_GREEN, COLOR_BLACK, true);
      textAt(
        2,
        0,
        [
          for (int id = 0; id < _baseStats.length; id++)
            '${Attribute.getName(id)} ${founder.attributes[id].value}',
        ].join('   '),
      );
    } else {
      _option(2, 0, 'R', 'Ask during character creation');
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(4, 0, prompt);
    for (int i = 0; i < answers.length; i++) {
      if (fate != null && fate != i) continue;
      final answer = answers[i];
      final key = Key.a + i;
      final row = 6 + 3 * i;
      setColor(COLOR_GREEN, COLOR_BLACK, true);
      textAt(row, 0, '${String.fromCharCode(key).toUpperCase()} - ');
      setColor(COLOR_WHITE, COLOR_BLACK, true);
      addText(_lighterTone ? answer.lighter ?? answer.text : answer.text);
      setColor(COLOR_WHITE, COLOR_BLACK);
      int y = row + 1;
      String line = '';
      for (final effect in answer.effects(preview ?? rules)) {
        if (line.length + 2 + effect.length > 76) {
          textAt(y++, 4, line);
          line = '';
        }
        line = line.isEmpty ? effect : '$line, $effect';
      }
      textAt(y, 4, line);
      for (int r = row; r <= y; r++) {
        markChoice(r, 0, 80, key);
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK);
    if (founder == null) {
      _option(23, 0, 'Esc', 'Back');
    } else {
      if (q == 0) {
        final sex = switch (founder.genderConservative) {
          GENDER_MALE => 'a boy',
          GENDER_FEMALE => 'a girl',
          _ => 'an intersex baby',
        };
        textAt(21, 0, 'The doctor said I was $sex.');
        textAt(
          22,
          0,
          founder.genderConservative == GENDER_NEUTRAL
              ? 'My parents insisted otherwise. They named me ${founder.properName}.'
              : 'My parents named me ${founder.properName}.',
        );
      } else if (q == 9) {
        final city = multipleCityMode ? 'Seattle, WA' : localCityName;
        textAt(
          22,
          0,
          "I live in $city, and it's about to experience real change.",
        );
      }
      if (fate != null) _option(24, 0, 'Enter', 'Fate has decided. Continue');
    }
  }
}

const _childhood = <(String, List<_Answer>)>[
  (
    "The day I was born in 1984...",
    [
      _Answer(
        "the Polish priest Popieluszko was kidnapped by government agents.",
        (GENRE_SPY, VIEW_RELIGION, VIEW_INTELLIGENCE, ALIGN_STALINIST),
        stats: {ATTRIBUTE_AGILITY: 2},
      ),
      _Answer(
        "was the 3rd anniversary of the assassination attempt on Ronald Reagan.",
        (GENRE_SPY, VIEW_INTELLIGENCE, VIEW_TAXES, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_STRENGTH: 2},
      ),
      _Answer(
        "the Macintosh was introduced.",
        (
          GENRE_SCIFI,
          VIEW_CEOSALARY,
          VIEW_CORPORATECULTURE,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_INTELLIGENCE: 2},
      ),
      _Answer(
        "the Nobel Peace Prize went to Desmond Tutu for opposition to apartheid.",
        (GENRE_DRAMA, VIEW_CIVILRIGHTS, VIEW_MILITARY, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_HEART: 2},
      ),
      _Answer(
        "the Sandanista Front won the elections in Nicaragua.",
        (GENRE_SPY, VIEW_CIVILRIGHTS, VIEW_ELECTIONS, ALIGN_STALINIST),
        stats: {ATTRIBUTE_CHARISMA: 2},
      ),
    ],
  ),
  (
    "When I was bad...",
    [
      _Answer(
        "my parents grounded me and hid my toys, but I knew where they put them.",
        (GENRE_SPY, VIEW_LIBERALCRIMESQUAD, VIEW_INTELLIGENCE, ALIGN_STALINIST),
        stats: {ATTRIBUTE_AGILITY: 1},
        skills: {SKILL_SECURITY: 1},
      ),
      _Answer(
        "my father beat me.  I learned to take a punch earlier than most.",
        (GENRE_WESTERN, VIEW_GUNCONTROL, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_HEALTH: 1},
        skills: {SKILL_HANDTOHAND: 1},
        lighter: "I learned to take a punch early in life.",
      ),
      _Answer(
        "I was sent to my room, where I studied quietly by myself, alone.",
        (
          GENRE_SCIFI,
          VIEW_NUCLEARPOWER,
          VIEW_FREESPEECH,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_INTELLIGENCE: 1},
        skills: {SKILL_WRITING: 1},
      ),
      _Answer(
        "my parents argued with each other about me, but I was never punished.",
        (GENRE_DRAMA, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_STALINIST),
        stats: {ATTRIBUTE_HEART: 1},
        skills: {SKILL_PERSUASION: 1},
      ),
      _Answer(
        "my father lectured me endlessly, trying to make me think like him.",
        (GENRE_DRAMA, VIEW_PATRIOTISM, VIEW_FREESPEECH, ALIGN_STALINIST),
        stats: {ATTRIBUTE_CHARISMA: 1},
        skills: {SKILL_PSYCHOLOGY: 1},
      ),
    ],
  ),
  (
    "In elementary school...",
    [
      _Answer(
        "I was mischievous, and always up to something.",
        (GENRE_SPY, VIEW_RELIGION, VIEW_FREESPEECH, ALIGN_STALINIST),
        stats: {ATTRIBUTE_AGILITY: 1},
        skills: {SKILL_DISGUISE: 1},
      ),
      _Answer(
        "I had a lot of repressed anger.  I hurt animals.",
        (
          GENRE_HORROR,
          VIEW_ANIMALRESEARCH,
          VIEW_GUNCONTROL,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {
          ATTRIBUTE_AGILITY: 1,
          ATTRIBUTE_HEART: -1,
          ATTRIBUTE_STRENGTH: 1,
        },
        skills: {SKILL_PSYCHOLOGY: 1},
        lighter: "I took my anger out on animals.",
      ),
      _Answer(
        "I was at the head of the class, and I worked very hard.",
        (GENRE_SPY, VIEW_FREESPEECH, VIEW_INTELLIGENCE, ALIGN_STALINIST),
        stats: {ATTRIBUTE_INTELLIGENCE: 1},
        skills: {SKILL_WRITING: 1},
      ),
      _Answer(
        "I was unruly and often fought with the other children.",
        (GENRE_NOIR, VIEW_PRISONS, VIEW_GUNCONTROL, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_STRENGTH: 1},
        skills: {SKILL_HANDTOHAND: 1},
      ),
      _Answer(
        "I was the class clown.  I even had some friends.",
        (
          GENRE_SCIFI,
          VIEW_POLLUTION,
          VIEW_NUCLEARPOWER,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_CHARISMA: 1},
        skills: {SKILL_PERSUASION: 1},
      ),
    ],
  ),
  (
    "When I turned 10...",
    [
      _Answer(
        "my parents divorced.  Whenever I talked, they argued, so I stayed quiet.",
        (GENRE_DRAMA, VIEW_FREESPEECH, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_STEALTH: 1},
      ),
      _Answer(
        "my parents divorced.  Violently.",
        (GENRE_DRAMA, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_HANDTOHAND: 1},
        lighter: "my parents went through a bitter divorce.",
      ),
      _Answer(
        "my parents divorced.  Acrimoniously.  I once tripped over the paperwork!",
        (GENRE_DRAMA, VIEW_WOMEN, VIEW_JUSTICES, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_LAW: 1},
      ),
      _Answer(
        "my parents divorced.  Mom slept with the divorce lawyer.",
        (GENRE_ROMANCE, VIEW_WOMEN, VIEW_SEXUALFREEDOM, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_SEDUCTION: 1},
      ),
      _Answer(
        "my parents divorced.  It still hurts to read my old diary.",
        (GENRE_DRAMA, VIEW_FREESPEECH, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_WRITING: 1},
      ),
    ],
  ),
  (
    "In junior high school...",
    [
      _Answer(
        "I was into chemistry.  I wanted to know what made the world tick.",
        (GENRE_SCIFI, VIEW_GENETICS, VIEW_SUPERHUMANS, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_INTELLIGENCE: 2},
        skills: {SKILL_SCIENCE: 2},
      ),
      _Answer(
        "I played guitar in a grunge band.  We sucked, but so did life.",
        (GENRE_DRAMA, VIEW_FREESPEECH, -1, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_CHARISMA: 2},
        skills: {SKILL_MUSIC: 2},
      ),
      _Answer(
        "I drew things, a lot.  I was drawing a world better than this.",
        (GENRE_DRAMA, VIEW_FREESPEECH, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_HEART: 2},
        skills: {SKILL_ART: 2},
      ),
      _Answer(
        "I played violent video games at home.  I was a total outcast.",
        (GENRE_ACTION, VIEW_GUNCONTROL, -1, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_AGILITY: 2},
        skills: {SKILL_COMPUTERS: 2},
      ),
      _Answer(
        "I was obsessed with swords, and started lifting weights.",
        (GENRE_FANTASY, -1, -1, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_STRENGTH: 2},
        skills: {SKILL_SWORD: 2},
      ),
    ],
  ),
  (
    "Things were getting really bad...",
    [
      _Answer(
        "when I stole my first car.  I got a few blocks before I totaled it.",
        (GENRE_NOIR, -1, -1, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_DRIVING: 1, SKILL_SECURITY: 1},
      ),
      _Answer(
        "and I went to live with my dad.  He had been in Nam and he still drank.",
        (GENRE_WAR, VIEW_MILITARY, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_SHOTGUN: 1, SKILL_RIFLE: 1, SKILL_PSYCHOLOGY: 1},
      ),
      _Answer(
        "and I went completely goth.  I had no friends and made costumes by myself.",
        (GENRE_DRAMA, VIEW_FREESPEECH, VIEW_RELIGION, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_TAILORING: 2},
      ),
      _Answer(
        "when I was sent to religious counseling, just stressing me out more.",
        (GENRE_DRAMA, VIEW_RELIGION, VIEW_FREESPEECH, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_RELIGION: 1, SKILL_PSYCHOLOGY: 1},
      ),
      _Answer(
        "and I tried being a teacher's assistant.  It just made me a target.",
        (GENRE_DRAMA, VIEW_FREESPEECH, -1, ALIGN_ARCHCONSERVATIVE),
        skills: {SKILL_TEACHING: 2},
      ),
    ],
  ),
  (
    "Well, I knew it had reached a crescendo when...",
    [
      _Answer(
        "I stole a cop car when I was only 14.  I went to juvie for 6 months.",
        (GENRE_NOIR, VIEW_PRISONS, VIEW_POLICEBEHAVIOR, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_INTELLIGENCE: 1},
        skills: {SKILL_DRIVING: 1, SKILL_SECURITY: 1},
      ),
      _Answer(
        "my step mom shot her ex-husband, my dad, with a shotgun.  She got off.",
        (GENRE_NOIR, VIEW_GUNCONTROL, VIEW_WOMEN, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_AGILITY: 1},
        skills: {SKILL_SHOTGUN: 2},
        lighter: "my stepmother was acquitted after a shooting in the family.",
      ),
      _Answer(
        "I tried wrestling for a quarter, desperate to fit in.",
        (GENRE_NOIR, -1, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_STRENGTH: 1},
        skills: {SKILL_HANDTOHAND: 2},
      ),
      _Answer(
        "I got caught making out, and now I needed to be 'cured' of homosexuality.",
        (GENRE_ROMANCE, VIEW_GAY, -1, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_HEART: 1},
        skills: {SKILL_SEDUCTION: 1, SKILL_RELIGION: 1},
        lighter: "my family sent me to counseling over who I liked.",
      ),
      _Answer(
        "I resorted to controlling people.  Had my own clique of outcasts.",
        (GENRE_DRAMA, -1, VIEW_PATRIOTISM, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_CHARISMA: 1},
        skills: {SKILL_PERSUASION: 2},
      ),
    ],
  ),
  (
    "I was only 15 when I ran away, and...",
    [
      _Answer(
        "I started robbing houses:  rich people only.  I was fed up with their crap.",
        (GENRE_NOIR, VIEW_TAXES, VIEW_CEOSALARY, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_AGILITY: 1},
        skills: {SKILL_SECURITY: 1, SKILL_STEALTH: 1},
      ),
      _Answer(
        "I hung out with thugs and beat the shit out of people.",
        (GENRE_NOIR, -1, VIEW_DRUGS, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_STRENGTH: 1},
        skills: {SKILL_HANDTOHAND: 2},
        lighter: "I got into fights with a local gang.",
      ),
      _Answer(
        "I got a horrible job working fast food, smiling as people fed the man.",
        (GENRE_DRAMA, VIEW_FOOD, VIEW_CORPORATECULTURE, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_CHARISMA: 1},
        skills: {SKILL_BUSINESS: 2},
      ),
      _Answer(
        "I let people pay me for sex.  I needed the money to survive.",
        (
          GENRE_NOIR,
          VIEW_SEXUALFREEDOM,
          VIEW_CORPORATECULTURE,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_HEART: -1, ATTRIBUTE_CHARISMA: 2},
        skills: {SKILL_SEDUCTION: 2},
        lighter: "I did what I could to earn money and survive.",
      ),
      _Answer(
        "I volunteered for a left-wing candidate. It wasn't *real*, though, you know?",
        (GENRE_DRAMA, VIEW_ELECTIONS, -1, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_INTELLIGENCE: 1},
        skills: {SKILL_LAW: 1, SKILL_PERSUASION: 1},
      ),
    ],
  ),
  (
    "Life went on.  On my 18th birthday...",
    [
      _Answer(
        "I got my hands on a sports car. The owner must have been pissed.",
        (
          GENRE_NOIR,
          VIEW_POLICEBEHAVIOR,
          VIEW_CEOSALARY,
          ALIGN_ARCHCONSERVATIVE,
        ),
        extra: r"Stolen sports car (10 heat)",
      ),
      _Answer("I bought myself an assault rifle.", (
        GENRE_ACTION,
        VIEW_GUNCONTROL,
        -1,
        ALIGN_ARCHCONSERVATIVE,
      ), extra: r"AK-47 and ammunition"),
      _Answer("I celebrated.  I'd saved a thousand bucks!", (
        GENRE_NOIR,
        VIEW_TAXES,
        VIEW_CEOSALARY,
        ALIGN_ARCHCONSERVATIVE,
      ), extra: r"$1,000"),
      _Answer(
        "I went to a party and met a cool law student.  We've been dating since.",
        (
          GENRE_ROMANCE,
          VIEW_SEXUALFREEDOM,
          VIEW_JUSTICES,
          ALIGN_ARCHCONSERVATIVE,
        ),
        extra: r"Lawyer sleeper and a mapped workplace",
      ),
      _Answer(
        "I managed to acquire secret maps of several major buildings downtown.",
        (
          GENRE_SPY,
          VIEW_LIBERALCRIMESQUAD,
          VIEW_JUSTICES,
          ALIGN_ARCHCONSERVATIVE,
        ),
        extra: r"Secret building maps",
      ),
    ],
  ),
  (
    "For the past few years, I've been...",
    [
      _Answer(
        "stealing from Corporations.  I know they're still keeping more secrets.",
        (
          GENRE_SPY,
          VIEW_CEOSALARY,
          VIEW_CORPORATECULTURE,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_INTELLIGENCE: 2, ATTRIBUTE_AGILITY: 2},
        skills: {SKILL_SECURITY: 2, SKILL_STEALTH: 2},
        extra: r"Upscale apartment, black clothes, $500",
      ),
      _Answer(
        "a violent criminal.  Nothing can change me, or stand in my way.",
        (GENRE_NOIR, VIEW_GUNCONTROL, VIEW_PRISONS, ALIGN_ARCHCONSERVATIVE),
        stats: {
          ATTRIBUTE_AGILITY: 2,
          ATTRIBUTE_HEALTH: 2,
          ATTRIBUTE_STRENGTH: 2,
        },
        skills: {SKILL_RIFLE: 2, SKILL_PISTOL: 2, SKILL_STREETSENSE: 2},
        extra: r"Crack house, 100 rations, 4 gang members",
      ),
      _Answer(
        "taking college courses.  I can see how much the country needs help.",
        (
          GENRE_SPACEOPERA,
          VIEW_GENETICS,
          VIEW_PATRIOTISM,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {ATTRIBUTE_INTELLIGENCE: 4},
        skills: {
          SKILL_SCIENCE: 2,
          SKILL_COMPUTERS: 2,
          SKILL_WRITING: 2,
          SKILL_TEACHING: 2,
          SKILL_BUSINESS: 1,
          SKILL_LAW: 1,
        },
        extra: r"Apartment, $200",
      ),
      _Answer(
        "surviving alone, just like anyone.  But we can't go on like this.",
        (
          GENRE_NOIR,
          VIEW_SEXUALFREEDOM,
          VIEW_PATRIOTISM,
          ALIGN_ARCHCONSERVATIVE,
        ),
        stats: {
          ATTRIBUTE_INTELLIGENCE: 2,
          ATTRIBUTE_AGILITY: 2,
          ATTRIBUTE_HEALTH: 3,
          ATTRIBUTE_HEART: 1,
          ATTRIBUTE_STRENGTH: 1,
          ATTRIBUTE_CHARISMA: 1,
        },
        skills: {SKILL_FIRSTAID: 2, SKILL_STREETSENSE: 2},
        extra: r"Homeless shelter",
      ),
      _Answer(
        "writing my manifesto and refining my image.  I'm ready to lead.",
        (GENRE_WAR, VIEW_FREESPEECH, VIEW_ELECTIONS, ALIGN_ARCHCONSERVATIVE),
        stats: {ATTRIBUTE_CHARISMA: 2, ATTRIBUTE_INTELLIGENCE: 2},
        skills: {SKILL_LAW: 1, SKILL_WRITING: 1, SKILL_PERSUASION: 2},
        extra: r"Tenement, $50",
        juice: 50,
      ),
    ],
  ),
];
