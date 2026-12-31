import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/location/site.dart';

part 'squad.g.dart';

@JsonSerializable(constructor: '_restore')
class Squad {
  Squad({int? id}) : id = id ?? gameState.nextSquadId++;
  Squad._restore(this.id);
  factory Squad.temporary() => Squad(id: -1);
  factory Squad.fromJson(Map<String, dynamic> json) => _$SquadFromJson(json);
  Map<String, dynamic> toJson() => _$SquadToJson(this);
  int id;
  String name = "";

  List<Creature>? _members;
  @JsonKey(includeFromJson: false, includeToJson: false)
  List<Creature> get members => _members ??=
      _resolve((id) => pool.firstWhereOrNull((person) => person.id == id));

  void restoreMembers(Map<int, Creature> roster) {
    _members ??= _resolve((id) => roster[id]);
  }

  List<Creature> _resolve(Creature? Function(int) find) {
    final ids = _storedIds;
    _storedIds = null;
    return ids?.map(find).nonNulls.toList() ?? [];
  }

  List<int>? _storedIds;
  @JsonKey(includeFromJson: true, includeToJson: true, name: "members")
  List<int> get _memberIds => members.map((e) => e.id).toList();
  set _memberIds(List<int> value) => _storedIds = value;

  Activity activity = Activity.none();
  List<Item> loot = [];

  @JsonKey(includeToJson: false)
  int get stolenGoodsCount =>
      loot.where((item) => item.isLoot).map((item) => item.stackSize).sum;

  @JsonKey(includeToJson: false)
  Site? get site => members.firstOrNull?.site;
  @JsonKey(includeToJson: false)
  Iterable<Creature> get livingMembers => members.where((m) => m.alive);
}

/// Show one member in a squad-based menu without changing their membership.
Future<void> withIndividualSquad(
  Creature member,
  Future<void> Function(Squad) action,
) async {
  final previous = activeSquad;
  final previousIndex = activeSquadMemberIndex;
  final group = Squad.temporary()..members.add(member);
  squads.add(group);
  activeSquad = group;
  activeSquadMemberIndex = -1;
  try {
    await action(group);
  } finally {
    squads.remove(group);
    activeSquad = previous;
    activeSquadMemberIndex = previousIndex;
  }
}

void cleanGoneSquads() {
  for (int i = squads.length - 1; i >= 0; i--) {
    Squad squad = squads[i];
    for (int j = squad.members.length - 1; j >= 0; j--) {
      Creature creature = squad.members[j];
      if (!creature.alive) creature.squad = null;
    }
    if (squad.members.isEmpty) {
      squads.remove(squad);
    } else if (mode != GameMode.site) {
      squad.site?.addLootAndProcessMoney(squad.loot);
    }
  }
}
