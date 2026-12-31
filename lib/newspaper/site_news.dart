import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:xml/xml.dart';

class SiteNews {
  const SiteNews({
    this.focus,
    this.issues = const [],
    this.censorshipIssues = const [],
    this.priority = 100,
    this.actionPriority,
  });

  final View? focus;
  final List<View> issues;
  final List<View> censorshipIssues;
  final int priority;
  final int? actionPriority;

  List<View> affectedIssues({required bool censored}) =>
      censored && censorshipIssues.isNotEmpty
      ? [...issues, ...censorshipIssues]
      : issues;
}

// Keep the original story effects when a mod is partial or cannot be read.
const standardSiteNews = <SiteType, SiteNews>{
  SiteType.cosmeticsLab: SiteNews(
    focus: View.animalResearch,
    issues: [View.animalResearch, View.womensRights],
  ),
  SiteType.geneticsLab: SiteNews(
    focus: View.genetics,
    issues: [View.animalResearch, View.genetics],
  ),
  SiteType.policeStation: SiteNews(
    priority: 200,
    focus: View.policeBehavior,
    issues: [View.policeBehavior, View.prisons, View.drugs, View.gunControl],
  ),
  SiteType.fireStation: SiteNews(
    priority: 200,
    censorshipIssues: [View.freeSpeech],
  ),
  SiteType.courthouse: SiteNews(
    priority: 200,
    focus: View.justices,
    issues: [
      View.deathPenalty,
      View.justices,
      View.freeSpeech,
      View.lgbtRights,
      View.womensRights,
      View.civilRights,
    ],
  ),
  SiteType.whiteHouse: SiteNews(
    priority: 200,
    issues: [
      View.deathPenalty,
      View.justices,
      View.freeSpeech,
      View.lgbtRights,
      View.womensRights,
      View.civilRights,
    ],
  ),
  SiteType.prison: SiteNews(
    priority: 200,
    focus: View.deathPenalty,
    issues: [View.deathPenalty, View.drugs, View.torture, View.prisons],
  ),
  SiteType.armyBase: SiteNews(
    priority: 200,
    issues: [View.torture, View.military, View.gunControl],
  ),
  SiteType.intelligenceHQ: SiteNews(
    priority: 200,
    focus: View.intelligence,
    issues: [View.intelligence, View.torture, View.prisons],
  ),
  SiteType.sweatshop: SiteNews(
    focus: View.sweatshops,
    issues: [View.sweatshops, View.immigration],
  ),
  SiteType.dirtyIndustry: SiteNews(
    focus: View.pollution,
    issues: [View.sweatshops, View.pollution],
  ),
  SiteType.nuclearPlant: SiteNews(
    priority: 200,
    focus: View.nuclearPower,
    issues: [View.nuclearPower],
  ),
  SiteType.corporateHQ: SiteNews(
    priority: 200,
    focus: View.corporateCulture,
    issues: [View.taxes, View.corporateCulture, View.womensRights],
  ),
  SiteType.ceoHouse: SiteNews(
    priority: 200,
    focus: View.ceoSalary,
    issues: [View.taxes, View.ceoSalary, View.housing],
  ),
  SiteType.amRadioStation: SiteNews(
    priority: 200,
    focus: View.amRadio,
    issues: [
      View.amRadio,
      View.freeSpeech,
      View.lgbtRights,
      View.womensRights,
      View.civilRights,
    ],
  ),
  SiteType.cableNewsStation: SiteNews(
    priority: 200,
    focus: View.cableNews,
    issues: [
      View.cableNews,
      View.freeSpeech,
      View.lgbtRights,
      View.womensRights,
      View.civilRights,
    ],
  ),
  SiteType.upscaleApartment: SiteNews(
    focus: View.housing,
    issues: [
      View.taxes,
      View.ceoSalary,
      View.gunControl,
      View.housing,
      View.retirement,
    ],
  ),
  SiteType.apartment: SiteNews(issues: [View.housing]),
  SiteType.tenement: SiteNews(priority: 10, issues: [View.housing]),
  SiteType.homelessEncampment: SiteNews(issues: [View.housing]),
  SiteType.drugHouse: SiteNews(actionPriority: 0),
  SiteType.barAndGrill: SiteNews(
    focus: View.taxes,
    issues: [
      View.taxes,
      View.ceoSalary,
      View.womensRights,
      View.gunControl,
      View.lgbtRights,
    ],
  ),
  SiteType.bank: SiteNews(
    priority: 200,
    focus: View.taxes,
    issues: [
      View.taxes,
      View.ceoSalary,
      View.corporateCulture,
      View.retirement,
      View.housing,
    ],
  ),
  SiteType.insuranceOffice: SiteNews(
    focus: View.healthcare,
    issues: [View.healthcare, View.corporateCulture],
  ),
  SiteType.nursingHome: SiteNews(
    focus: View.retirement,
    issues: [View.housing, View.retirement, View.healthcare],
  ),
};

Map<SiteType, SiteNews> siteNews = standardSiteNews;

Map<SiteType, SiteNews> parseSiteNews(
  String xml, {
  required void Function(String) warn,
}) {
  final root = XmlDocument.parse(xml).childElements.firstOrNull;
  if (root == null || root.localName != 'siteNews') {
    throw const FormatException('Expected <siteNews> in site_news.xml');
  }
  final sites = SiteType.values.asNameMap();
  final views = View.issues.asNameMap();
  final result = <SiteType, SiteNews>{};
  for (final row in root.childElements) {
    final id = row.getAttribute('idname');
    final type = sites[id];
    if (row.localName != 'site' || type == null || result.containsKey(type)) {
      warn('site_news.xml: skipping unknown or duplicate site "$id"');
      continue;
    }

    bool valid = true;
    View? issue(String? name) {
      if (name == null) return null;
      final view = views[name];
      if (view == null) {
        valid = false;
        warn('site_news.xml: unknown issue "$name" at $id');
      }
      return view;
    }

    final seen = <View>{};
    List<View> issues(String key) {
      final topics = <View>[];
      final names = row.getAttribute(key) ?? '';
      for (final name in names.split(RegExp(r'\s+'))) {
        if (name.isEmpty) continue;
        final topic = issue(name);
        if (topic != null && seen.add(topic)) topics.add(topic);
      }
      return topics;
    }

    int? percent(String key) {
      final raw = row.getAttribute(key);
      if (raw == null) return null;
      final value = int.tryParse(raw, radix: 10);
      if (value != null && value >= 0 && value <= 1000) return value;
      valid = false;
      warn('site_news.xml: expected $key from 0 to 1000 at $id');
      return null;
    }

    final coverage = SiteNews(
      focus: issue(row.getAttribute('focus')),
      issues: issues('issues'),
      censorshipIssues: issues('censorshipIssues'),
      priority: percent('priority') ?? 100,
      actionPriority: percent('actionPriority'),
    );
    if (valid) result[type] = coverage;
  }
  return {...standardSiteNews, ...result};
}
