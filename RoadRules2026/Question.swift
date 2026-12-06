//
//  Question.swift
//  RoadRules2026
//
//  Created by Charles E Ingram Jr on 9/16/26.
//

import Foundation

enum QuestionCategory: String, CaseIterable, Identifiable, Codable {
    case all = "All Topics"
    case roadRules = "Road Rules"
    case speedLimits = "Speed Limits"
    case roadSigns = "Road Signs"
    case parkingAndSharing = "Parking & Sharing"
    case safetyAndPenalties = "Safety & Penalties"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .all: return "sparkles"
        case .roadRules: return "arrow.triangle.turn.up.right.diamond"
        case .speedLimits: return "speedometer"
        case .roadSigns: return "octagon"
        case .parkingAndSharing: return "parkingsign.circle"
        case .safetyAndPenalties: return "shield.checkered"
        }
    }
}

struct Question: Identifiable, Hashable {
    let id: String
    let conceptID: String
    let category: QuestionCategory
    let question: String
    let answers: [String]
    let correctAnswer: String
    let explanation: String

    init(
        id: String = UUID().uuidString,
        conceptID: String = "",
        category: QuestionCategory = .roadRules,
        question: String,
        answers: [String],
        correctAnswer: String,
        explanation: String = ""
    ) {
        self.id = id
        self.conceptID = conceptID.isEmpty ? question : conceptID
        self.category = category
        self.question = question
        self.answers = answers
        self.correctAnswer = correctAnswer
        self.explanation = explanation
    }
}
