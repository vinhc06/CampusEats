//
//  Services.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation

enum Loadable<T> {
    case idle
    case loading
    case loaded(T)
    case failed(String)
}
//API call
struct WeatherService {
    func fetchCurrent(lat: Double, lon: Double) async throws -> WeatherSnapshot {
        var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        //uses open meteo which is a free weather api
        comps.queryItems = [
            .init(name: "latitude", value: "\(lat)"),
            .init(name: "longitude", value: "\(lon)"),
            .init(name: "current_weather", value: "true"),
            .init(name: "temperature_unit", value: "fahrenheit"),
            .init(name: "wind_speed_unit", value: "mph")
        ]

        let url = comps.url!
        let (data, resp) = try await URLSession.shared.data(from: url)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        guard let cw = decoded.current_weather else { throw URLError(.cannotParseResponse) }
        return WeatherSnapshot(
            temperatureF: cw.temperature,
            windMph: cw.windspeed,
            code: cw.weathercode,
            timeISO: cw.time
            //returns extracted api data to be displayed
        )
    }
}
