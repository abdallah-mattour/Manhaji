package com.springboot.manhaji.config;

import com.springboot.manhaji.entity.Admin;
import com.springboot.manhaji.entity.Attempt;
import com.springboot.manhaji.entity.Lesson;
import com.springboot.manhaji.entity.Parent;
import com.springboot.manhaji.entity.Progress;
import com.springboot.manhaji.entity.Question;
import com.springboot.manhaji.entity.Quiz;
import com.springboot.manhaji.entity.School;
import com.springboot.manhaji.entity.Student;
import com.springboot.manhaji.entity.StudentResponse;
import com.springboot.manhaji.entity.Subject;
import com.springboot.manhaji.entity.Teacher;
import com.springboot.manhaji.entity.TeacherAssignment;
import com.springboot.manhaji.entity.User;
import com.springboot.manhaji.entity.enums.AttemptStatus;
import com.springboot.manhaji.entity.enums.CompletionStatus;
import com.springboot.manhaji.entity.enums.Role;
import com.springboot.manhaji.repository.AdminRepository;
import com.springboot.manhaji.repository.AttemptRepository;
import com.springboot.manhaji.repository.LessonRepository;
import com.springboot.manhaji.repository.ParentRepository;
import com.springboot.manhaji.repository.ProgressRepository;
import com.springboot.manhaji.repository.QuestionRepository;
import com.springboot.manhaji.repository.QuizRepository;
import com.springboot.manhaji.repository.SchoolRepository;
import com.springboot.manhaji.repository.StudentRepository;
import com.springboot.manhaji.repository.StudentResponseRepository;
import com.springboot.manhaji.repository.SubjectRepository;
import com.springboot.manhaji.repository.TeacherAssignmentRepository;
import com.springboot.manhaji.repository.TeacherRepository;
import com.springboot.manhaji.repository.UserRepository;
import com.springboot.manhaji.service.SkillMasteryService;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * Creates the optional demo accounts, families and learning history used for
 * local development. {@link DataSeeder} runs it after the curriculum import.
 */
@Component
@RequiredArgsConstructor
@Slf4j
class DemoDataSeeder {

    private final SubjectRepository subjectRepository;
    private final LessonRepository lessonRepository;
    private final QuestionRepository questionRepository;
    private final QuizRepository quizRepository;
    private final AttemptRepository attemptRepository;
    private final StudentResponseRepository studentResponseRepository;
    private final UserRepository userRepository;
    private final StudentRepository studentRepository;
    private final TeacherRepository teacherRepository;
    private final AdminRepository adminRepository;
    private final ParentRepository parentRepository;
    private final SchoolRepository schoolRepository;
    private final TeacherAssignmentRepository teacherAssignmentRepository;
    private final ProgressRepository progressRepository;
    private final PasswordEncoder passwordEncoder;
    private final QuizConfigProperties quizConfig;
    private final SkillMasteryService skillMasteryService;
    private final FallbackCurriculumSeeder fallbackCurriculumSeeder;

    /**
     * Runs only when {@code MANHAJI_DEMO_SEED=true}. Passwords come from
     * environment variables and are never logged. The defaults are for local
     * development only.
     */
    void seed() {
        if (!"true".equalsIgnoreCase(System.getenv("MANHAJI_DEMO_SEED"))) {
            log.info("Demo seeding disabled (set MANHAJI_DEMO_SEED=true to enable for local dev only).");
            return;
        }

        String teacherPw = System.getenv().getOrDefault("MANHAJI_DEMO_TEACHER_PASSWORD", "teacher123");
        String adminPw = System.getenv().getOrDefault("MANHAJI_DEMO_ADMIN_PASSWORD", "admin123");
        String parentPw = System.getenv().getOrDefault("MANHAJI_DEMO_PARENT_PASSWORD", "parent123");
        String studentPw = System.getenv().getOrDefault("MANHAJI_DEMO_STUDENT_PASSWORD", "student123");

        userRepository.findByEmail("teacher@manhaji.edu")
                .ifPresent(ignored -> log.info(
                        "Legacy demo teacher teacher@manhaji.edu exists; assigning it to Arabic Grade 1"));

        // Admin account
        if (userRepository.findByEmail("admin@manhaji.edu").isEmpty()) {
            Admin admin = new Admin();
            admin.setFullName("مشرف النظام");
            admin.setEmail("admin@manhaji.edu");
            admin.setPasswordHash(passwordEncoder.encode(adminPw));
            admin.setRole(Role.ADMIN);
            admin.setIsActive(true);
            admin.setPermissions("ALL");
            adminRepository.save(admin);
            log.info("Created demo admin account: admin@manhaji.edu (password not logged)");
        }

        // Coherent demo roster (students, families, progress, derived points) is
        // built together in seedSubjectScopedDemoData so every number is backed by
        // real completed work — no "points but zero lessons" filler students.
        seedSubjectScopedDemoData(teacherPw, parentPw, studentPw);
    }

