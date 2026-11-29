package kg.inai.schedule;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.TemporalAdjusters;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Objects;
import java.util.Optional;

/**
 * Local demonstration data and session management.
 * This is an offline application, not the production Student Portal's identity system.
 */
public final class ScheduleService {
    private static final SecureRandom RANDOM = new SecureRandom();
    private final List<Account> accounts;
    private final List<Lesson> lessons;
    private Student currentStudent;

    private record Account(Student student, byte[] salt, byte[] passwordHash) {
        static Account create(Student student, String password) {
            byte[] salt = new byte[16];
            RANDOM.nextBytes(salt);
            return new Account(student, salt, hash(password, salt));
        }

        boolean matches(String password) {
            return MessageDigest.isEqual(passwordHash, hash(password, salt));
        }
    }

    public ScheduleService() {
        accounts = List.of(
                Account.create(new Student("Алексей Иванов", "student1@example.test", "AIN-DEMO-1"), "student123"),
                Account.create(new Student("София Ким", "student2@example.test", "AIN-DEMO-2"), "student456"));
        lessons = List.of(
                lesson("AIN-DEMO-1", DayOfWeek.MONDAY, "09:00", "10:20", "Языки программирования 2", "Преподаватель А", "205", "Лекция"),
                lesson("AIN-DEMO-1", DayOfWeek.MONDAY, "10:40", "12:00", "Алгоритмы и структуры данных", "Преподаватель Б", "304", "Практика"),
                lesson("AIN-DEMO-1", DayOfWeek.TUESDAY, "09:00", "10:20", "Дискретная математика", "Преподаватель В", "207", "Лекция"),
                lesson("AIN-DEMO-1", DayOfWeek.TUESDAY, "12:30", "13:50", "Языки программирования 2", "Преподаватель А", "312", "Лабораторная"),
                lesson("AIN-DEMO-1", DayOfWeek.WEDNESDAY, "10:40", "12:00", "Английский язык", "Преподаватель Г", "101", "Практика"),
                lesson("AIN-DEMO-1", DayOfWeek.THURSDAY, "09:00", "10:20", "Алгоритмы и структуры данных", "Преподаватель Б", "304", "Лекция"),
                lesson("AIN-DEMO-1", DayOfWeek.THURSDAY, "10:40", "12:00", "Линейная алгебра", "Преподаватель В", "207", "Практика"),
                lesson("AIN-DEMO-1", DayOfWeek.FRIDAY, "12:30", "13:50", "Языки программирования 2", "Преподаватель А", "312", "Практика"),
                lesson("AIN-DEMO-2", DayOfWeek.MONDAY, "10:40", "12:00", "Линейная алгебра", "Преподаватель В", "208", "Лекция"),
                lesson("AIN-DEMO-2", DayOfWeek.TUESDAY, "10:40", "12:00", "Веб-программирование", "Преподаватель Д", "310", "Практика"),
                lesson("AIN-DEMO-2", DayOfWeek.WEDNESDAY, "09:00", "10:20", "Языки программирования 2", "Преподаватель А", "312", "Лабораторная"),
                lesson("AIN-DEMO-2", DayOfWeek.THURSDAY, "12:30", "13:50", "Алгоритмы и структуры данных", "Преподаватель Б", "304", "Практика"),
                lesson("AIN-DEMO-2", DayOfWeek.FRIDAY, "10:40", "12:00", "Английский язык", "Преподаватель Г", "101", "Практика"));
    }

    public Optional<Student> login(String email, String password) {
        // A failed attempt always clears any previous session.
        currentStudent = null;
        if (email == null || password == null || email.isBlank() || password.isBlank()) {
            return Optional.empty();
        }
        String normalized = email.strip().toLowerCase(Locale.ROOT);
        for (Account account : accounts) {
            if (account.student.email().equals(normalized) && account.matches(password)) {
                currentStudent = account.student;
                return Optional.of(currentStudent);
            }
        }
        return Optional.empty();
    }

    public Optional<Student> currentStudent() {
        return Optional.ofNullable(currentStudent);
    }

    public void logout() {
        currentStudent = null;
    }

    /** The caller cannot request another group's schedule by supplying an ID. */
    public List<Lesson> lessonsOn(LocalDate date) {
        Objects.requireNonNull(date);
        Student student = requireStudent();
        return lessons.stream()
                .filter(lesson -> lesson.group().equals(student.group())
                        && lesson.day() == date.getDayOfWeek())
                .sorted(Comparator.comparing(Lesson::start))
                .toList();
    }

    public List<Lesson> lessonsInWeek(LocalDate date) {
        Objects.requireNonNull(date);
        Student student = requireStudent();
        return lessons.stream()
                .filter(lesson -> lesson.group().equals(student.group()))
                .sorted(Comparator.comparing(Lesson::day).thenComparing(Lesson::start))
                .toList();
    }

    public static LocalDate weekStart(LocalDate date) {
        return date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }

    private Student requireStudent() {
        if (currentStudent == null) {
            throw new IllegalStateException("Student is not signed in");
        }
        return currentStudent;
    }

    private static Lesson lesson(String group, DayOfWeek day, String start, String end,
                                 String title, String teacher, String room, String type) {
        return new Lesson(group, day, LocalTime.parse(start), LocalTime.parse(end),
                title, teacher, room, type);
    }

    private static byte[] hash(String password, byte[] salt) {
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, 120_000, 256);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException exception) {
            throw new IllegalStateException("Password hashing is unavailable", exception);
        } finally {
            spec.clearPassword();
        }
    }
}
