//
//  Models.swift
//  MyTimetable
//
//  Created by Jang on 6/9/26.
//

import Foundation

enum Weekday: Int, CaseIterable, Codable {
    case monday = 0
    case tuesday
    case wednesday
    case thursday
    case friday

    var title: String {
        switch self {
        case .monday:
            return "월"
        case .tuesday:
            return "화"
        case .wednesday:
            return "수"
        case .thursday:
            return "목"
        case .friday:
            return "금"
        }
    }

    var fullTitle: String {
        switch self {
        case .monday:
            return "월요일"
        case .tuesday:
            return "화요일"
        case .wednesday:
            return "수요일"
        case .thursday:
            return "목요일"
        case .friday:
            return "금요일"
        }
    }

    static func today() -> Weekday {
        let calendarWeekday = Calendar.current.component(.weekday, from: Date())

        switch calendarWeekday {
        case 2:
            return .monday
        case 3:
            return .tuesday
        case 4:
            return .wednesday
        case 5:
            return .thursday
        case 6:
            return .friday
        default:
            return .monday
        }
    }
}

struct ClassSchedule: Codable, Equatable {
    let id: UUID
    var className: String
    var professorName: String
    var classroom: String
    var dayOfWeek: Weekday
    var startTime: Date
    var endTime: Date

    init(
        id: UUID = UUID(),
        className: String,
        professorName: String,
        classroom: String,
        dayOfWeek: Weekday,
        startTime: Date,
        endTime: Date
    ) {
        self.id = id
        self.className = className
        self.professorName = professorName
        self.classroom = classroom
        self.dayOfWeek = dayOfWeek
        self.startTime = startTime
        self.endTime = endTime
    }
}

struct Assignment: Codable, Equatable {
    let id: UUID
    var title: String
    var subjectName: String
    var dueDate: Date
    var memo: String
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subjectName: String,
        dueDate: Date,
        memo: String,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.subjectName = subjectName
        self.dueDate = dueDate
        self.memo = memo
        self.isCompleted = isCompleted
    }
}
