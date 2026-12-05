import '../../../core/assets.dart';

class Ingredient {
  const Ingredient(this.amount, this.name);
  final String amount;
  final String name;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.kcal,
    required this.minutes,
    required this.priceK,
    required this.image,
    required this.categories,
    this.subtitle = '',
    this.ingredients = Recipes.tunaIngredients,
    this.steps = Recipes.tunaSteps,
  });

  final String id;
  final String name;
  final int kcal;
  final int minutes;

  /// Estimasi harga dalam ribu rupiah (25 = 25K).
  final int priceK;
  final String image;
  final List<String> categories;
  final String subtitle;
  final List<Ingredient> ingredients;
  final List<String> steps;

  String get meta => '$kcal kcal • ${minutes}m';
}

/// Rentang budget dari dropdown "Budget" di Figma.
class BudgetRange {
  const BudgetRange(this.label, this.minK, this.maxK);
  final String label;
  final int minK;
  final int maxK;

  bool contains(int priceK) => priceK >= minK && priceK <= maxK;

  static const List<BudgetRange> all = [
    BudgetRange('10k - 20k', 10, 20),
    BudgetRange('21k - 30k', 21, 30),
    BudgetRange('31k - 50k', 31, 50),
    BudgetRange('51k - 100k', 51, 100),
  ];
}

class Recipes {
  Recipes._();

  /// Urutan kategori di "Top Categories" & layar Filter.
  static const List<String> categories = [
    'Breakfast',
    'Launch',
    'Dinner',
    'Sugar Free',
    'Low Calories',
    'Vegetarian',
    'Snack',
    'Salad',
    'Soup',
  ];

  /// Bagian yang tampil di beranda NutriFit.
  static const List<String> homeSections = ['Breakfast', 'Launch', 'Dinner', 'Salad'];

  // Isi resep dari frame "food menu" (NUT-08 / NUT-09).
  static const List<Ingredient> tunaIngredients = [
    Ingredient('250 g', 'Basmati rice'),
    Ingredient('1/2 tsp', 'Ginger, grated'),
    Ingredient('1 1/2 tbsp', 'Soy sauce'),
    Ingredient('1/2 tbsp', 'Sesame oil'),
    Ingredient('1/2 tbsp', 'Rice Vinegar'),
    Ingredient('230 g', 'Tuna, drained'),
    Ingredient('1 cup', 'Spinach'),
    Ingredient('1 cup', 'cherry tomato, quartered'),
    Ingredient('1 cup', 'Green peas, blanched'),
  ];

  static const List<String> tunaSteps = [
    'Cook rice according to package intructions. Keep warm.',
    'In a bowl, add ginger, soy sauce, sesame oil, vinegar and tuna; toss to combine.',
    'Place rice in a bowl. Top with tuna mixture, spinach,tomatoes and green peas. Yum!',
  ];

  static const List<Ingredient> _oatIngredients = [
    Ingredient('1/2 cup', 'Rolled oats'),
    Ingredient('1', 'Banana, sliced'),
    Ingredient('3', 'Egg whites'),
    Ingredient('1 cup', 'Low fat milk'),
    Ingredient('1 handful', 'Blueberries & strawberries'),
  ];
  static const List<String> _oatSteps = [
    'Cook oats with milk over medium heat for 5 minutes.',
    'Whisk in the egg whites and stir until creamy and cooked through.',
    'Top with banana slices and fresh berries.',
  ];

  static const List<Ingredient> _chickenIngredients = [
    Ingredient('200 g', 'Chicken breast'),
    Ingredient('2 tbsp', 'Basil pesto'),
    Ingredient('1 cup', 'Brown rice, cooked'),
    Ingredient('1 cup', 'Green beans'),
    Ingredient('1/2', 'Red bell pepper, sliced'),
  ];
  static const List<String> _chickenSteps = [
    'Season the chicken and pan-sear for 6 minutes per side.',
    'Saute the vegetables until tender-crisp.',
    'Slice the chicken, toss with pesto and serve over rice with vegetables.',
  ];

