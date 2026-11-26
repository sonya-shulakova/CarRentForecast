import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef CalculateForecastNative = Int32 Function(
  Pointer<Int32>,
  Pointer<Int32>,
  Int32,
  Int32,
  Int32,
  Int32,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
);

typedef CalculateForecastDart = int Function(
  Pointer<Int32>,
  Pointer<Int32>,
  int,
  int,
  int,
  int,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
  Pointer<Double>,
);

class ForecastResult {
  final List<double> newRequests;
  final List<double> neededCars;
  final List<double> occupied;
  final List<double> freeCars;
  final List<double> shortage;
  final double mae;

  ForecastResult({
    required this.newRequests,
    required this.neededCars,
    required this.occupied,
    required this.freeCars,
    required this.shortage,
    required this.mae,
  });
}

class ForecastService {
  late final DynamicLibrary _library;
  late final CalculateForecastDart _calculate;

  ForecastService() {
    if (!Platform.isWindows) {
      throw UnsupportedError(
        'Прогнозирование доступно только в Windows.',
      );
    }

    _library = DynamicLibrary.open('CarRentCore.dll');

    _calculate = _library.lookupFunction<
        CalculateForecastNative,
        CalculateForecastDart
    >('calculateForecast');
  }

  ForecastResult calculateForecast({
    required List<int> starts,
    required List<int> durations,
    required int historyDays,
    required int horizon,
    required int fleetSize,
  }) {
    if (starts.length != durations.length) {
      throw ArgumentError(
        'Количество дат и длительностей аренды не совпадает.',
      );
    }

    if (historyDays <= 0 || horizon <= 0 || fleetSize <= 0) {
      throw ArgumentError('Некорректные параметры прогноза.');
    }

    final rentalCount = starts.length;

    final nativeStarts = calloc<Int32>(
      rentalCount == 0 ? 1 : rentalCount,
    );

    final nativeDurations = calloc<Int32>(
      rentalCount == 0 ? 1 : rentalCount,
    );

    final newRequests = calloc<Double>(horizon);
    final neededCars = calloc<Double>(horizon);
    final occupied = calloc<Double>(horizon);
    final freeCars = calloc<Double>(horizon);
    final shortage = calloc<Double>(horizon);
    final mae = calloc<Double>();

    try {
      for (int i = 0; i < rentalCount; i++) {
        nativeStarts[i] = starts[i];
        nativeDurations[i] = durations[i];
      }

      final status = _calculate(
        nativeStarts,
        nativeDurations,
        rentalCount,
        historyDays,
        horizon,
        fleetSize,
        newRequests,
        neededCars,
        occupied,
        freeCars,
        shortage,
        mae,
      );

      if (status != 0) {
        throw Exception('Ошибка C++: код $status');
      }

      return ForecastResult(
        newRequests: List.generate(
          horizon,
          (i) => newRequests[i],
        ),
        neededCars: List.generate(
          horizon,
          (i) => neededCars[i],
        ),
        occupied: List.generate(
          horizon,
          (i) => occupied[i],
        ),
        freeCars: List.generate(
          horizon,
          (i) => freeCars[i],
        ),
        shortage: List.generate(
          horizon,
          (i) => shortage[i],
        ),
        mae: mae.value,
      );
    } finally {
      calloc.free(nativeStarts);
      calloc.free(nativeDurations);
      calloc.free(newRequests);
      calloc.free(neededCars);
      calloc.free(occupied);
      calloc.free(freeCars);
      calloc.free(shortage);
      calloc.free(mae);
    }
  }
}