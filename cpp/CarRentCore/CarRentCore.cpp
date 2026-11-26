
#include <algorithm>
#include <cmath>
#include <numeric>
#include <vector>

using namespace std;

// Модель одной аренды
struct Rental {
    int start;
    int duration;
};

// Параметры линейной регрессии
struct Model {
    double a = 0.0;
    double b = 0.0;
    double weekday[7]{};
};

// Прогноз количества новых аренд
double predict(const Model& m, int day) {
    int wd = day % 7;
    return max(0.0, m.a + m.b * day + m.weekday[wd]);
}

// Обучение модели на исторических данных
Model trainModel(const vector<Rental>& history, int days) {
    Model m;

    if (days <= 0) return m;

    vector<double> y(days, 0.0);

    for (const auto& r : history) {
        if (r.start >= 0 && r.start < days)
            y[r.start]++;
    }

    double mt = (days - 1) / 2.0;
    double my = accumulate(y.begin(), y.end(), 0.0) / days;

    double num = 0.0;
    double den = 0.0;

    for (int t = 0; t < days; ++t) {
        num += (t - mt) * (y[t] - my);
        den += (t - mt) * (t - mt);
    }

    m.b = den == 0.0 ? 0.0 : num / den;
    m.a = my - m.b * mt;

    double sums[7]{};
    int counts[7]{};

    for (int t = 0; t < days; ++t) {
        int wd = t % 7;
        sums[wd] += y[t] - (m.a + m.b * t);
        counts[wd]++;
    }

    double meanCorrection = 0.0;

    for (int d = 0; d < 7; ++d) {
        m.weekday[d] =
            counts[d] ? sums[d] / counts[d] : 0.0;
        meanCorrection += m.weekday[d];
    }

    meanCorrection /= 7.0;

    for (double& c : m.weekday)
        c -= meanCorrection;

    return m;
}

// Вероятность того, что аренда продлится дольше elapsed дней
double survivalProbability(
    const vector<Rental>& history,
    int elapsed
) {
    int count = 0;
    int active = 0;

    for (const auto& r : history) {
        if (r.duration > 0) {
            count++;

            if (r.duration > elapsed)
                active++;
        }
    }

    if (count == 0)
        return elapsed == 0 ? 1.0 : 0.0;

    return static_cast<double>(active) / count;
}

// Историческая занятость автопарка
int historicalOccupancy(
    const vector<Rental>& history,
    int day
) {
    int occupied = 0;

    for (const auto& r : history) {
        if (r.start <= day &&
            r.start + r.duration > day) {
            occupied++;
        }
    }

    return occupied;
}

// Экспортируемая функция для Flutter
extern "C" __declspec(dllexport)
int __cdecl calculateForecast(
    const int* starts,
    const int* durations,
    int rentalCount,
    int historyDays,
    int horizon,
    int fleetSize,
    double* outNewRequests,
    double* outNeededCars,
    double* outOccupied,
    double* outFree,
    double* outShortage,
    double* outMae
) {
    if (starts == nullptr ||
        durations == nullptr ||
        outNewRequests == nullptr ||
        outNeededCars == nullptr ||
        outOccupied == nullptr ||
        outFree == nullptr ||
        outShortage == nullptr ||
        outMae == nullptr ||
        rentalCount < 0 ||
        historyDays < 1 ||
        horizon < 1 ||
        fleetSize < 0) {
        return -1;
    }

    vector<Rental> history;

    for (int i = 0; i < rentalCount; ++i) {
        if (starts[i] < 0 ||
            starts[i] >= historyDays ||
            durations[i] <= 0) {
            return -2;
        }

        history.push_back({
            starts[i],
            durations[i]
            });
    }

    Model model = trainModel(history, historyDays);

    // Оценка точности на последних семи днях
    *outMae = 0.0;

    if (historyDays > 7) {
        Model testModel =
            trainModel(history, historyDays - 7);

        double error = 0.0;

        for (int day = historyDays - 7;
            day < historyDays; ++day) {

            int actual = 0;

            for (const auto& r : history) {
                if (r.start == day)
                    actual++;
            }

            error += abs(actual - predict(testModel, day));
        }

        *outMae = error / 7.0;
    }

    // Прогноз на заданное количество дней
    for (int i = 0; i < horizon; ++i) {
        int day = historyDays + i;

        double newRequests = predict(model, day);

        double neededCars =
            historicalOccupancy(history, day);

        // Учитываем продолжительность новых аренд
        for (int startDay = historyDays;
            startDay <= day; ++startDay) {

            double requests = predict(model, startDay);
            int elapsed = day - startDay;

            neededCars += requests *
                survivalProbability(history, elapsed);
        }

        double occupied = min(
            static_cast<double>(fleetSize),
            neededCars
        );

        double freeCars = max(
            0.0,
            fleetSize - occupied
        );

        double shortage = max(
            0.0,
            neededCars - fleetSize
        );

        outNewRequests[i] = newRequests;
        outNeededCars[i] = neededCars;
        outOccupied[i] = occupied;
        outFree[i] = freeCars;
        outShortage[i] = shortage;
    }

    return 0;
}
