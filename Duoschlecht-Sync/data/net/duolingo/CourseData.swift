//
//  CourseData.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 27.01.2025.
//
struct TrackingProperties: Decodable {
	let learningLanguage: String
	let activeUnitIndex: Int

	enum CodingKeys: String, CodingKey {
		case learningLanguage = "learning_language"
		case activeUnitIndex = "path_position_active_unit_index"
	}
}

struct PathLevelMetadata: Decodable {
	let skillId: String?
}

struct Level: Decodable {
	let finishedSessions: Int
	let pathLevelMetadata: PathLevelMetadata
}

struct Unit: Decodable {
	let unitIndex: Int
	let levels: [Level]
}

struct Path: Decodable {
	let units: [Unit]
}

struct CourseData: Decodable {
	let trackingProperties: TrackingProperties
	let pathSectioned: [Path]
}

struct CourseDataResponse: Decodable {
	let currentCourse: CourseData
}
