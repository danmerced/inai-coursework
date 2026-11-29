package kg.inai.schedule;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ScheduleServiceTest {
    private static final LocalDate MONDAY = LocalDate.of(2026, 11, 23);
    private static ScheduleService service;

    @BeforeEach
    void resetSession() {
        if (service == null) service = new ScheduleService();
        service.logout();
    }

    @Test void validLogin() {
        Student student = service.login(" STUDENT1@example.test ", "student123").orElseThrow();
        assertEquals("AIN-DEMO-1", student.group());
        assertEquals(student, service.currentStudent().orElseThrow());
    }

    @Test void rejectsBadPasswordAndUnknownEmail() {
        assertTrue(service.login("student1@example.test", "wrong").isEmpty());
        assertTrue(service.login("unknown@example.test", "student123").isEmpty());
        assertTrue(service.login("", "").isEmpty());
        assertTrue(service.login(null, null).isEmpty());
        assertTrue(service.currentStudent().isEmpty());
    }

    @Test void preventsReadingScheduleWithoutSession() {
        assertThrows(IllegalStateException.class, () -> service.lessonsOn(MONDAY));
        assertThrows(IllegalStateException.class, () -> service.lessonsInWeek(MONDAY));
    }

    @Test void returnsPersonalScheduleInTimeOrder() {
        service.login("student1@example.test", "student123").orElseThrow();
        List<Lesson> result = service.lessonsOn(MONDAY);
        assertEquals(2, result.size());
        assertEquals(LocalTime.of(9, 0), result.get(0).start());
        assertEquals(LocalTime.of(10, 40), result.get(1).start());
        assertTrue(result.stream().allMatch(lesson -> lesson.group().equals("AIN-DEMO-1")));
        assertEquals(8, service.lessonsInWeek(MONDAY).size());
    }

    @Test void differentAccountHasDifferentGroupSchedule() {
        service.login("student2@example.test", "student456").orElseThrow();
        assertEquals(1, service.lessonsOn(MONDAY).size());
        assertEquals("AIN-DEMO-2", service.lessonsOn(MONDAY).get(0).group());
        assertEquals(5, service.lessonsInWeek(MONDAY).size());
    }

    @Test void weekendIsEmptyAndWeeklyScheduleRepeats() {
        service.login("student1@example.test", "student123").orElseThrow();
        assertTrue(service.lessonsOn(MONDAY.plusDays(5)).isEmpty());
        assertTrue(service.lessonsOn(MONDAY.plusDays(6)).isEmpty());
        assertEquals(service.lessonsOn(MONDAY), service.lessonsOn(MONDAY.plusWeeks(1)));
    }

    @Test void logoutAndFailedLoginClearSession() {
        service.login("student1@example.test", "student123").orElseThrow();
        service.logout();
        assertThrows(IllegalStateException.class, () -> service.lessonsOn(MONDAY));
        service.login("student2@example.test", "student456").orElseThrow();
        service.login("student2@example.test", "wrong");
        assertTrue(service.currentStudent().isEmpty());
    }

    @Test void findsMondayAcrossMonthBoundary() {
        assertEquals(MONDAY, ScheduleService.weekStart(MONDAY.plusDays(6)));
        assertEquals(LocalDate.of(2026, 11, 30), ScheduleService.weekStart(LocalDate.of(2026, 12, 1)));
    }

    @Test void validatesLessonTime() {
        assertThrows(IllegalArgumentException.class, () -> new Lesson("A", DayOfWeek.MONDAY,
                LocalTime.NOON, LocalTime.MIDNIGHT, "Test", "Demo", "1", "Practice"));
    }
}
