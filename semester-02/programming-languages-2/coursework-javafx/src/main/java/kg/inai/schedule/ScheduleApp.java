package kg.inai.schedule;

import javafx.application.Application;
import javafx.application.Platform;
import javafx.geometry.Insets;
import javafx.geometry.Pos;
import javafx.scene.Scene;
import javafx.scene.Node;
import javafx.scene.control.*;
import javafx.scene.layout.*;
import javafx.stage.Stage;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.List;
import java.util.Locale;

/** Student Schedule desktop application, using only JavaFX controls and CSS. */
public final class ScheduleApp extends Application {
    private static final Locale RU = Locale.forLanguageTag("ru");
    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("d MMMM", RU);
    private static final DateTimeFormatter DAY = DateTimeFormatter.ofPattern("EEEE, d MMMM", RU);
    private final ScheduleService service = new ScheduleService();
    private Stage stage;
    private LocalDate selected;
    private LocalDate weekStart;
    private HBox weekDays;
    private VBox lessonList;
    private Label weekTitle;
    private Label dayTitle;
    private Label dayCount;
    private Label weekCount;

    @Override
    public void start(Stage stage) {
        this.stage = stage;
        stage.setTitle("Student Schedule");
        stage.setMinWidth(850);
        stage.setMinHeight(600);
        showLogin();
        stage.show();
        if (getParameters() != null && getParameters().getRaw().contains("--smoke-test")) {
            Platform.runLater(this::runSmokeTest);
        }
    }

    private void showLogin() {
        VBox branding = new VBox(17);
        branding.getStyleClass().add("login-brand");
        branding.setPadding(new Insets(58, 40, 48, 46));
        branding.setAlignment(Pos.CENTER_LEFT);
        branding.setPrefWidth(400);
        Label mark = label("S", "brand-mark");
        Label headline = label("Твоя учебная\nнеделя.", "brand-headline");
        Label intro = label("Занятия, аудитории и преподаватели —\nв одном месте.", "brand-description");
        Region spacer = new Region();
        VBox.setVgrow(spacer, Priority.ALWAYS);
        branding.getChildren().addAll(mark, label("STUDENT SCHEDULE", "brand-eyebrow"),
                headline, intro, spacer, label("УЧЕБНЫЙ ПРОЕКТ  /  JAVA FX", "brand-caption"));

        Label title = label("Войти в аккаунт", "heading");
        Label subtitle = label("Используй email и пароль студента.", "muted");
        TextField email = new TextField();
        email.setId("email");
        email.setPromptText("student1@example.test");
        PasswordField password = new PasswordField();
        password.setId("password");
        password.setPromptText("Пароль");
        Label error = label("", "error");
        error.setId("login-error");
        error.setWrapText(true);
        Button login = button("Войти", "primary-button");
        login.setId("sign-in");
        login.setDefaultButton(true);
        login.setMaxWidth(Double.MAX_VALUE);
        login.setOnAction(event -> {
            if (service.login(email.getText(), password.getText()).isEmpty()) {
                error.setText("Неверный email или пароль. Попробуй ещё раз.");
                password.clear();
                password.requestFocus();
            } else {
                showSchedule();
            }
        });
        VBox form = new VBox(12, title, subtitle, label("EMAIL", "field-label"), email,
                label("ПАРОЛЬ", "field-label"), password, error, login);
        form.setMaxWidth(380);
        VBox demo = new VBox(5, label("ДЕМО-РЕЖИМ", "field-label"),
                label("student1@example.test  /  student123", "demo-text"),
                label("student2@example.test  /  student456", "demo-text"));
        demo.getStyleClass().add("demo-card");
        demo.setMaxWidth(380);
        VBox right = new VBox(25, form, demo);
        right.setAlignment(Pos.CENTER);
        right.setPadding(new Insets(35));
        HBox.setHgrow(right, Priority.ALWAYS);
        HBox root = new HBox(branding, right);
        loadScene(root);
    }

