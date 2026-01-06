import 'package:dio/dio.dart';
import 'package:food_app/model/food.dart';

class FoodService {
  final String url = 'https://dummyjson.com';
  final Dio _dio = Dio();

  Future<List<String>> getTags() async {
    var response = await _dio.get('$url/recipes/tags');
    if (response.statusCode == 200){
      return List<String>.from(response.data);
    }
    return [];
  }

  Future<List<Food>> getAllRecipes({int limit = 30}) async {
    var response = await _dio.get('$url/recipes?limit=$limit');
    if (response.statusCode == 200){
      List<dynamic> recipesJson = response.data['recipes'];
      return recipesJson.map((json) => Food.fromJson(json)).toList();
    }
    return [];
  }

  Future<List<Food>> getRecipesByTag(String tag) async {
    var response = await _dio.get('$url/recipes/tag/$tag');
    if (response.statusCode == 200){
      List<dynamic> recipesJson = response.data['recipes'];
      return recipesJson.map((json) => Food.fromJson(json)).toList();
    }
    return [];
  }

  Future<Food?> getRecipesById(int id) async {
    var response = await _dio.get('$url/recipes/$id');
    if (response.statusCode == 200){
      return Food.fromJson(response.data);
    }
    return null;
  }

  Future<List<Food>> searchRecipes(String query) async {
    var response = await _dio.get('$url/recipes/search?q=$query');
    if (response.statusCode == 200){
      List<dynamic> recipesJson = response.data['recipes'];
      return recipesJson.map((json) => Food.fromJson(json)).toList();
    }
    return [];
  }
  
}