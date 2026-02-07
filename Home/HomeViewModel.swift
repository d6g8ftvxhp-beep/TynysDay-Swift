//
//  HomeViewModel.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 07.02.2026.
//

import Foundation
import CoreLocation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    @Published var isLoading: Bool = false
    @Published var errorText: String? = nil

    @Published var currentAQI: Int? = nil
    @Published var currentPM25: Double? = nil
    @Published var forecast: [ForecastHour] = []

    private let baseURLString: String = "http://127.0.0.1:8080"
    private var fetchTask: Task<Void, Never>?

    func refresh(using location: CLLocation?) {
        guard let location else { return }
        refresh(lat: location.coordinate.latitude, lon: location.coordinate.longitude)
    }

    func refresh(lat: Double, lon: Double) {
        fetchTask?.cancel()
        fetchTask = Task {
            await fetchForecast72h(lat: lat, lon: lon)
        }
    }

    private func fetchForecast72h(lat: Double, lon: Double) async {
        isLoading = true
        errorText = nil
        defer { isLoading = false }

        do {
            let url = URL(string: baseURLString + "/v1/forecast/72h")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body = ForecastRequest(lat: lat, lon: lon, timezone: TimeZone.current.identifier)
            request.httpBody = try JSONEncoder().encode(body)

            let (data, _) = try await URLSession.shared.data(for: request)

            let decoded = try JSONDecoder().decode(ForecastResponse.self, from: data)

            currentPM25 = decoded.current?.pm25?.value
            currentAQI = decoded.current?.aqiUS?.value
            forecast = decoded.forecast ?? []

        } catch is CancellationError {
            // ignore
        } catch {
            errorText = error.localizedDescription
        }
    }
}

// MARK: - Request

private struct ForecastRequest: Codable {
    let lat: Double
    let lon: Double
    let timezone: String
}

// MARK: - Response root

private struct ForecastResponse: Decodable {
    let current: CurrentBlock?
    let forecast: [ForecastHour]?
}

// MARK: - Value objects (как в твоём JSON)

struct PM25Value: Decodable {
    let value: Double?
    let unit: String?
}

struct AQIUSValue: Decodable {
    let value: Int?
    let category: String?
}

// MARK: - Current

private struct CurrentBlock: Decodable {
    let timestamp: String?
    let pm25: PM25Value?
    let aqiUS: AQIUSValue?

    private enum CodingKeys: String, CodingKey {
        case timestamp
        case pm25
        case aqiUS
    }
}

// MARK: - Forecast hour

struct ForecastHour: Decodable, Identifiable {
    let id: String

    let timestamp: String?
    let pm25: PM25Value?
    let aqiUS: AQIUSValue?

    private enum CodingKeys: String, CodingKey {
        case timestamp
        case pm25
        case aqiUS
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        timestamp = try c.decodeIfPresent(String.self, forKey: .timestamp)
        pm25 = try c.decodeIfPresent(PM25Value.self, forKey: .pm25)
        aqiUS = try c.decodeIfPresent(AQIUSValue.self, forKey: .aqiUS)

        id = timestamp ?? UUID().uuidString
    }
}
