//
//  WeatherModels.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation

struct OpenMeteoResponse: Codable {
    let current_weather: CurrentWeather?
}

struct CurrentWeather: Codable {
    let temperature: Double
    let windspeed: Double
    let weathercode: Int
    let time: String
}

struct WeatherSnapshot: Equatable {
    let temperatureF: Double
    let windMph: Double
    let code: Int
    let timeISO: String
}
