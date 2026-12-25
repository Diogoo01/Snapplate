import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The names are stored on the phone: renaming one loses the user's choice.
enum Restriction {
  vegetarian('Vegetariano'),
  vegan('Vegano'),
  gluten('Glúten'),
  lactose('Lactose'),
  eggs('Ovos'),
  fish('Peixe'),
  shellfish('Marisco'),
  soy('Soja'),
  peanuts('Amendoins'),
  nuts('Frutos secos');

  const Restriction(this.label);

  final String label;
}

class Profile {
  const Profile({
    this.name = '',
    this.restrictions = const {},
    this.theme = ThemeMode.system,
  });

  final String name;
  final Set<Restriction> restrictions;
  final ThemeMode theme;

  Profile copyWith({
    String? name,
    Set<Restriction>? restrictions,
    ThemeMode? theme,
  }) => Profile(
    name: name ?? this.name,
    restrictions: restrictions ?? this.restrictions,
    theme: theme ?? this.theme,
  );
}

/// Adds or removes [item]. Vegetarian and vegan replace each other.
Set<Restriction> toggleRestriction(Set<Restriction> current, Restriction item) {
  if (current.contains(item)) return {...current}..remove(item);
  const diets = {Restriction.vegetarian, Restriction.vegan};
  return {
    for (final other in current)
      if (!(diets.contains(item) && diets.contains(other))) other,
    item,
  };
}
