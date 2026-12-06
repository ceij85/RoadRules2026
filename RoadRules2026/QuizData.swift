//
//  QuizData.swift
//  RoadRules2026
//
//  Created by Charles E Ingram Jr on 9/16/26.
//

import Foundation

var questions: [Question] {
    IllinoisQuestionGenerator.generatePracticeTest(count: 15)
}