    private void seedSubjectScopedDemoData(String teacherPw, String parentPw, String studentPw) {
        Map<String, Subject> subjects = ensureGradeOneDemoSubjects();
        School school = ensureDemoSchool();

        Map<String, Teacher> teachers = ensureSubjectTeachers(subjects, school, teacherPw);
        ensureTeacherAssignments(teachers, subjects, school);

        seedCoherentRoster(school, parentPw, studentPw);
        seedGradeChampions(school, parentPw, studentPw);
    }

    private Map<String, Subject> ensureGradeOneDemoSubjects() {
        Map<String, Subject> subjects = new LinkedHashMap<>();
        subjects.put("arabic", fallbackCurriculumSeeder.ensureSubjectWithLessons(
                List.of("اللغة العربية", "Arabic"),
                1,
                fallbackCurriculumSeeder::createArabicLessons));
        subjects.put("islamic", fallbackCurriculumSeeder.ensureSubjectWithLessons(
                List.of("التربية الإسلامية", "Islamic Education", "Islamic"),
                1,
                fallbackCurriculumSeeder::createIslamicLessons));
        subjects.put("math", fallbackCurriculumSeeder.ensureSubjectWithLessons(
                List.of("الرياضيات", "Math", "Mathematics"),
                1,
                fallbackCurriculumSeeder::createMathLessons));
        subjects.put("english", fallbackCurriculumSeeder.ensureSubjectWithLessons(
                List.of("اللغة الإنجليزية", "English"),
                1,
                fallbackCurriculumSeeder::createEnglishLessons));
        return subjects;
    }

    private School ensureDemoSchool() {
        List<School> existing = schoolRepository.findByName("مدرسة منهاجي النموذجية");
        if (!existing.isEmpty()) {
            return existing.get(0);
        }

        School school = new School();
        school.setName("مدرسة منهاجي النموذجية");
        school.setAddress("فلسطين - بيئة عرض محلية");
        log.info("Created local demo school: {}", school.getName());
        return schoolRepository.save(school);
    }

    private Parent ensureDemoParent(String parentPw) {
        return userRepository.findByEmail("parent@manhaji.edu")
                .map(User::getId)
                .flatMap(parentRepository::findById)
                .orElseGet(() -> {
                    Parent parent = new Parent();
                    parent.setFullName("ولي أمر طلاب العرض");
                    parent.setEmail("parent@manhaji.edu");
                    parent.setPasswordHash(passwordEncoder.encode(parentPw));
                    parent.setIsActive(true);
                    log.info("Created demo parent account: parent@manhaji.edu (password not logged)");
                    return parentRepository.save(parent);
                });
    }

