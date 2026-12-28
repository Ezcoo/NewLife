const preparationWindow = Duration(hours: 4);

/// Returns the saved path from its earliest preparation through [target].
/// Each action appears once, including when reading an older cyclic link.
List<String> preparationPath(Map<String, String> links, String target) {
  final seen = <String>{};
  String? key = target;
  while (key != null && seen.add(key)) {
    key = links[key];
  }
  return seen.toList().reversed.toList();
}

bool createsPreparationCycle(
  Map<String, String> links,
  String target,
  String preparation,
) => preparationPath(links, preparation).contains(target);