    private void showSchedule() {
        Student student = service.currentStudent().orElseThrow();
        selected = LocalDate.now();
        weekStart = ScheduleService.weekStart(selected);

        VBox sidebar = new VBox(14);
        sidebar.getStyleClass().add("sidebar");
        sidebar.setPadding(new Insets(26, 20, 22, 20));
        sidebar.setPrefWidth(220);
        Label mark = label("S", "brand-mark");
        Label brand = label("Student Schedule", "sidebar-brand");
        Label section = label("УЧЕБНЫЙ КАБИНЕТ", "sidebar-section");
        Label nav = label("Расписание", "nav-active");
        nav.setMaxWidth(Double.MAX_VALUE);
        Region space = new Region();
        VBox.setVgrow(space, Priority.ALWAYS);
        Label profileName = label(student.name(), "profile-name");
        profileName.setId("profile-name");
        profileName.setWrapText(true);
        Label group = label(student.group(), "profile-group");
        Button logout = button("Выйти из аккаунта", "logout-button");
        logout.setId("sign-out");
        logout.setMaxWidth(Double.MAX_VALUE);
        logout.setOnAction(event -> { service.logout(); showLogin(); });
        sidebar.getChildren().addAll(mark, brand, section, nav, space, profileName, group, logout);

        Label pageTitle = label("Расписание занятий", "heading");
        Label pageSubtitle = label("Твоя группа · " + student.group(), "muted");
        VBox mainHeader = new VBox(4, pageTitle, pageSubtitle);
        Button today = button("Сегодня", "outline-button");
        today.setOnAction(event -> selectDate(LocalDate.now()));
        Region headerSpacer = new Region();
        HBox.setHgrow(headerSpacer, Priority.ALWAYS);
        HBox header = new HBox(12, mainHeader, headerSpacer, today);
        header.setAlignment(Pos.CENTER_LEFT);

        weekTitle = label("", "week-title");
        weekTitle.setId("week-title");
        Button previous = button("‹", "icon-button");
        Button next = button("›", "icon-button");
        previous.setId("previous-week");
        next.setId("next-week");
        previous.setOnAction(event -> selectDate(selected.minusWeeks(1)));
        next.setOnAction(event -> selectDate(selected.plusWeeks(1)));
        Region weekSpacer = new Region();
        HBox.setHgrow(weekSpacer, Priority.ALWAYS);
        HBox weekHeader = new HBox(8, weekTitle, weekSpacer, previous, next);
        weekHeader.setAlignment(Pos.CENTER_LEFT);
        weekDays = new HBox(7);
        VBox weekCard = new VBox(15, weekHeader, weekDays);
        weekCard.getStyleClass().add("panel");

        dayTitle = label("", "day-title");
        dayTitle.setId("day-title");
        dayCount = label("", "muted");
        weekCount = label("", "stat");
        Region daySpacer = new Region();
        HBox.setHgrow(daySpacer, Priority.ALWAYS);
        HBox dayHeader = new HBox(10, new VBox(4, dayTitle, dayCount), daySpacer, weekCount);
        dayHeader.setAlignment(Pos.CENTER_LEFT);
        lessonList = new VBox(10);
        ScrollPane scroll = new ScrollPane(lessonList);
        scroll.setId("lesson-list");
        scroll.setFitToWidth(true);
        scroll.setHbarPolicy(ScrollPane.ScrollBarPolicy.NEVER);
        scroll.getStyleClass().add("lesson-scroll");
        VBox.setVgrow(scroll, Priority.ALWAYS);
        VBox schedule = new VBox(17, header, weekCard, dayHeader, scroll,
                label("Демонстрационные данные · не официальное расписание INAI", "footnote"));
        schedule.getStyleClass().add("dashboard");
        schedule.setPadding(new Insets(28, 30, 19, 30));
        HBox.setHgrow(schedule, Priority.ALWAYS);

        HBox root = new HBox(sidebar, schedule);
        loadScene(root);
        updateWeek();
    }

    private void selectDate(LocalDate date) {
        selected = date;
        weekStart = ScheduleService.weekStart(date);
        updateWeek();
    }