    private Map<String, Teacher> ensureSubjectTeachers(
            Map<String, Subject> subjects,
            School school,
            String teacherPw) {
        Map<String, Teacher> teachers = new LinkedHashMap<>();

        Teacher arabicTeacher = findTeacherByEmail("teacher@manhaji.edu");
        if (arabicTeacher == null) {
            arabicTeacher = ensureDemoTeacher(
                    "teacher.arabic@manhaji.local",
                    "أ. سلمى معلمة اللغة العربية",
                    "اللغة العربية",
                    school,
                    teacherPw);
        } else {
            configureDemoTeacher(arabicTeacher, "اللغة العربية", 1, school);
            log.info("Reused legacy demo teacher teacher@manhaji.edu for Arabic Grade 1 assignment");
        }
        teachers.put("arabic", arabicTeacher);

        teachers.put("islamic", ensureDemoTeacher(
                "teacher.islamic@manhaji.local",
                "أ. مريم معلمة التربية الإسلامية",
                "التربية الإسلامية",
                school,
                teacherPw));
        teachers.put("math", ensureDemoTeacher(
                "teacher.math@manhaji.local",
                "أ. خالد معلم الرياضيات",
                "الرياضيات",
                school,
                teacherPw));
        teachers.put("english", ensureDemoTeacher(
                "teacher.english@manhaji.local",
                "أ. ليلى معلمة اللغة الإنجليزية",
                "اللغة الإنجليزية",
                school,
                teacherPw));

        return teachers;
    }

    private Teacher ensureDemoTeacher(
            String email,
            String fullName,
            String department,
            School school,
            String teacherPw) {
        Teacher existing = findTeacherByEmail(email);
        if (existing != null) {
            return configureDemoTeacher(existing, department, 1, school);
        }

        Teacher teacher = new Teacher();
        teacher.setFullName(fullName);
        teacher.setEmail(email);
        teacher.setPasswordHash(passwordEncoder.encode(teacherPw));
        teacher.setIsActive(true);
        teacher.setDepartment(department);
        teacher.setAssignedGrade(1);
        teacher.setSchool(school);
        teacher = teacherRepository.save(teacher);
        log.info("Created subject demo teacher account: {} (password not logged)", email);
        return teacher;
    }

    private Teacher findTeacherByEmail(String email) {
        return userRepository.findByEmail(email)
                .map(User::getId)
                .flatMap(teacherRepository::findById)
                .orElse(null);
    }

    private Teacher configureDemoTeacher(
            Teacher teacher,
            String department,
            Integer assignedGrade,
            School school) {
        teacher.setIsActive(true);
        teacher.setDepartment(department);
        teacher.setAssignedGrade(assignedGrade);
        teacher.setSchool(school);
        return teacherRepository.save(teacher);
    }

    private void ensureTeacherAssignments(
            Map<String, Teacher> teachers,
            Map<String, Subject> subjects,
            School school) {
        for (Map.Entry<String, Teacher> entry : teachers.entrySet()) {
            Subject subject = subjects.get(entry.getKey());
            if (subject == null) continue;
            ensureTeacherAssignment(entry.getValue(), subject, school);
        }
    }

    private void ensureTeacherAssignment(Teacher teacher, Subject subject, School school) {
        TeacherAssignment assignment = teacherAssignmentRepository
                .findByTeacherIdAndSubjectId(teacher.getId(), subject.getId())
                .orElseGet(() -> {
                    TeacherAssignment created = new TeacherAssignment();
                    created.setTeacher(teacher);
                    created.setSubject(subject);
                    return created;
                });
        assignment.setGradeLevel(subject.getGradeLevel());
        assignment.setSchool(school);
        assignment.setIsActive(true);
        teacherAssignmentRepository.save(assignment);
    }

    // ── Coherent demo roster (grades 1-4) ───────────────────────────────────
    private static final List<String> DEMO_STUDENT_NAMES = List.of(
            "ليان أحمد", "آدم محمد", "جنى خالد", "يوسف سمير", "تالا محمود",
            "عمر ناصر", "سارة علي", "كريم حسن", "ريم ياسر", "مريم فادي",
            "زيد رامي", "نور إبراهيم", "لينا وسام", "حمزة طارق", "سلمى عماد",
            "معاذ أنس", "دانية غسان", "أنس وليد", "هبة مازن", "بلال صابر",
            "لمى فراس", "قيس نبيل", "رند سامي", "تميم عادل", "جودي هاني",
            "ملك رائد", "غيث أيمن", "شهد مؤيد", "بيان جهاد", "همام صهيب",
            "رهف عمار", "مهند لؤي", "براء منير", "لجين ثائر", "سما نزار",
            "خالد وسيم");
    private static final List<String> DEMO_STUDENT_AVATARS = List.of(
            "owl", "fox", "penguin", "koala", "panda", "butterfly", "unicorn",
            "bee", "dolphin", "hamster", "cat", "rabbit");

