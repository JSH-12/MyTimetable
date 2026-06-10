//
//  DateManager.swift
//  MyTimetable
//
//  Created by Jang on 6/9/26.
//
import Foundation

enum DateManager {
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()

    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        return formatter
    }()

    static func dateText(_ date: Date) -> String {
        return dateFormatter.string(from: date)
    }

    static func timeText(_ date: Date) -> String {
        return timeFormatter.string(from: date)
    }

    static func fullDateText(_ date: Date) -> String {
        return fullDateFormatter.string(from: date)
    }

    static func minutesFromMidnight(_ date: Date) -> Int {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0

        return hour * 60 + minute
    }

    static func isValidTimeRange(startTime: Date, endTime: Date) -> Bool {
        let startMinutes = minutesFromMidnight(startTime)
        let endMinutes = minutesFromMidnight(endTime)

        return startMinutes < endMinutes
    }

    static func isOverlapping(
        startTime: Date,
        endTime: Date,
        existingStartTime: Date,
        existingEndTime: Date
    ) -> Bool {
        let newStart = minutesFromMidnight(startTime)
        let newEnd = minutesFromMidnight(endTime)

        let existingStart = minutesFromMidnight(existingStartTime)
        let existingEnd = minutesFromMidnight(existingEndTime)

        return newStart < existingEnd && newEnd > existingStart
    }
}