  static const List<Ingredient> _fishIngredients = [
    Ingredient('200 g', 'Red snapper fillet'),
    Ingredient('1', 'Lemon'),
    Ingredient('2 cloves', 'Garlic, minced'),
    Ingredient('1 tbsp', 'Olive oil'),
    Ingredient('1 tsp', 'Paprika'),
  ];
  static const List<String> _fishSteps = [
    'Rub the fish with olive oil, garlic, paprika, salt and pepper.',
    'Grill for 4-5 minutes per side until it flakes easily.',
    'Squeeze lemon on top and serve warm.',
  ];

  static const List<Ingredient> _saladIngredients = [
    Ingredient('150 g', 'Chicken breast, grilled'),
    Ingredient('1', 'Sweet potato, cubed & roasted'),
    Ingredient('2 cups', 'Lettuce'),
    Ingredient('1/2', 'Avocado'),
    Ingredient('1 tbsp', 'Honey mustard dressing'),
  ];
  static const List<String> _saladSteps = [
    'Roast sweet potato cubes at 200°C for 20 minutes.',
    'Slice the grilled chicken and avocado.',
    'Combine everything in a bowl and drizzle with dressing.',
  ];

  static const List<Ingredient> _tofuIngredients = [
    Ingredient('200 g', 'Firm tofu'),
    Ingredient('100 g', 'Tempeh'),
    Ingredient('1 cup', 'Green beans'),
    Ingredient('2 cloves', 'Garlic'),
    Ingredient('1 tbsp', 'Soy sauce'),
  ];
  static const List<String> _tofuSteps = [
    'Cut tofu, tempeh and green beans into bite-size pieces.',
    'Stir-fry garlic, then add tofu and tempeh until golden.',
    'Add green beans and soy sauce, cook for 3 more minutes.',
  ];