    // Per-grade "champion" accounts that have finished ~80% of the whole grade.
    private static final List<String> CHAMPION_NAMES = List.of(
            "ريماس المتفوقة", "تيم الخطيب", "سيلين ناصر", "زين العابدين");

    /**
     * Build ONE internally-consistent demo roster across grades 1-4. Every
     * student's {@code totalPoints} is DERIVED from the quizzes they actually
     * completed ({@code correctAnswers × pointsPerCorrect}, mirroring
     * QuizService), so the leaderboard, student dashboard and progress screens
     * always agree — no "points but zero lessons" students. Children are grouped
     * into small families (3 per parent); the first family reuses the canonical
     * {@code parent@manhaji.edu} login. Idempotent per email.
     */
    private void seedCoherentRoster(School school, String parentPw, String studentPw) {
        final int studentsPerGrade = 9;
        LocalDateTime now = LocalDateTime.now();
        int nameIdx = 0;
        int total = 0;

        for (int grade = 1; grade <= 4; grade++) {
            List<Subject> subjects = subjectRepository.findByGradeLevel(grade);
            if (subjects.isEmpty()) {
                log.warn("Demo roster: no subjects for grade {} — skipping", grade);
                continue;
            }

            Parent family = null;
            for (int n = 1; n <= studentsPerGrade; n++) {
                if ((n - 1) % 3 == 0) {
                    family = (grade == 1 && n == 1)
                            ? ensureDemoParent(parentPw)
                            : ensureFamilyParent(grade, ((n - 1) / 3) + 1, parentPw);
                }

                String email = String.format("demo.g%d.s%d@manhaji.edu", grade, n);
                String fullName = DEMO_STUDENT_NAMES.get(nameIdx % DEMO_STUDENT_NAMES.size());
                String avatar = DEMO_STUDENT_AVATARS.get(nameIdx % DEMO_STUDENT_AVATARS.size());
                nameIdx++;

                Student student = userRepository.findByEmail(email)
                        .map(User::getId)
                        .flatMap(studentRepository::findById)
                        .orElseGet(Student::new);
                student.setFullName(fullName);
                student.setEmail(email);
                student.setPasswordHash(passwordEncoder.encode(studentPw));
                student.setRole(Role.STUDENT);
                student.setIsActive(true);
                student.setGradeLevel(grade);
                student.setAvatarId(avatar);
                student.setSchool(school);
                student.setParent(family);
                student = studentRepository.save(student);

                // Ability tapers down the roster so the leaderboard has a natural
                // spread: rank 1 completes more lessons at higher mastery.
                double topMastery = 96.0 - (n - 1) * 5.0;
                int lessonsPerSubject = n <= 3 ? 5 : (n <= 6 ? 4 : 3);
                int earned = seedStudentWork(student, subjects, topMastery, lessonsPerSubject, now);

                student.setTotalPoints(earned);
                student.setCurrentStreak(Math.max(1, 8 - (n - 1)));
                student.setLastLoginAt(now.minusDays((n - 1) % 5));
                studentRepository.save(student);
                // Derive per-sub-skill BKT mastery from the work just seeded, so
                // the "My Skills" radar and adaptive "Challenge Me" have real
                // signal for demo accounts (their attempts bypass completeAttempt).
                skillMasteryService.rebuildForStudent(student.getId());
                total++;
            }
        }
        log.info("Seeded coherent demo roster: {} students across grades 1-4 "
                + "(points derived from completed work)", total);
    }

