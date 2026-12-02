import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'services/calorues_service.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CaloriesService _service = CaloriesService();

  final _weightController = TextEditingController();
  final _durationController = TextEditingController();

  String _activity = 'running';
  double? _calories;
  bool _loading = false;
  String? _error;

  final activities = {
    'Бег': 'running',
    'Ходьба': 'walking',
    'Велосипед': 'cycling',
    'Плавание': 'swimming',
    'Танцы': 'dancing',
    'Йога': 'yoga',
  };

  Future<void> _calculate() async {
    final weight = double.tryParse(
      _weightController.text.replaceAll(',', '.'),
    );
    final duration = double.tryParse(
      _durationController.text.replaceAll(',', '.'),
    );

    if (weight == null ||
        duration == null ||
        weight <= 0 ||
        duration <= 0) {
      setState(() {
        _error = 'Введите корректные значения';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _calories = null;
    });

    try {
      final response = await _service.getCaloriesBurned(
        _activity,
        weight,
        duration,
      );

      final data = response.data;

      if (data is List && data.isNotEmpty) {
        setState(() {
          _calories = (data[0]['total_calories'] as num).toDouble();
        });
      } else {
        setState(() {
          _error = 'Результат не найден';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка запроса. Проверьте подключение и API-ключ.';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Трекер калорий'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Расчёт расхода калорий',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Выберите активность и введите данные тренировки.',
            ),

            const SizedBox(height: 25),

            const Text('Активность'),

            DropdownButtonFormField<String>(
              initialValue: _activity,
              items: activities.entries.map((activity) {
                return DropdownMenuItem(
                  value: activity.value,
                  child: Text(activity.key),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _activity = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            const Text('Вес (кг)'),

            TextField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                hintText: 'Например, 60',
              ),
            ),

            const SizedBox(height: 20),

            const Text('Время тренировки (минуты)'),

            TextField(
              controller: _durationController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                hintText: 'Например, 30',
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: _loading ? null : _calculate,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Рассчитать'),
            ),

            const SizedBox(height: 25),

            if (_calories != null)
              Text(
                'Результат: ${_calories!.toStringAsFixed(1)} kcal',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}
