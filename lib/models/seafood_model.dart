import '../constants/api_constant.dart';

class MealItem {
  final String idMeal;
  final String strMeal;
  final String strCategory;
  final String strArea;
  final String strMealThumb;
  final String strInstructions;
  final String bahanUtama;

  MealItem({
    required this.idMeal,
    required this.strMeal,
    required this.strCategory,
    required this.strArea,
    required this.strMealThumb,
    required this.strInstructions,
    required this.bahanUtama,
  });

  factory MealItem.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];
    for (int i = 1; i <= 6; i++) {
      final item = json['strIngredient$i'];
      if (item != null && item.toString().trim().isNotEmpty) {
        ingredients.add(item.toString().trim());
      }
    }

    final rawThumb = json['strMealThumb']?.toString() ?? '';
    final proxiedThumb = rawThumb.isEmpty
        ? ''
        : (rawThumb.contains('/meal-image')
            ? rawThumb
            : '${ApiConstant.mealImageProxyEndpoint}?url=${Uri.encodeComponent(rawThumb)}');

    return MealItem(
      idMeal: json['idMeal']?.toString() ?? '',
      strMeal: json['strMeal'] ?? 'Tanpa Nama',
      strCategory: json['strCategory'] ?? 'Seafood',
      strArea: json['strArea'] ?? '-',
      strMealThumb: proxiedThumb,
      strInstructions: json['strInstructions'] ?? '',
      bahanUtama: ingredients.join(', '),
    );
  }
}

class RestaurantModel {
  final int id;
  final int userId;
  final String namaTempat;
  final String kategori;
  final String? alamat;

  RestaurantModel({
    required this.id,
    required this.userId,
    required this.namaTempat,
    required this.kategori,
    this.alamat,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      namaTempat: json['nama_tempat'] ?? '',
      kategori: json['kategori'] ?? '',
      alamat: json['alamat'],
    );
  }
}

class SeafoodPlannerModel {
  final int id;
  final int userId;
  final int restaurantId;
  final String namaMenu;
  final String? foto;
  final String bahanUtama;
  final String? caraMemasak;
  final String? catatan;
  final RestaurantModel? restaurant;

  SeafoodPlannerModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.namaMenu,
    this.foto,
    required this.bahanUtama,
    this.caraMemasak,
    this.catatan,
    this.restaurant,
  });

  factory SeafoodPlannerModel.fromJson(Map<String, dynamic> json) {
    return SeafoodPlannerModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      namaMenu: json['nama_menu'] ?? '',
      foto: json['foto'],
      bahanUtama: json['bahan_utama'] ?? '',
      caraMemasak: json['cara_memasak'],
      catatan: json['catatan'],
      restaurant: json['restaurant'] != null
          ? RestaurantModel.fromJson(json['restaurant'])
          : null,
    );
  }
}