    /**
     * One "champion" student per grade (1-4) who has finished ~80% of EVERY
     * lesson in the grade at high mastery — a near-complete-curriculum demo
     * account. Points are derived from that work like everyone else, so the
     * dashboards/leaderboard stay consistent. Idempotent per email.
     */
    private void seedGradeChampions(School school, String parentPw, String studentPw) {
        LocalDateTime now = LocalDateTime.now();
        Parent parent = ensureDemoParent(parentPw);

        for (int grade = 1; grade <= 4; grade++) {
            List<Subject> subjects = subjectRepository.findByGradeLevel(grade);
            if (subjects.isEmpty()) {
                continue;
            }

            String email = String.format("demo.g%d.top@manhaji.edu", grade);
            Student student = userRepository.findByEmail(email)
                    .map(User::getId)
                    .flatMap(studentRepository::findById)
                    .orElseGet(Student::new);
            student.setFullName(CHAMPION_NAMES.get(grade - 1));
            student.setEmail(email);
            student.setPasswordHash(passwordEncoder.encode(studentPw));
            student.setRole(Role.STUDENT);
            student.setIsActive(true);
            student.setGradeLevel(grade);
            student.setAvatarId("unicorn");
            student.setSchool(school);
            student.setParent(parent);
            student = studentRepository.save(student);

            int earned = seedNearCompleteWork(student, subjects, 0.80, now);
            student.setTotalPoints(earned);
            student.setCurrentStreak(21);
            student.setLastLoginAt(now);
            studentRepository.save(student);
            skillMasteryService.rebuildForStudent(student.getId());
            log.info("Seeded grade {} champion: {} ({} pts, ~80% of lessons)",
                    grade, email, earned);
        }
    }

    /**
     * Seed Progress + a graded Attempt + per-question StudentResponses for the
     * first {@code fraction} of EVERY lesson in each subject (rounded up), all at
     * high mastery so each reads as MASTERED. Returns total derived points.
     */
    private int seedNearCompleteWork(Student student, List<Subject> subjects,
                                     double fraction, LocalDateTime now) {
        int totalPoints = 0;
        int subjectIndex = 0;
        for (Subject subject : subjects) {
            List<Lesson> lessons = lessonRepository.findBySubjectIdOrderByOrderIndexAsc(subject.getId());
            int limit = (int) Math.ceil(lessons.size() * fraction);
            for (int i = 0; i < limit; i++) {
                Lesson lesson = lessons.get(i);
                // Cycle 96→81, all comfortably above the mastery threshold (80).
                double mastery = Math.max(82.0, Math.min(99.0, 96.0 - (i % 6) * 3.0));
                CompletionStatus status =
                        mastery >= quizConfig.getMasteryThreshold() ? CompletionStatus.MASTERED
                        : CompletionStatus.COMPLETED;

                Progress progress = progressRepository
                        .findByStudentIdAndLessonId(student.getId(), lesson.getId())
                        .orElseGet(() -> {
                            Progress p = new Progress();
                            p.setStudent(student);
                            p.setLesson(lesson);
                            return p;
                        });
                progress.setMasteryLevel(mastery);
                progress.setCompletionStatus(status);
                progress.setLastAccessedAt(now.minusDays((i + subjectIndex) % 7));
                progress.setLastSegmentIndex(2);
                progress.setCompletedAt(now.minusDays((i + subjectIndex) % 10));
                progressRepository.save(progress);

                totalPoints += seedAttemptWithResponses(student, lesson, mastery, now, i, subjectIndex);
            }
            subjectIndex++;
        }
        return totalPoints;
    }

    private Parent ensureFamilyParent(int grade, int familyNo, String parentPw) {
        String email = String.format("parent.g%d.f%d@manhaji.local", grade, familyNo);
        return userRepository.findByEmail(email)
                .map(User::getId)
                .flatMap(parentRepository::findById)
                .orElseGet(() -> {
                    Parent parent = new Parent();
                    parent.setFullName(String.format("ولي أمر (صف %d - أسرة %d)", grade, familyNo));
                    parent.setEmail(email);
                    parent.setPasswordHash(passwordEncoder.encode(parentPw));
                    parent.setIsActive(true);
                    log.info("Created demo family parent: {} (password not logged)", email);
                    return parentRepository.save(parent);
                });
    }