    private void updateWeek() {
        weekTitle.setText(weekStart.format(DATE) + " — " + weekStart.plusDays(6).format(DATE)
                + ", " + weekStart.plusDays(6).getYear());
        weekDays.getChildren().clear();
        for (int i = 0; i < 7; i++) {
            LocalDate date = weekStart.plusDays(i);
            String shortDay = date.getDayOfWeek().getDisplayName(TextStyle.SHORT, RU);
            VBox content = new VBox(4, label(shortDay.toUpperCase(RU), "calendar-day"),
                    label(Integer.toString(date.getDayOfMonth()), "calendar-date"),
                    label(Integer.toString(service.lessonsOn(date).size()) + " зан.", "calendar-count"));
            content.setAlignment(Pos.CENTER);
            Button tile = new Button();
            tile.setId("calendar-day-" + i);
            tile.setGraphic(content);
            tile.setMaxWidth(Double.MAX_VALUE);
            tile.setMinWidth(0);
            tile.getStyleClass().add("day-tile");
            if (date.equals(selected)) tile.getStyleClass().add("day-selected");
            else if (date.equals(LocalDate.now())) tile.getStyleClass().add("day-today");
            tile.setOnAction(event -> selectDate(date));
            HBox.setHgrow(tile, Priority.ALWAYS);
            weekDays.getChildren().add(tile);
        }
        List<Lesson> lessons = service.lessonsOn(selected);
        String day = selected.format(DAY);
        dayTitle.setText(day.substring(0, 1).toUpperCase(RU) + day.substring(1));
        dayCount.setText("Занятий в этот день: " + lessons.size());
        weekCount.setText("Неделя: " + service.lessonsInWeek(weekStart).size() + " занятий");
        lessonList.getChildren().clear();
        if (lessons.isEmpty()) {
            VBox empty = new VBox(8, label("Свободный день", "empty-title"),
                    label("На этот день занятий не запланировано.", "muted"));
            empty.setAlignment(Pos.CENTER);
            empty.getStyleClass().add("empty-card");
            lessonList.getChildren().add(empty);
        } else {
            for (Lesson lesson : lessons) lessonList.getChildren().add(lessonCard(lesson));
        }
    }

    private Node lessonCard(Lesson lesson) {
        VBox times = new VBox(4, label(lesson.start().toString(), "lesson-start"),
                label(lesson.end().toString(), "muted"));
        times.setMinWidth(74);
        VBox detail = new VBox(6, label(lesson.title(), "lesson-title"),
                label(lesson.teacher() + "  ·  Аудитория " + lesson.room(), "muted"));
        HBox.setHgrow(detail, Priority.ALWAYS);
        Label type = label(lesson.type(), "lesson-type");
        HBox card = new HBox(15, times, detail, type);
        card.setAlignment(Pos.CENTER_LEFT);
        card.getStyleClass().add("lesson-card");
        return card;
    }

    private void loadScene(Region root) {
        double width = stage.getScene() == null ? 1000 : stage.getScene().getWidth();
        double height = stage.getScene() == null ? 670 : stage.getScene().getHeight();
        Scene scene = new Scene(root, Math.max(width, 850), Math.max(height, 600));
        scene.getStylesheets().add(ScheduleApp.class.getResource("style.css").toExternalForm());
        stage.setScene(scene);
    }

    private static Label label(String value, String style) {
        Label label = new Label(value);
        label.getStyleClass().add(style);
        return label;
    }

    private static Button button(String value, String style) {
        Button button = new Button(value);
        button.getStyleClass().add(style);
        return button;
    }

    /** Optional real JavaFX interaction smoke test, with a display (or Xvfb). */
    private void runSmokeTest() {
        try {
            TextField email = (TextField) stage.getScene().lookup("#email");
            PasswordField password = (PasswordField) stage.getScene().lookup("#password");
            Button login = (Button) stage.getScene().lookup("#sign-in");
            email.setText("student1@example.test");
            password.setText("wrong");
            login.fire();
            if (((Label) stage.getScene().lookup("#login-error")).getText().isBlank()) {
                throw new AssertionError("Invalid password was accepted");
            }
            password.setText("student123");
            login.fire();
            if (stage.getScene().lookup("#profile-name") == null) throw new AssertionError("Login did not open schedule");
            String initialWeek = weekTitle.getText();
            ((Button) stage.getScene().lookup("#next-week")).fire();
            if (weekTitle.getText().equals(initialWeek)) throw new AssertionError("Week navigation failed");
            ((Button) stage.getScene().lookup("#calendar-day-0")).fire();
            if (lessonList.getChildren().size() != 2) throw new AssertionError("Monday lessons missing");
            ((Button) stage.getScene().lookup("#sign-out")).fire();
            if (service.currentStudent().isPresent() || stage.getScene().lookup("#email") == null) {
                throw new AssertionError("Logout failed");
            }
            System.out.println("JavaFX smoke test passed: invalid login, login, week/day navigation, logout");
            Platform.exit();
        } catch (Throwable error) {
            error.printStackTrace();
            System.exit(1);
        }
    }

    public static void main(String[] args) {
        launch(args);
    }
}
