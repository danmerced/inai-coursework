package kg.inai.schedule;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.Objects;

/** Recurring weekly lesson for a particular student group. */
public record Lesson(String group, DayOfWeek day, LocalTime start, LocalTime end,
                     String title, String teacher, String room, String type) {
    public Lesson {
        Objects.requireNonNull(group);
        Objects.requireNonNull(day);
        Objects.requireNonNull(start);
        Objects.requireNonNull(end);
        if (!start.isBefore(end)) {
            throw new IllegalArgumentException("Lesson must end after its start");
        }
    }
}