    /**
     * Seed Progress + a graded Attempt + per-question StudentResponses for the
     * first {@code lessonsPerSubject} lessons of each subject, and return the
     * TOTAL points earned. Points and completion both derive from the same work
     * so the dashboards stay consistent. Mastery decays a little across lessons
     * so the last lesson or two read as "in progress".
     */
    private int seedStudentWork(Student student, List<Subject> subjects,
                                double topMastery, int lessonsPerSubject, LocalDateTime now) {
        int totalPoints = 0;
        int subjectIndex = 0;
        for (Subject subject : subjects) {
            List<Lesson> lessons = lessonRepository.findBySubjectIdOrderByOrderIndexAsc(subject.getId());
            int limit = Math.min(lessonsPerSubject, lessons.size());
            for (int i = 0; i < limit; i++) {
                Lesson lesson = lessons.get(i);
                double mastery = Math.max(35.0, Math.min(99.0,
                        topMastery - (i * 6.0) - (subjectIndex * 2.0)));
                CompletionStatus status =
                        mastery >= quizConfig.getMasteryThreshold() ? CompletionStatus.MASTERED
                        : mastery >= quizConfig.getCompletionThreshold() ? CompletionStatus.COMPLETED
                        : CompletionStatus.IN_PROGRESS;

                Progress progress = progressRepository
                        .findByStudentIdAndLessonId(student.getId(), lesson.getId())
                        .orElseGet(() -> {
                            Progress p = new Progress();
                            p.setStudent(student);
                            p.setLesson(lesson);
                            return p;
                        });
                progress.setMasteryLevel(mastery);
                progress.setCompletionStatus(status);
                progress.setLastAccessedAt(now.minusDays((i + subjectIndex) % 7));
                progress.setLastSegmentIndex(Math.min(i, 2));
                progress.setCompletedAt(status == CompletionStatus.IN_PROGRESS ? null
                        : now.minusDays((i + subjectIndex) % 10));
                progressRepository.save(progress);

                totalPoints += seedAttemptWithResponses(student, lesson, mastery, now, i, subjectIndex);
            }
            subjectIndex++;
        }
        return totalPoints;
    }

    /**
     * One GRADED attempt for the lesson's quiz + one StudentResponse per question
     * (correct/incorrect split by mastery so teacher mistake analytics has real
     * data). Returns points earned ({@code correctAnswers × pointsPerCorrect}) —
     * always returns the derived value so totalPoints is stable across re-boots,
     * while the attempt/response rows are only created once per (student, quiz).
     */
    private int seedAttemptWithResponses(Student student, Lesson lesson, double mastery,
                                         LocalDateTime now, int lessonIndex, int subjectIndex) {
        List<Quiz> quizzes = quizRepository.findByLessonId(lesson.getId());
        if (quizzes.isEmpty()) return 0;
        Quiz quiz = quizzes.get(0);

        List<Question> questions = questionRepository.findByLessonId(lesson.getId());
        int questionCount = questions.size();
        int correct = (int) Math.round(mastery / 100.0 * questionCount);

        if (attemptRepository.findByStudentIdAndQuizId(student.getId(), quiz.getId()).isEmpty()) {
            Attempt attempt = new Attempt();
            attempt.setStudent(student);
            attempt.setQuiz(quiz);
            attempt.setStatus(AttemptStatus.GRADED);
            attempt.setScore(mastery);
            attempt.setSubmittedAt(now.minusDays((lessonIndex + subjectIndex) % 8));
            Attempt savedAttempt = attemptRepository.save(attempt);

            for (int q = 0; q < questionCount; q++) {
                StudentResponse response = new StudentResponse();
                response.setAttempt(savedAttempt);
                response.setQuestion(questions.get(q));
                response.setIsCorrect(q < correct);
                studentResponseRepository.save(response);
            }
        }
        return correct * quizConfig.getPointsPerCorrect();
    }
}
