import 'package:flutter/material.dart';
import 'forecast_service.dart';

void main() {
  runApp(const CarRentApp());
}

class CarRentApp extends StatelessWidget {
  const CarRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CarRentForecast',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2457A7),
        ),
      ),
      home: const DashboardPage(),
    );
  }
}

// Модель автомобиля
class Car {
  final int id;
  String name;

  Car({required this.id, required this.name});
}

// Модель аренды
class Rental {
  final int id;
  int carId;
  DateTime startDate;
  int duration;

  Rental({
    required this.id,
    required this.carId,
    required this.startDate,
    required this.duration,
  });

  DateTime get endDate => startDate.add(Duration(days: duration));
}

// Главная страница
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;
  int nextCarId = 6;
  int nextRentalId = 6;

  // Параметры и результат прогноза
  int forecastHorizon = 7;
  ForecastResult? forecastResult;
  String? forecastError;
  bool isCalculating = false;

  final List<String> pageTitles = [
    'Главная',
    'Автопарк',
    'Прогноз спроса',
    'История аренд',
    'Настройки',
  ];

  // Демонстрационный автопарк
  final List<Car> cars = [
    Car(id: 1, name: 'Авто 1'),
    Car(id: 2, name: 'Авто 2'),
    Car(id: 3, name: 'Авто 3'),
    Car(id: 4, name: 'Авто 4'),
    Car(id: 5, name: 'Авто 5'),
  ];

  // Демонстрационная история аренд
  final List<Rental> rentals = [
    Rental(
      id: 1,
      carId: 1,
      startDate: DateTime(2026, 10, 25),
      duration: 3,
    ),
    Rental(
      id: 2,
      carId: 2,
      startDate: DateTime(2026, 10, 29),
      duration: 7,
    ),
    Rental(
      id: 3,
      carId: 3,
      startDate: DateTime(2026, 11, 3),
      duration: 3,
    ),
    Rental(
      id: 4,
      carId: 4,
      startDate: DateTime(2026, 10, 27),
      duration: 2,
    ),
    Rental(
      id: 5,
      carId: 5,
      startDate: DateTime(2026, 10, 30),
      duration: 4,
    ),
  ];

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get occupiedCars {
    return cars.where((car) => isCarOccupied(car.id, today)).length;
  }

  int get freeCars => cars.length - occupiedCars;

  bool isCarOccupied(int carId, DateTime date, {int? excludeRentalId}) {
    return rentals.any((rental) {
      if (rental.carId != carId || rental.id == excludeRentalId) {
        return false;
      }

      return !date.isBefore(rental.startDate) &&
          date.isBefore(rental.endDate);
    });
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Car? findCar(int id) {
    for (final car in cars) {
      if (car.id == id) return car;
    }
    return null;
  }

  void selectPage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 235,
            color: const Color(0xFF172B4D),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CarRentForecast',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 45),
                menuItem(Icons.dashboard, 'Главная', 0),
                menuItem(Icons.directions_car, 'Автопарк', 1),
                menuItem(Icons.analytics, 'Прогноз спроса', 2),
                menuItem(Icons.history, 'История аренд', 3),
                menuItem(Icons.settings, 'Настройки', 4),
                const Spacer(),
                const Text(
                  'Система прогнозирования',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pageTitles[selectedIndex],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1D2939),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    getSubtitle(),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Expanded(child: getPageContent()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget menuItem(IconData icon, String title, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selectedIndex == index
            ? const Color(0xFF294C7C)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        dense: true,
        onTap: () => selectPage(index),
      ),
    );
  }

  String getSubtitle() {
    switch (selectedIndex) {
      case 0:
        return 'Обзор состояния автопарка и прогнозируемого спроса';
      case 1:
        return 'Управление отдельными автомобилями';
      case 2:
        return 'Прогнозирование потребности в автомобилях';
      case 3:
        return 'Управление историческими данными об аренде';
      case 4:
        return 'Параметры и информация о системе';
      default:
        return '';
    }
  }

  Widget getPageContent() {
    switch (selectedIndex) {
      case 0:
        return homePage();
      case 1:
        return fleetPage();
      case 2:
        return forecastPage();
      case 3:
        return historyPage();
      case 4:
        return settingsPage();
      default:
        return homePage();
    }
  }

  // ГЛАВНАЯ СТРАНИЦА

  Widget homePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            statCard(
              'Всего автомобилей',
              '${cars.length}',
              Icons.directions_car,
              const Color(0xFF2457A7),
            ),
            const SizedBox(width: 16),
            statCard(
              'Занято сегодня',
              '$occupiedCars',
              Icons.key,
              Colors.orange,
            ),
            const SizedBox(width: 16),
            statCard(
              'Свободно сегодня',
              '$freeCars',
              Icons.check_circle,
              Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          'Состояние автопарка',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: ListView(
            children: cars.map((car) {
              final occupied = isCarOccupied(car.id, today);

              return Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  leading: const Icon(
                    Icons.directions_car,
                    color: Color(0xFF2457A7),
                    size: 30,
                  ),
                  title: Text(car.name),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: occupied
                          ? Colors.orange.withAlpha(25)
                          : Colors.green.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      occupied ? 'Занят' : 'Свободен',
                      style: TextStyle(
                        color: occupied ? Colors.orange : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // АВТОПАРК

  Widget fleetPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            statCard(
              'Всего автомобилей',
              '${cars.length}',
              Icons.directions_car,
              const Color(0xFF2457A7),
            ),
            const SizedBox(width: 16),
            statCard(
              'Свободно сегодня',
              '$freeCars',
              Icons.check_circle,
              Colors.green,
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => showCarDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Добавить автомобиль'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2457A7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'Список автомобилей',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFEDF2F8),
                ),
                columns: const [
                  DataColumn(label: Text('№')),
                  DataColumn(label: Text('Автомобиль')),
                  DataColumn(label: Text('Статус')),
                  DataColumn(label: Text('Действия')),
                ],
                rows: cars.map((car) {
                  final occupied = isCarOccupied(car.id, today);

                  return DataRow(
                    cells: [
                      DataCell(Text('${car.id}')),
                      DataCell(Text(car.name)),
                      DataCell(
                        Text(
                          occupied ? 'Занят' : 'Свободен',
                          style: TextStyle(
                            color: occupied ? Colors.orange : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Изменить название',
                              onPressed: () => showCarDialog(car: car),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFF2457A7),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Удалить автомобиль',
                              onPressed: () => deleteCar(car),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> showCarDialog({Car? car}) async {
    final controller = TextEditingController(text: car?.name ?? '');

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            car == null ? 'Новый автомобиль' : 'Редактирование автомобиля',
          ),
          content: SizedBox(
            width: 380,
            child: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Название автомобиля',
                hintText: 'Например, Авто 1',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                setState(() {
                  if (car == null) {
                    cars.add(Car(id: nextCarId++, name: name));
                  } else {
                    car.name = name;
                  }
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> deleteCar(Car car) async {
    if (rentals.any((rental) => rental.carId == car.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Нельзя удалить автомобиль: с ним связана история аренд.',
          ),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удаление автомобиля'),
          content: Text('Удалить ${car.name} из автопарка?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        cars.removeWhere((item) => item.id == car.id);
      });
    }
  }

  // ИСТОРИЯ АРЕНД

  Widget historyPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Записи об аренде автомобилей',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: cars.isEmpty ? null : () => showRentalDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Добавить аренду'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2457A7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        statCard(
          'Всего записей',
          '${rentals.length}',
          Icons.receipt_long,
          const Color(0xFF2457A7),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: rentals.isEmpty
                ? const Center(
                    child: Text('Записей пока нет. Добавьте первую аренду.'),
                  )
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFEDF2F8),
                        ),
                        columns: const [
                          DataColumn(label: Text('№')),
                          DataColumn(label: Text('Автомобиль')),
                          DataColumn(label: Text('Дата начала')),
                          DataColumn(label: Text('Длительность')),
                          DataColumn(label: Text('Дата окончания')),
                          DataColumn(label: Text('Действия')),
                        ],
                        rows: rentals.map((rental) {
                          final car = findCar(rental.carId);

                          return DataRow(
                            cells: [
                              DataCell(Text('${rental.id}')),
                              DataCell(
                                Text(car?.name ?? 'Автомобиль удалён'),
                              ),
                              DataCell(Text(formatDate(rental.startDate))),
                              DataCell(Text('${rental.duration} дн.')),
                              DataCell(Text(formatDate(rental.endDate))),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Редактировать',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: Color(0xFF2457A7),
                                      ),
                                      onPressed: () =>
                                          showRentalDialog(rental: rental),
                                    ),
                                    IconButton(
                                      tooltip: 'Удалить',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => deleteRental(rental),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> showRentalDialog({Rental? rental}) async {
    final isEditing = rental != null;

    int selectedCarId = rental?.carId ?? cars.first.id;
    DateTime startDate = rental?.startDate ?? today;

    final durationController = TextEditingController(
      text: rental?.duration.toString() ?? '3',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Редактирование аренды' : 'Новая аренда',
              ),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedCarId,
                      decoration: const InputDecoration(
                        labelText: 'Автомобиль',
                        border: OutlineInputBorder(),
                      ),
                      items: cars.map((car) {
                        return DropdownMenuItem(
                          value: car.id,
                          child: Text(car.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCarId = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text('Дата начала аренды'),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );

                        if (pickedDate != null) {
                          setDialogState(() {
                            startDate = pickedDate;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(formatDate(startDate)),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Продолжительность (дней)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final duration = int.tryParse(
                      durationController.text.trim(),
                    );

                    if (duration == null || duration <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Укажите корректную продолжительность аренды.',
                          ),
                        ),
                      );
                      return;
                    }

                    final endDate = startDate.add(
                      Duration(days: duration),
                    );

                    final hasConflict = rentals.any((item) {
                      if (item.carId != selectedCarId ||
                          item.id == rental?.id) {
                        return false;
                      }

                      return startDate.isBefore(item.endDate) &&
                          item.startDate.isBefore(endDate);
                    });

                    if (hasConflict) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Этот автомобиль уже занят в выбранный период.',
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      if (isEditing) {
                        rental!
                          ..carId = selectedCarId
                          ..startDate = startDate
                          ..duration = duration;
                      } else {
                        rentals.add(
                          Rental(
                            id: nextRentalId++,
                            carId: selectedCarId,
                            startDate: startDate,
                            duration: duration,
                          ),
                        );
                      }
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        );
      },
    );

    durationController.dispose();
  }

  Future<void> deleteRental(Rental rental) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удаление аренды'),
          content: const Text(
            'Вы действительно хотите удалить эту запись?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        rentals.remove(rental);
      });
    }
  }

  // ПРОГНОЗ СПРОСА

  Future<void> calculateDemandForecast() async {
    if (cars.isEmpty) {
      setState(() {
        forecastError = 'Сначала добавьте хотя бы один автомобиль в автопарк.';
        forecastResult = null;
      });
      return;
    }

    setState(() {
      isCalculating = true;
      forecastError = null;
    });

    try {
      final lastHistoryDate = today;

      final preliminaryStart = lastHistoryDate.subtract(
        const Duration(days: 41),
      );

      final historyStart = preliminaryStart.subtract(
        Duration(days: (preliminaryStart.weekday - DateTime.monday) % 7),
      );

      final historyDays = lastHistoryDate.difference(historyStart).inDays + 1;

      final historicalRentals = rentals.where((rental) {
        final date = DateTime(
          rental.startDate.year,
          rental.startDate.month,
          rental.startDate.day,
        );

        return !date.isBefore(historyStart) &&
            !date.isAfter(lastHistoryDate);
      }).toList();

      final starts = historicalRentals.map((rental) {
        final date = DateTime(
          rental.startDate.year,
          rental.startDate.month,
          rental.startDate.day,
        );

        return date.difference(historyStart).inDays;
      }).toList();

      final durations = historicalRentals
          .map((rental) => rental.duration)
          .toList();

      final service = ForecastService();

      final result = service.calculateForecast(
        starts: starts,
        durations: durations,
        historyDays: historyDays,
        horizon: forecastHorizon,
        fleetSize: cars.length,
      );

      if (!mounted) return;

      setState(() {
        forecastResult = result;
        forecastError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        forecastResult = null;
        forecastError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isCalculating = false;
        });
      }
    }
  }

  // Пояснение к заголовку таблицы
  Widget tableHeading(String title, String explanation) {
    return Tooltip(
      message: explanation,
      child: SizedBox(
        width: 105,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              explanation,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget forecastPage() {
    final result = forecastResult;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            statCard(
              'Всего автомобилей',
              '${cars.length}',
              Icons.directions_car,
              const Color(0xFF2457A7),
            ),
            const SizedBox(width: 16),
            statCard(
              'Аренд в истории',
              '${rentals.length}',
              Icons.history,
              Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Text(
              'Период прогноза:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 150,
              child: DropdownButtonFormField<int>(
                value: forecastHorizon,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                items: const [7, 14, 30].map((days) {
                  return DropdownMenuItem<int>(
                    value: days,
                    child: Text('$days дней'),
                  );
                }).toList(),
                onChanged: isCalculating
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          forecastHorizon = value;
                          forecastResult = null;
                          forecastError = null;
                        });
                      },
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: isCalculating ? null : calculateDemandForecast,
              icon: isCalculating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.calculate_outlined),
              label: Text(
                isCalculating ? 'Расчёт...' : 'Рассчитать прогноз',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2457A7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (forecastError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withAlpha(70)),
            ),
            child: Text(
              'Не удалось рассчитать прогноз: $forecastError',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        if (result != null) ...[
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.track_changes,
                        color: Colors.orange,
                        size: 27,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        result.mae.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Средняя абсолютная ошибка (MAE)',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Показывает среднее отклонение прогноза от фактического спроса. '
                        'Чем ближе значение к 0, тем точнее прогноз.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              statCard(
                'Свободно сегодня',
                '$freeCars',
                Icons.check_circle,
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Результаты прогноза',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Ожидаемый спрос и загрузка автопарка по дням',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 76,
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 56,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFEDF2F8),
                    ),
                    columns: [
                      DataColumn(
                        label: tableHeading(
                          'Дата',
                          'День прогноза',
                        ),
                      ),
                      DataColumn(
                        label: tableHeading(
                          'Новый спрос',
                          'Ожидаемые новые заявки',
                        ),
                      ),
                      DataColumn(
                        label: tableHeading(
                          'Потребность',
                          'Всего автомобилей требуется',
                        ),
                      ),
                      DataColumn(
                        label: tableHeading(
                          'Занято',
                          'Занятые автомобили',
                        ),
                      ),
                      DataColumn(
                        label: tableHeading(
                          'Свободно',
                          'Доступные автомобили',
                        ),
                      ),
                      DataColumn(
                        label: tableHeading(
                          'Дефицит',
                          'Недостающие автомобили',
                        ),
                      ),
                    ],
                    rows: List.generate(result.newRequests.length, (index) {
                      final date = today.add(Duration(days: index + 1));

                      // Новый спрос округляем вверх.
                      final newRequests = result.newRequests[index].ceil();

                      // Потребность округляем вверх.
                      final needed = result.neededCars[index].ceil();

                      // Занятость не может превышать размер автопарка.
                      final occupied = needed.clamp(0, cars.length);

                      // Свободные автомобили.
                      final free = (cars.length - occupied).clamp(
                        0,
                        cars.length,
                      );

                      // Дефицит автомобилей.
                      final shortage = needed > cars.length
                          ? needed - cars.length
                          : 0;

                      return DataRow(
                        cells: [
                          DataCell(Text(formatDate(date))),
                          DataCell(Text(newRequests.toString())),
                          DataCell(Text(needed.toString())),
                          DataCell(Text(occupied.toString())),
                          DataCell(Text(free.toString())),
                          DataCell(
                            Text(
                              shortage.toString(),
                              style: TextStyle(
                                color: shortage > 0
                                    ? Colors.red
                                    : Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ] else ...[
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 42,
                    color: Color(0xFF2457A7),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Прогноз ещё не рассчитан',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Выберите период и нажмите «Рассчитать прогноз». '
                    'Модель оценит ожидаемый спрос, загрузку автопарка, '
                    'свободные автомобили и возможный дефицит.',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Важно: прогноз рассчитывается для автопарка в целом, '
                    'а не для назначения конкретного автомобиля на будущую аренду.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // НАСТРОЙКИ

  Widget settingsPage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Настройки системы',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          ListTile(
            leading: Icon(Icons.directions_car),
            title: Text('Управление автопарком'),
            subtitle: Text(
              'Добавление, редактирование и удаление автомобилей '
              'доступно в разделе «Автопарк».',
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.storage),
            title: Text('Хранение данных'),
            subtitle: Text(
              'Постоянное хранение данных будет добавлено отдельно.',
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.memory),
            title: Text('Математическая модель'),
            subtitle: Text('C++ и библиотека DLL через Dart FFI.'),
          ),
        ],
      ),
    );
  }

  // ОБЩИЕ КОМПОНЕНТЫ

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 15),
            Text(
              value,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}