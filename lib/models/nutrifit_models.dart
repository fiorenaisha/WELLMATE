// Model bahan makanan untuk halaman detail NutriFit
class IngredientItem {
  final String amount;
  final String name;

  const IngredientItem({required this.amount, required this.name});
}

// Model menu makanan sehat di NutriFit
class FoodMenu {
  final String id;
  final String title;
  final String category; // Breakfast, Launch, Dinner, Salad, dll
  final String description;
  final int calories;
  final int prepMinutes;
  final int priceK; // Contoh: 25 berarti 25K
  final String imageUrl;
  final List<IngredientItem> ingredients;

  const FoodMenu({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.calories,
    required this.prepMinutes,
    required this.priceK,
    required this.imageUrl,
    required this.ingredients,
  });
}

// Data dummy menu makanan sesuai desain UI/UX NutriFit
class NutriFitData {
  static const List<IngredientItem> defaultIngredients = [
    IngredientItem(amount: '250 g', name: 'Basmati rice'),
    IngredientItem(amount: '1/2 tsp', name: 'Ginger, grated'),
    IngredientItem(amount: '1 1/2 tbsp', name: 'Soy sauce'),
    IngredientItem(amount: '1/2 tbsp', name: 'Sesame oil'),
    IngredientItem(amount: '1/2 tbsp', name: 'Rice Vinegar'),
  ];

  static const List<FoodMenu> menus = [
    FoodMenu(
      id: 'quinoa_bowl',
      title: 'Roasted Quinoa Power Bowl',
      category: 'Featured',
      description: 'High fiber, low glycemic index prep for muscle recovery.',
      calories: 420,
      prepMinutes: 25,
      priceK: 25,
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'ahi_tuna',
      title: 'Ahi Tuna Poke Bowl',
      category: 'Featured',
      description: 'High protein fresh tuna bowl for post-workout recovery.',
      calories: 682,
      prepMinutes: 20,
      priceK: 30,
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    // Breakfast
    FoodMenu(
      id: 'coconut_french_toast',
      title: 'Toasted Coconut French Toast',
      category: 'Breakfast',
      description: 'Healthy protein french toast topped with fresh berries.',
      calories: 380,
      prepMinutes: 20,
      priceK: 25,
      imageUrl:
          'https://images.unsplash.com/photo-1484723091739-30a097e8f929?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'banana_oatmeal',
      title: 'Banana Oatmeal & Egg Whites',
      category: 'Breakfast',
      description: 'Warm oatmeal packed with banana slices and egg whites.',
      calories: 380,
      prepMinutes: 10,
      priceK: 30,
      imageUrl:
          'https://images.unsplash.com/photo-1517673132405-a56a62b18caf?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'protein_pasta_breakfast',
      title: 'Protein Pasta Salad',
      category: 'Breakfast',
      description: 'Light breakfast bowl with high protein chickpeas.',
      calories: 380,
      prepMinutes: 15,
      priceK: 15,
      imageUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    // Launch (sesuai teks di desain UI)
    FoodMenu(
      id: 'pesto_chicken',
      title: 'Easy Pesto Chicken',
      category: 'Launch',
      description: 'Meal prep grilled chicken with brown rice and pesto.',
      calories: 523,
      prepMinutes: 15,
      priceK: 25,
      imageUrl:
          'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'creamy_beef_bowl',
      title: 'Creamy Lean Beef',
      category: 'Launch',
      description: 'Tender lean beef with steamed greens.',
      calories: 227,
      prepMinutes: 20,
      priceK: 28,
      imageUrl:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    // Dinner
    FoodMenu(
      id: 'grilled_red_snapper',
      title: 'grilled red snapper',
      category: 'Dinner',
      description: 'Seared red snapper fillet with lemon herbs.',
      calories: 185,
      prepMinutes: 15,
      priceK: 30,
      imageUrl:
          'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'pesto_shrimp',
      title: 'Pesto Shrimp Bowl',
      category: 'Dinner',
      description: 'Low-carb dinner bowl with grilled shrimp.',
      calories: 330,
      prepMinutes: 15,
      priceK: 27,
      imageUrl:
          'https://images.unsplash.com/photo-1551248429-40975aa4de74?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    // Salad
    FoodMenu(
      id: 'chicken_sweet_potato',
      title: 'Chicken & Sweet Potato',
      category: 'Salad',
      description: 'Fresh greens with roasted sweet potato and chicken.',
      calories: 542,
      prepMinutes: 10,
      priceK: 17,
      imageUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'tuna_salad_egg',
      title: 'Tuna Salad with Egg',
      category: 'Salad',
      description: 'Protein rich tuna salad with boiled eggs on lettuce.',
      calories: 247,
      prepMinutes: 10,
      priceK: 21,
      imageUrl:
          'https://images.unsplash.com/photo-1546793665-c74683f339c1?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
    FoodMenu(
      id: 'salmon_couscous',
      title: 'Salmon Couscous Salad',
      category: 'Salad',
      description: 'Grilled salmon over herbed couscous and veggies.',
      calories: 464,
      prepMinutes: 10,
      priceK: 30,
      imageUrl:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=500&q=80',
      ingredients: defaultIngredients,
    ),
  ];
}
