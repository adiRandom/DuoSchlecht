//
//  DuolingoApiClient.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.03.2025.
//

import Networking

private let BASE_URL = "https://www.duolingo.com/2017-06-30/users/"
private let CHANGE_LANGUAGE_SEGMENT = "?fields=courses,currentCourse,fromLanguage,learningLanguage"
private let CURRENT_COURSE_SEGMENT = "?fields=currentCourse"
private let GERMAN_COURSE = "de"
private let LEARNT_LEXEMS_SEGMENT = "/courses/de/en/learned-lexemes?limit=50&sortBy=LEARNED_DATE&startIndex="

public struct DuolingoApiClient {
	private let apiClient: DuoschlechtApiClient
	public init(userId: String, authToken: String) throws {
		let baseUrl =  "\(BASE_URL)\(userId)"
		let authToken = authToken

		guard let apiClient = DuoschlechtApiClient(baseUrl: baseUrl, authToken: authToken) else{
			throw GenericError(message: "Failed init api client")
		}
		
		self.apiClient = apiClient
	}

	private func setCourseToGerman() async throws {
		try await apiClient.patch(endpoint: CHANGE_LANGUAGE_SEGMENT, body: ChangeLangDto(), responseType: EmptyResponse.self)
	}
	
	private func getCourseData() async throws -> CourseData{
		return (try await apiClient.get(endpoint: CURRENT_COURSE_SEGMENT, responseType: CourseDataResponse.self)).currentCourse
	}
	
	private func isUserOnGermanCourse(course: CourseData)->Bool{
		return course.trackingProperties.learningLanguage == GERMAN_COURSE
	}
	
	private func getKnownLexemsPage(req: LexemRequest, startIndex: Int = 0) async throws -> LexemPage{
		return try await apiClient.post(endpoint: "\(LEARNT_LEXEMS_SEGMENT)\(startIndex)", body: req, responseType: LexemPage.self)
	}
	
	public func getKnownWords() async throws -> [LexemDto] {
		var courseData = try await getCourseData()
		if(!isUserOnGermanCourse(course: courseData)){
			try await setCourseToGerman()
			courseData = try await getCourseData()
		}
		
		return try await getKnownWords(course: courseData)
	}
	
	private func getKnownWords(course: CourseData) async throws -> [LexemDto] {
		let knownUnitsCount = course.trackingProperties.activeUnitIndex + 1;
		let knownUnits = course.pathSectioned.flatMap{ (section: Path) -> [Unit] in
			section.units
		}[0..<knownUnitsCount]
		
		let topLevels = knownUnits.flatMap{$0.levels}.filter{$0.pathLevelMetadata.skillId != nil}
		let progressedSkills = topLevels.map{
			ProgressedSkill(finishedLevels: 1, finishedSessions: $0.finishedSessions, skillId: $0.pathLevelMetadata.skillId!)
		}
		let reqBody = LexemRequest(progressedSkills: progressedSkills)
		
		var lastPage = try await getKnownLexemsPage(req: reqBody)
		var lexems = Array(lastPage.learnedLexemes)
		
		while(lastPage.pagination.nextStartIndex != nil){
			lastPage = try await getKnownLexemsPage(req: reqBody, startIndex: lastPage.pagination.nextStartIndex!)
			lexems.append(contentsOf: lastPage.learnedLexemes)
		}
		
		return lexems
	}
	
}
