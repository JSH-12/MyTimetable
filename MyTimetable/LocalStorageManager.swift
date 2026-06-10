import Foundation

final class LocalStorageManager {
    static let shared = LocalStorageManager()

    private let classKey = "my_timetable_classes"
    private let assignmentKey = "my_timetable_assignments"

    private init() {}

    func loadClasses() -> [ClassSchedule] {
        guard let data = UserDefaults.standard.data(forKey: classKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([ClassSchedule].self, from: data)
        } catch {
            print("수업 데이터 로드 실패:", error)
            return []
        }
    }

    func saveClasses(_ classes: [ClassSchedule]) {
        do {
            let data = try JSONEncoder().encode(classes)
            UserDefaults.standard.set(data, forKey: classKey)
        } catch {
            print("수업 데이터 저장 실패:", error)
        }
    }

    func addClass(_ classSchedule: ClassSchedule) {
        var classes = loadClasses()
        classes.append(classSchedule)
        saveClasses(classes)
    }

    func updateClass(_ updatedClass: ClassSchedule) {
        var classes = loadClasses()

        if let index = classes.firstIndex(where: { $0.id == updatedClass.id }) {
            classes[index] = updatedClass
        } else {
            classes.append(updatedClass)
        }

        saveClasses(classes)
    }

    func deleteClass(id: UUID) {
        var classes = loadClasses()
        classes.removeAll { $0.id == id }
        saveClasses(classes)
    }

    func classes(for weekday: Weekday) -> [ClassSchedule] {
        return loadClasses()
            .filter { $0.dayOfWeek == weekday }
            .sorted { $0.startTime < $1.startTime }
    }

    func hasClassTimeConflict(
        dayOfWeek: Weekday,
        startTime: Date,
        endTime: Date,
        excludingClassId: UUID? = nil
    ) -> Bool {
        let sameDayClasses = classes(for: dayOfWeek)

        for existingClass in sameDayClasses {
            if let excludedId = excludingClassId,
               existingClass.id == excludedId {
                continue
            }

            let isConflict = DateManager.isOverlapping(
                startTime: startTime,
                endTime: endTime,
                existingStartTime: existingClass.startTime,
                existingEndTime: existingClass.endTime
            )

            if isConflict {
                return true
            }
        }

        return false
    }

    func loadAssignments() -> [Assignment] {
        guard let data = UserDefaults.standard.data(forKey: assignmentKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([Assignment].self, from: data)
        } catch {
            print("과제 데이터 로드 실패:", error)
            return []
        }
    }

    func saveAssignments(_ assignments: [Assignment]) {
        do {
            let data = try JSONEncoder().encode(assignments)
            UserDefaults.standard.set(data, forKey: assignmentKey)
        } catch {
            print("과제 데이터 저장 실패:", error)
        }
    }

    func addAssignment(_ assignment: Assignment) {
        var assignments = loadAssignments()
        assignments.append(assignment)
        saveAssignments(assignments)
    }

    func updateAssignment(_ updatedAssignment: Assignment) {
        var assignments = loadAssignments()

        if let index = assignments.firstIndex(where: { $0.id == updatedAssignment.id }) {
            assignments[index] = updatedAssignment
        } else {
            assignments.append(updatedAssignment)
        }

        saveAssignments(assignments)
    }

    func deleteAssignment(id: UUID) {
        var assignments = loadAssignments()
        assignments.removeAll { $0.id == id }
        saveAssignments(assignments)
    }

    func toggleAssignmentCompleted(id: UUID) {
        var assignments = loadAssignments()

        guard let index = assignments.firstIndex(where: { $0.id == id }) else {
            return
        }

        assignments[index].isCompleted.toggle()
        saveAssignments(assignments)
    }

    func assignments(isCompleted: Bool) -> [Assignment] {
        return loadAssignments()
            .filter { $0.isCompleted == isCompleted }
            .sorted { $0.dueDate < $1.dueDate }
    }

    func nearestIncompleteAssignment() -> Assignment? {
        return assignments(isCompleted: false).first
    }
}