  static const List<Recipe> all = [
    // Free to Try (kartu besar di atas)
    Recipe(
      id: 'quinoa-power-bowl',
      name: 'Roasted Quinoa Power Bowl',
      subtitle: 'High fiber, low glycemic index prep for muscle recovery.',
      kcal: 420,
      minutes: 25,
      priceK: 25,
      image: Assets.foodTunaBowl,
      categories: ['Free', 'Launch', 'Sugar Free'],
    ),
    Recipe(
      id: 'beef-teriyaki',
      name: 'Low Calorie Beef Teriyaki',
      subtitle: 'Lean beef with a light homemade teriyaki glaze.',
      kcal: 350,
      minutes: 20,
      priceK: 35,
      image: Assets.foodRedSnapper,
      categories: ['Free', 'Dinner', 'Low Calories'],
      ingredients: _fishIngredients,
      steps: _fishSteps,
    ),
    Recipe(
      id: 'tumis-buncis-tempe',
      name: 'Low Calorie Tumis Buncis Tempe',
      subtitle: 'Indonesian stir-fry, rich in plant protein.',
      kcal: 260,
      minutes: 15,
      priceK: 12,
      image: Assets.foodPestoChicken,
      categories: ['Free', 'Vegetarian', 'Low Calories'],
      ingredients: _tofuIngredients,
      steps: _tofuSteps,
    ),
    Recipe(
      id: 'tofu-scramble',
      name: 'Tofu Scramble',
      subtitle: 'Protein-packed vegan breakfast.',
      kcal: 240,
      minutes: 10,
      priceK: 15,
      image: Assets.foodBananaOatmeal,
      categories: ['Free', 'Vegetarian', 'Breakfast'],
      ingredients: _tofuIngredients,
      steps: _tofuSteps,
    ),
    // Breakfast (NUT-04)
    Recipe(
      id: 'coconut-french-toast',
      name: 'Toasted Coconut French Toast',
      kcal: 380,
      minutes: 20,
      priceK: 25,
      image: Assets.foodBananaOatmeal,
      categories: ['Breakfast', 'Snack'],
      ingredients: _oatIngredients,
      steps: _oatSteps,
    ),
    Recipe(
      id: 'banana-oatmeal',
      name: 'Banana Oatmeal & Egg Whites',
      kcal: 380,
      minutes: 10,
      priceK: 30,
      image: Assets.foodBananaOatmeal,
      categories: ['Breakfast', 'Snack'],
      ingredients: _oatIngredients,
      steps: _oatSteps,
    ),
    Recipe(
      id: 'protein-pasta-salad',
      name: 'Protein Pasta Salad',
      kcal: 380,
      minutes: 15,
      priceK: 15,
      image: Assets.foodChickenSweetPotato,
      categories: ['Breakfast'],
      ingredients: _saladIngredients,
      steps: _saladSteps,
    ),
    // Launch
    Recipe(
      id: 'easy-pesto-chicken',
      name: 'Easy Pesto Chicken',
      kcal: 523,
      minutes: 15,
      priceK: 28,
      image: Assets.foodPestoChicken,
      categories: ['Launch'],
      ingredients: _chickenIngredients,
      steps: _chickenSteps,
    ),
    Recipe(
      id: 'lemon-thyme-chicken',
      name: 'Creamy Lemon Thyme Chicken',
      kcal: 227,
      minutes: 15,
      priceK: 32,
      image: Assets.foodPestoChicken,
      categories: ['Launch', 'Low Calories'],
      ingredients: _chickenIngredients,
      steps: _chickenSteps,
    ),
    Recipe(
      id: 'garlic-chicken-rice',
      name: 'Creamy Garlic Chicken & Rice',
      kcal: 387,
      minutes: 15,
      priceK: 27,
      image: Assets.foodPestoChicken,
      categories: ['Launch'],
      ingredients: _chickenIngredients,
      steps: _chickenSteps,
    ),
    // Dinner
    Recipe(
      id: 'grilled-red-snapper',
      name: 'grilled red snapper',
      kcal: 185,
      minutes: 15,
      priceK: 45,
      image: Assets.foodRedSnapper,
      categories: ['Dinner', 'Low Calories', 'Sugar Free'],
      ingredients: _fishIngredients,
      steps: _fishSteps,
    ),
    Recipe(
      id: 'pesto-shrimp',
      name: 'Pesto Shrimp',
      kcal: 330,
      minutes: 15,
      priceK: 55,
      image: Assets.foodRedSnapper,
      categories: ['Dinner'],
      ingredients: _fishIngredients,
      steps: _fishSteps,
    ),
    Recipe(
      id: 'teriyaki-chicken-broccoli',
      name: 'Teriyaki Chicken with Broccoli',
      kcal: 426,
      minutes: 15,
      priceK: 30,
      image: Assets.foodPestoChicken,
      categories: ['Dinner'],
      ingredients: _chickenIngredients,
      steps: _chickenSteps,
    ),
    // Salad (NUT-06)
    Recipe(
      id: 'chicken-sweet-potato',
      name: 'Chicken & Sweet Potato',
      kcal: 542,
      minutes: 10,
      priceK: 17,
      image: Assets.foodChickenSweetPotato,
      categories: ['Salad', 'Sugar Free'],
      ingredients: _saladIngredients,
      steps: _saladSteps,
    ),
    Recipe(
      id: 'tuna-salad-egg',
      name: 'Tuna Salad with Egg',
      kcal: 247,
      minutes: 10,
      priceK: 21,
      image: Assets.foodTunaBowl,
      categories: ['Salad', 'Low Calories'],
    ),
    Recipe(
      id: 'salmon-couscous',
      name: 'Salmon Couscous Salad',
      kcal: 464,
      minutes: 10,
      priceK: 30,
      image: Assets.foodTunaBowl,
      categories: ['Salad'],
    ),
    // Detail di Figma (NUT-08)
    Recipe(
      id: 'ahi-tuna-poke',
      name: 'Ahi Tuna Poke Bowl',
      kcal: 682,
      minutes: 20,
      priceK: 48,
      image: Assets.foodTunaBowl,
      categories: ['Launch', 'Sugar Free'],
    ),
  ];

  static List<Recipe> get freeToTry =>
      all.where((r) => r.categories.contains('Free')).toList();

  static List<Recipe> inCategory(String category, {BudgetRange? budget}) => all
      .where((r) => r.categories.contains(category))
      .where((r) => budget == null || budget.contains(r.priceK))
      .toList();
}
