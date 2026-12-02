import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final service = GetIt.instance;

class CaloriesService {
  final Dio _dio = service<Dio>();

  Future<Response> getCaloriesBurned(String activity, double weight, double duration) async {
    try {
      final response = await _dio.get(
        'caloriesburned',
        queryParameters: {
          'activity': activity,
          'weight': weight,
          'duration': duration,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}