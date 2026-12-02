import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupService();
  runApp(const MyApp());
}

void setupService() {
  GetIt.instance.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: 'https://api.api-ninjas.com/v1/',
      ),
    )
      ..interceptors.addAll([
        TokenInterceptor(),
        LogInterceptor(),
        PrettyDioLogger(),
      ]),
  );
}

class TokenInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    options.headers['X-Api-Key'] = 'aER3efevkNCTz8I8D0CHujAHWczONeBEcdULmbBJ';
    handler.next(options);
  }
}