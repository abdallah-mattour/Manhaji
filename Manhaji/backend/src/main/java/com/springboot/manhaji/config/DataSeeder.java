package com.springboot.manhaji.config;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.springboot.manhaji.entity.Lesson;
import com.springboot.manhaji.entity.Question;
import com.springboot.manhaji.entity.Quiz;
import com.springboot.manhaji.entity.Subject;
import com.springboot.manhaji.entity.User;
import com.springboot.manhaji.entity.enums.QuestionType;
import com.springboot.manhaji.repository.AttemptRepository;
import com.springboot.manhaji.repository.LessonRepository;
import com.springboot.manhaji.repository.QuestionRepository;
import com.springboot.manhaji.repository.QuizRepository;
import com.springboot.manhaji.repository.StudentRepository;
import com.springboot.manhaji.repository.StudentResponseRepository;
import com.springboot.manhaji.repository.SubjectRepository;
import com.springboot.manhaji.service.SkillMasteryService;
import org.springframework.beans.factory.annotation.Value;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.io.Resource;
import org.springframework.core.io.support.PathMatchingResourcePatternResolver;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Imports the curriculum JSON at startup, keeps existing lessons in step with
 * it, and creates a quiz for every lesson.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DataSeeder implements CommandLineRunner {

    private final SubjectRepository subjectRepository;
    private final LessonRepository lessonRepository;
    private final QuestionRepository questionRepository;
    private final QuizRepository quizRepository;
    private final AttemptRepository attemptRepository;
    private final StudentResponseRepository studentResponseRepository;
    private final ObjectMapper objectMapper;
    private final StudentRepository studentRepository;
    private final JdbcTemplate jdbcTemplate;
    private final SkillMasteryService skillMasteryService;
    private final DemoDataSeeder demoDataSeeder;
    private final FallbackCurriculumSeeder fallbackCurriculumSeeder;

    /**
     * When {@code true}, the seeder wipes all curriculum data (subjects, lessons,
     * questions, quizzes, attempts, responses) before re-importing from JSON.
     * Set in {@code application.yaml} as {@code manhaji.curriculum.reseed: true}
     * for one boot, then flip back to false. <strong>Never enable in production —
     * this destroys student attempts.</strong>
     */
    @Value("${manhaji.curriculum.reseed:false}")
    private boolean curriculumReseed;

    @Override
    public void run(String... args) {
        if (curriculumReseed) {
            wipeCurriculumData();
        }

        // Always try to import/sync from curriculum JSON (skips existing lessons,
        // but backfills new questions into existing lessons — required so
        // newly-added PRONUNCIATION items flow into dev DBs without a wipe).
        boolean imported = importFromCurriculum();

        if (!imported && subjectRepository.count() == 0) {
            log.info("No curriculum JSON files found and database is empty, using hardcoded seed data");
            fallbackCurriculumSeeder.seed();
        }

        // English-purity self-heal (2026-07-04): dev databases seeded before
        // the "remove Arabic from English subject" cleanup still carry (a) the
        // legacy hardcoded "اللغة الإنجليزية" subject whose questions mix Arabic
        // into English stems, and (b) orphaned pre-cleanup rows under the
        // canonical "English" subject. The backfill only ADDS rows, so those
        // never healed on their own. Purge both on every boot (no-op when clean).
        purgeLegacyEnglishData();

        // Book-alignment self-heal (2026-07-04): subjects are being rebuilt
        // to mirror the real Palestinian textbooks (English G1 units, math G1
        // unit order/renames, Arabic story lessons, ...), so lessons/questions
        // that are no longer in the JSON are stale (old unit names, superseded
        // stem wordings — the "same question appears many times" bug). Remove
        // any curriculum row the canonical JSON doesn't contain.
        // NOTE: this makes the JSON the single source of truth for ALL seeded
        // subjects — teacher-authored additions to seeded lessons would be
        // removed too (acceptable for the demo dataset).
        purgeOrphanCurriculumContent();

        // Fairness self-heal (2026-07-04): a few authored ORDERING questions
        // shipped with options already in the correct order — the child could
        // just press "check". Rotate those rows so the puzzle is real.
        healPresolvedOrderingQuestions();

        // Always generate quizzes for lessons that have questions but no quiz,
        // and attach backfilled questions to quizzes that already exist.
        seedQuizzes();

        // Seed demo teacher and admin accounts
        demoDataSeeder.seed();

        // One-time BKT recompute after the 2026-07-13 recalibration. Gated by
        // MANHAJI_BKT_REBUILD=true so it only runs when you ask for it.
        rebuildAllMasteryIfRequested();
    }

    /**
     * Re-derive every student's BKT skill mastery from their persisted response
     * history through the (recalibrated) engine. Gated by
     * {@code MANHAJI_BKT_REBUILD=true} — run once after a BKT parameter change so
     * existing seeded mastery stops showing the old inflated numbers, then unset
     * the flag. {@link SkillMasteryService#rebuildForStudent} is idempotent, so a
     * stray re-run is harmless.
     */
    private void rebuildAllMasteryIfRequested() {
        if (!"true".equalsIgnoreCase(System.getenv("MANHAJI_BKT_REBUILD"))) {
            return;
        }
        var students = studentRepository.findAll();
        int folded = 0;
        for (var s : students) {
            folded += skillMasteryService.rebuildForStudent(s.getId());
        }
        log.warn("MANHAJI_BKT_REBUILD=true — recomputed BKT mastery for {} students ({} responses folded)",
                students.size(), folded);
    }

    /**
     * One-time wipe of curriculum + student response data. Triggered by
     * {@code manhaji.curriculum.reseed=true}. Order matters because
     * {@code student_responses} FK to {@code questions} and we don't rely on
     * DB-level cascade. User accounts are preserved.
     */
    private void wipeCurriculumData() {
        log.warn("manhaji.curriculum.reseed=true — wiping all curriculum data (subjects, lessons, questions, quizzes, attempts, responses)");
        studentResponseRepository.deleteAllInBatch();
        attemptRepository.deleteAllInBatch();
        // Quiz↔Question is a join table; deleting quizzes drops join rows. Delete
        // before questions to avoid FK violations on quiz_questions.
        quizRepository.deleteAllInBatch();
        questionRepository.deleteAllInBatch();
        lessonRepository.deleteAllInBatch();
        subjectRepository.deleteAllInBatch();
        log.warn("Curriculum data wiped. Will re-import from /resources/curriculum/*.json on this boot.");
    }

    // =================== JSON Curriculum Import ===================

    @SuppressWarnings("unchecked")
    private boolean importFromCurriculum() {
        try {
            PathMatchingResourcePatternResolver resolver = new PathMatchingResourcePatternResolver();
            Resource[] resources = resolver.getResources("classpath:curriculum/*.json");

            if (resources.length == 0) {
                return false;
            }

            log.info("Found {} curriculum JSON files to sync", resources.length);
            int newLessons = 0;
            int newQuestions = 0;

            // Diagnostic post-screenshot fix (2026-05-24): the previous version
            // wrapped the entire file-by-file loop in a single try/catch, so
            // any failure on file N silently aborted files N+1..end and the
            // log just said "Failed to import curriculum JSON: …" with no
            // hint of which file. Now each file is wrapped individually so
            // a broken grade 2 file doesn't suppress the grade 2 files after it.
            for (Resource resource : resources) {
                try (InputStream is = resource.getInputStream()) {
                    Map<String, Object> curriculum = objectMapper.readValue(is, new TypeReference<>() {});

                    String subjectName = (String) curriculum.get("subject");
                    String subjectCode = (String) curriculum.get("subjectCode");
                    int gradeLevel = (Integer) curriculum.get("gradeLevel");
                    Integer semester = (Integer) curriculum.getOrDefault("semester", 1);

                    // Create or find subject
                    Subject subject = subjectRepository
                            .findByNameAndGradeLevel(subjectName, gradeLevel)
                            .orElseGet(() -> {
                                Subject s = new Subject();
                                s.setName(subjectName);
                                s.setGradeLevel(gradeLevel);
                                return subjectRepository.save(s);
                            });

                    // Get existing lesson titles for this subject+semester to avoid duplicates
                    List<Lesson> existingLessons = lessonRepository
                            .findBySubjectIdOrderByOrderIndexAsc(subject.getId());
                    java.util.Set<String> existingTitles = existingLessons.stream()
                            .filter(l -> semester.equals(l.getSemesterNumber()))
                            .map(Lesson::getTitle)
                            .collect(java.util.stream.Collectors.toSet());

                    List<Map<String, Object>> lessons = (List<Map<String, Object>>) curriculum.get("lessons");
                    if (lessons == null) continue;

                    // Book-restructure fix (2026-07-05): lessons carry a UNIQUE
                    // (subject, semester, order_index) key. When a subject is
                    // restructured (new lessons inserted mid-sequence, existing
                    // ones reordered — the G1 math/religion rebuilds), surviving
                    // DB rows still hold their OLD index, so inserting a new
                    // lesson at its canonical index used to abort the whole file
                    // with a duplicate-key error, boot after boot. Park all
                    // existing rows of this subject+semester at +1000 first;
                    // every surviving lesson is re-pointed at its canonical
                    // index below (and the in-memory entities are synced so a
                    // later Hibernate flush can't write a stale index back).
                    if (!existingTitles.isEmpty()) {
                        jdbcTemplate.update(
                                "UPDATE lessons SET order_index = order_index + 1000 " +
                                "WHERE subject_id = ? AND semester_number = ? AND order_index < 1000 " +
                                "ORDER BY order_index DESC",
                                subject.getId(), semester);
                        for (Lesson l : existingLessons) {
                            if (semester.equals(l.getSemesterNumber()) && l.getOrderIndex() < 1000) {
                                l.setOrderIndex(l.getOrderIndex() + 1000);
                            }
                        }
                    }

                    // 2026-07-03: the textbook page-scan auto-mapper
                    // (buildLessonImageMap) was REMOVED by product decision —
                    // the scanned book pages rendered too blurry on device.
                    // Lesson images now come ONLY from the JSON "imageUrls"
                    // field (clean bundled illustrations, e.g. assets/openmoji/).

                    int importedFromFile = 0;
                    List<Lesson> importedLessons = new ArrayList<>();
                    for (Map<String, Object> lessonData : lessons) {
                        String title = (String) lessonData.get("title");

                        if (existingTitles.contains(title)) {
                            // Lesson exists — backfill any NEW questions that were
                            // added to the JSON after the initial seed (e.g. the
                            // English PRONUNCIATION additions). Match on type +
                            // questionText so edits to existing questions don't
                            // duplicate-insert. Filter by semester too: a lesson
                            // moved between semesters briefly exists in both.
                            Lesson existing = existingLessons.stream()
                                    .filter(l -> title.equals(l.getTitle())
                                            && semester.equals(l.getSemesterNumber()))
                                    .findFirst().orElse(null);
                            if (existing != null) {
                                newQuestions += backfillLessonQuestions(existing, lessonData);
                                // Un-park: restore this lesson to its canonical
                                // book position from the JSON.
                                if (lessonData.get("orderIndex") instanceof Integer canonicalIdx
                                        && !canonicalIdx.equals(existing.getOrderIndex())) {
                                    existing.setOrderIndex(canonicalIdx);
                                    lessonRepository.save(existing);
                                }
                            }
                            continue;
                        }

                        Lesson lesson = importLesson(subject, lessonData, semester);
                        importedLessons.add(lesson);
                        newLessons++;
                        importedFromFile++;

                        List<Map<String, Object>> questions =
                                (List<Map<String, Object>>) lessonData.get("questions");
                        if (questions != null) {
                            for (Map<String, Object> qData : questions) {
                                importQuestion(lesson, qData);
                                newQuestions++;
                            }
                        }
                    }

                    if (importedFromFile > 0) {
                        log.info("Imported {} new lessons for {} (semester {}) from {}",
                                importedFromFile, subjectName, semester, resource.getFilename());
                    }

                    // Backfill semesterNumber and imageUrls for existing lessons that are missing them
                    backfillLessonMetadata(existingLessons, semester, lessons);
                } catch (Exception perFileEx) {
                    // Don't let one bad file kill the rest. Log loudly with
                    // the filename + exception type so the cause is obvious
                    // (e.g. DataIntegrityViolationException → unique
                    // constraint, JsonMappingException → malformed JSON).
                    log.error("Failed to import curriculum file {} : {} — {}. " +
                            "Other files in this boot are still processed.",
                            resource.getFilename(),
                            perFileEx.getClass().getSimpleName(),
                            perFileEx.getMessage());
                }
            }

            // Post-import diagnostic: dump subject counts per grade so a
            // missing grade is visible at boot time (don't need to wait
            // until a student logs in to find out).
            for (int g = 1; g <= 4; g++) {
                long count = subjectRepository.findByGradeLevel(g).size();
                if (count > 0) {
                    log.info("Curriculum diagnostic: Grade {} has {} subject(s).", g, count);
                }
            }

            if (newLessons > 0) {
                log.info("Curriculum sync complete: {} new lessons, {} new questions", newLessons, newQuestions);
            } else {
                log.info("Curriculum sync: all lessons already present");
            }
            return true;

        } catch (Exception e) {
            log.warn("Failed to import curriculum JSON: {}", e.getMessage());
            return false;
        }
    }

    @SuppressWarnings("unchecked")
    private Lesson importLesson(Subject subject, Map<String, Object> data,
                                 Integer semester) {
        Lesson lesson = new Lesson();
        lesson.setSubject(subject);
        lesson.setTitle((String) data.get("title"));
        lesson.setGradeLevel(subject.getGradeLevel());
        lesson.setOrderIndex((Integer) data.get("orderIndex"));
        lesson.setSemesterNumber(semester != null ? semester : 1);
        lesson.setContent((String) data.get("content"));
        lesson.setObjectives((String) data.get("objectives"));

        // Lesson images come ONLY from the JSON (clean bundled illustrations).
        // The old textbook page-scan auto-mapper is gone — see importCurriculum.
        List<String> imageUrls = (List<String>) data.get("imageUrls");
        if (imageUrls != null && !imageUrls.isEmpty()) {
            try {
                lesson.setImageUrls(objectMapper.writeValueAsString(imageUrls));
            } catch (Exception e) {
                log.warn("Failed to serialize imageUrls for lesson: {}", lesson.getTitle());
            }
        }

        return lessonRepository.save(lesson);
    }

    /**
     * Update existing lessons that may be missing semesterNumber or imageUrls
     * (e.g. from an earlier import before these fields were populated).
     *
     * <p>2026-07-03: also SELF-HEALS the old textbook page scans — any stored
     * imageUrls that point at the removed {@code /uploads/images/**}
     * page-scan convention are replaced with the JSON's imageUrls (or cleared
     * when the JSON has none), so existing dev databases lose the blurry book
     * photos on next boot without needing a destructive reseed.
     */
    @SuppressWarnings("unchecked")
    private void backfillLessonMetadata(List<Lesson> existingLessons, Integer semester,
                                         List<Map<String, Object>> jsonLessons) {
        if (existingLessons == null || existingLessons.isEmpty() || jsonLessons == null) return;
        Map<String, List<String>> jsonImagesByTitle = new java.util.HashMap<>();
        Map<String, Integer> jsonOrderByTitle = new java.util.HashMap<>();
        java.util.Set<String> jsonTitles = new java.util.HashSet<>();
        for (Map<String, Object> ld : jsonLessons) {
            Object t = ld.get("title");
            if (t == null) continue;
            jsonTitles.add(t.toString());
            Object imgs = ld.get("imageUrls");
            if (imgs instanceof List<?> list && !list.isEmpty()) {
                jsonImagesByTitle.put(t.toString(),
                        list.stream().map(Object::toString).toList());
            }
            if (ld.get("orderIndex") instanceof Integer oi) {
                jsonOrderByTitle.put(t.toString(), oi);
            }
        }

        int backfilled = 0;
        for (Lesson lesson : existingLessons) {
            // Skip lessons whose semester is already set to a different value —
            // a shared title (e.g. "مراجعة عامة") may legitimately exist in both files,
            // and we must not overwrite the semester of the other file's row.
            if (lesson.getSemesterNumber() != null
                    && !semester.equals(lesson.getSemesterNumber())) {
                continue;
            }
            if (!jsonTitles.contains(lesson.getTitle())) continue;

            boolean changed = false;
            if (lesson.getSemesterNumber() == null) {
                lesson.setSemesterNumber(semester);
                changed = true;
            }

            // Keep display order in sync with the JSON (e.g. the English
            // alphabet lessons moved behind the book units, 2026-07-04).
            Integer jsonOrder = jsonOrderByTitle.get(lesson.getTitle());
            if (jsonOrder != null && !jsonOrder.equals(lesson.getOrderIndex())) {
                lesson.setOrderIndex(jsonOrder);
                changed = true;
            }

            String stored = lesson.getImageUrls();
            boolean storedEmpty = stored == null || stored.isBlank() || stored.equals("[]");
            // Legacy book scans are recognizable by the auto-mapper's URL shape.
            boolean storedIsBookScan = stored != null && stored.contains("/uploads/images/")
                    && stored.contains("page");
            if (storedEmpty || storedIsBookScan) {
                List<String> imgs = jsonImagesByTitle.get(lesson.getTitle());
                try {
                    String replacement = (imgs == null || imgs.isEmpty())
                            ? (storedIsBookScan ? "[]" : null)
                            : objectMapper.writeValueAsString(imgs);
                    if (replacement != null && !replacement.equals(stored)) {
                        lesson.setImageUrls(replacement);
                        changed = true;
                    }
                } catch (Exception e) {
                    log.warn("Failed to backfill imageUrls for lesson '{}': {}", lesson.getTitle(), e.getMessage());
                }
            }
            if (changed) {
                lessonRepository.save(lesson);
                backfilled++;
            }
        }
        if (backfilled > 0) {
            log.info("Backfilled metadata for {} existing lessons (semester {})", backfilled, semester);
        }
    }

    /**
     * Insert any questions from the JSON that are missing from an already-seeded
     * lesson. Match by (type, questionText) pair — this lets us add new items
     * (like the English PRONUNCIATION additions for the demo) without wiping
     * the DB or duplicating existing rows.
     *
     * @return number of rows inserted
     */
    @SuppressWarnings("unchecked")
    private int backfillLessonQuestions(Lesson lesson, Map<String, Object> lessonData) {
        List<Map<String, Object>> jsonQuestions =
                (List<Map<String, Object>>) lessonData.get("questions");
        if (jsonQuestions == null || jsonQuestions.isEmpty()) return 0;

        List<Question> existing = questionRepository.findByLessonIdOrderByIdAsc(lesson.getId());
        java.util.Set<String> existingKeys = new java.util.HashSet<>();
        for (Question q : existing) {
            existingKeys.add(q.getType().name() + "||" + q.getQuestionText());
        }

        int inserted = 0;
        for (Map<String, Object> qData : jsonQuestions) {
            String type = (String) qData.get("type");
            String text = (String) qData.get("questionText");
            if (type == null || text == null) continue;
            if (existingKeys.contains(type + "||" + text)) continue;

            importQuestion(lesson, qData);
            inserted++;
        }
        if (inserted > 0) {
            log.info("Backfilled {} new questions into existing lesson '{}'",
                    inserted, lesson.getTitle());
        }
        return inserted;
    }

    @SuppressWarnings("unchecked")
    private void importQuestion(Lesson lesson, Map<String, Object> data) {
        Question q = new Question();
        q.setLesson(lesson);
        q.setType(QuestionType.valueOf((String) data.get("type")));
        q.setQuestionText((String) data.get("questionText"));
        q.setCorrectAnswer((String) data.get("correctAnswer"));

        Object options = data.get("options");
        if (options instanceof List) {
            try {
                q.setOptions(objectMapper.writeValueAsString(options));
            } catch (Exception e) {
                log.warn("Failed to serialize options for question: {}", q.getQuestionText());
            }
        }

        Object difficulty = data.get("difficultyLevel");
        if (difficulty instanceof Integer) {
            q.setDifficultyLevel((Integer) difficulty);
        } else {
            q.setDifficultyLevel(1);
        }

        // Optional metadata fields (added 2026-04 per question-authoring-spec.md).
        Object subSkill = data.get("subSkill");
        if (subSkill instanceof String s && !s.isBlank()) {
            q.setSubSkill(s);
        }
        Object imageUrl = data.get("imageUrl");
        if (imageUrl instanceof String s && !s.isBlank()) {
            q.setImageUrl(s);
        }
        Object audioUrl = data.get("audioUrl");
        if (audioUrl instanceof String s && !s.isBlank()) {
            q.setAudioUrl(s);
        }

        // Tier 1 (2026-06): IMAGE_MCQ / LISTEN_CHOOSE parallel images + IMAGE_MATCH pairs.
        // Stored as raw JSON strings on the entity's JSON columns.
        Object optionImages = data.get("optionImages");
        if (optionImages instanceof List<?> list && !list.isEmpty()) {
            try {
                q.setOptionImages(objectMapper.writeValueAsString(list));
            } catch (Exception ignored) {
                // leave null — widget falls back to text options
            }
        }
        Object pairs = data.get("pairs");
        if (pairs instanceof Map<?, ?> map && !map.isEmpty()) {
            try {
                q.setPairsJson(objectMapper.writeValueAsString(map));
            } catch (Exception ignored) {
                // leave null
            }
        }

        questionRepository.save(q);
    }

    // =================== English purity self-heal ===================

    /**
     * Removes English-subject data that must not exist (2026-07-04):
     * <ol>
     *   <li>The legacy hardcoded "اللغة الإنجليزية" subject — a duplicate of the
     *       canonical JSON "English" subject whose hardcoded questions mixed
     *       Arabic into English stems ("How do you say 'مرحباً' in English?").
     *       Deleted wholesale, dependents first.</li>
     *   <li>Any question under a canonical "English" subject whose stem,
     *       options, or answer still contains Arabic script — orphans left in
     *       old dev DBs from before the JSON cleanup (the backfill inserted
     *       the English replacements but never removed the Arabic originals).</li>
     * </ol>
     * Idempotent: a clean database matches nothing and nothing is touched.
     */
    private void purgeLegacyEnglishData() {
        try {
            // ---- (1) legacy duplicate subject, dependents-first ----
            List<Long> subjectIds = queryIds(
                    "SELECT id FROM subjects WHERE name = 'اللغة الإنجليزية'");
            if (!subjectIds.isEmpty()) {
                String sin = joinIds(subjectIds);
                List<Long> lessonIds = queryIds(
                        "SELECT id FROM lessons WHERE subject_id IN (" + sin + ")");
                String lin = joinIds(lessonIds);
                List<Long> quizIds = lessonIds.isEmpty()
                        ? queryIds("SELECT id FROM quizzes WHERE subject_id IN (" + sin + ")")
                        : queryIds("SELECT id FROM quizzes WHERE subject_id IN (" + sin + ")"
                                + " OR lesson_id IN (" + lin + ")");
                if (!quizIds.isEmpty()) {
                    String qin = joinIds(quizIds);
                    List<Long> attemptIds = queryIds(
                            "SELECT id FROM attempts WHERE quiz_id IN (" + qin + ")");
                    if (!attemptIds.isEmpty()) {
                        String ain = joinIds(attemptIds);
                        jdbcTemplate.update("DELETE FROM student_responses WHERE attempt_id IN (" + ain + ")");
                        jdbcTemplate.update("DELETE FROM attempts WHERE id IN (" + ain + ")");
                    }
                    jdbcTemplate.update("DELETE FROM quiz_questions WHERE quiz_id IN (" + qin + ")");
                    jdbcTemplate.update("DELETE FROM quizzes WHERE id IN (" + qin + ")");
                }
                if (!lessonIds.isEmpty()) {
                    List<Long> questionIds = queryIds(
                            "SELECT id FROM questions WHERE lesson_id IN (" + lin + ")");
                    if (!questionIds.isEmpty()) {
                        String qqin = joinIds(questionIds);
                        jdbcTemplate.update("DELETE FROM student_responses WHERE question_id IN (" + qqin + ")");
                        jdbcTemplate.update("DELETE FROM quiz_questions WHERE question_id IN (" + qqin + ")");
                        jdbcTemplate.update("DELETE FROM questions WHERE id IN (" + qqin + ")");
                    }
                    jdbcTemplate.update("DELETE FROM progress WHERE lesson_id IN (" + lin + ")");
                    jdbcTemplate.update("DELETE FROM lessons WHERE id IN (" + lin + ")");
                }
                jdbcTemplate.update("DELETE FROM skill_mastery WHERE subject_id IN (" + sin + ")");
                jdbcTemplate.update("DELETE FROM subjects WHERE id IN (" + sin + ")");
                log.info("Purged legacy duplicate English subject (اللغة الإنجليزية): "
                        + "{} lesson(s), {} quiz(zes)", lessonIds.size(), quizIds.size());
            }

            // ---- (2) Arabic-contaminated rows under canonical English ----
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT q.id, q.question_text, q.options, q.correct_answer "
                    + "FROM questions q "
                    + "JOIN lessons l ON q.lesson_id = l.id "
                    + "JOIN subjects s ON l.subject_id = s.id "
                    + "WHERE s.name = 'English'");
            List<Long> contaminated = new ArrayList<>();
            for (Map<String, Object> row : rows) {
                String blob = String.valueOf(row.get("question_text")) + " "
                        + String.valueOf(row.get("options")) + " "
                        + String.valueOf(row.get("correct_answer"));
                if (containsArabicScript(blob)) {
                    contaminated.add(((Number) row.get("id")).longValue());
                }
            }
            if (!contaminated.isEmpty()) {
                String cin = joinIds(contaminated);
                jdbcTemplate.update("DELETE FROM student_responses WHERE question_id IN (" + cin + ")");
                jdbcTemplate.update("DELETE FROM quiz_questions WHERE question_id IN (" + cin + ")");
                jdbcTemplate.update("DELETE FROM questions WHERE id IN (" + cin + ")");
                log.info("Purged {} Arabic-contaminated question(s) from the English subject", contaminated.size());
            }
        } catch (Exception e) {
            // Never block boot on the sweep — log and continue.
            log.warn("English-purity sweep failed (continuing): {}", e.getMessage());
        }
    }

    /**
     * Deletes seeded-subject lessons and questions that the canonical
     * curriculum JSON no longer contains (see call site for rationale).
     * Lessons match by (subject, gradeLevel, semester, title); questions by
     * (lesson, type, questionText). Dependents are removed first. Subjects
     * that have no JSON files are never touched.
     */
    @SuppressWarnings("unchecked")
    private void purgeOrphanCurriculumContent() {
        try {
            // Canonical content from the classpath JSONs:
            // key "<subject>|<grade>|<semester>|<lessonTitle>" → "TYPE|questionText" set.
            Map<String, java.util.Set<String>> canonical = new java.util.HashMap<>();
            java.util.Set<String> seededSubjects = new java.util.HashSet<>();
            PathMatchingResourcePatternResolver resolver = new PathMatchingResourcePatternResolver();
            for (Resource resource : resolver.getResources("classpath:curriculum/*.json")) {
                try (InputStream in = resource.getInputStream()) {
                    Map<String, Object> curriculum = objectMapper.readValue(in, Map.class);
                    String subjectName = String.valueOf(curriculum.get("subject"));
                    int grade = (Integer) curriculum.get("gradeLevel");
                    int semester = (Integer) curriculum.getOrDefault("semester", 1);
                    seededSubjects.add(subjectName);
                    List<Map<String, Object>> lessons =
                            (List<Map<String, Object>>) curriculum.get("lessons");
                    if (lessons == null) continue;
                    for (Map<String, Object> lessonData : lessons) {
                        String key = subjectName + "|" + grade + "|" + semester
                                + "|" + lessonData.get("title");
                        java.util.Set<String> qKeys = canonical
                                .computeIfAbsent(key, k -> new java.util.HashSet<>());
                        List<Map<String, Object>> questions =
                                (List<Map<String, Object>>) lessonData.get("questions");
                        if (questions == null) continue;
                        for (Map<String, Object> qData : questions) {
                            qKeys.add(qData.get("type") + "|" + qData.get("questionText"));
                        }
                    }
                }
            }
            if (canonical.isEmpty()) return;

            // Walk lessons of seeded subjects in the DB.
            List<Map<String, Object>> lessonRows = jdbcTemplate.queryForList(
                    "SELECT l.id, l.title, l.grade_level, l.semester_number, s.name AS subject_name "
                    + "FROM lessons l JOIN subjects s ON l.subject_id = s.id");
            List<Long> orphanLessonIds = new ArrayList<>();
            List<Long> orphanQuestionIds = new ArrayList<>();
            for (Map<String, Object> row : lessonRows) {
                if (!seededSubjects.contains(String.valueOf(row.get("subject_name")))) {
                    continue; // subject not managed by JSON — never touch
                }
                long lessonId = ((Number) row.get("id")).longValue();
                String key = row.get("subject_name") + "|" + row.get("grade_level")
                        + "|" + row.get("semester_number") + "|" + row.get("title");
                java.util.Set<String> qKeys = canonical.get(key);
                if (qKeys == null) {
                    orphanLessonIds.add(lessonId);
                    continue;
                }
                List<Map<String, Object>> qRows = jdbcTemplate.queryForList(
                        "SELECT id, type, question_text FROM questions WHERE lesson_id = " + lessonId);
                for (Map<String, Object> qRow : qRows) {
                    if (!qKeys.contains(qRow.get("type") + "|" + qRow.get("question_text"))) {
                        orphanQuestionIds.add(((Number) qRow.get("id")).longValue());
                    }
                }
            }

            // Orphan lessons: their questions are orphans too.
            if (!orphanLessonIds.isEmpty()) {
                String lin = joinIds(orphanLessonIds);
                orphanQuestionIds.addAll(queryIds(
                        "SELECT id FROM questions WHERE lesson_id IN (" + lin + ")"));
            }
            if (!orphanQuestionIds.isEmpty()) {
                String qin = joinIds(orphanQuestionIds);
                jdbcTemplate.update("DELETE FROM student_responses WHERE question_id IN (" + qin + ")");
                jdbcTemplate.update("DELETE FROM quiz_questions WHERE question_id IN (" + qin + ")");
                jdbcTemplate.update("DELETE FROM questions WHERE id IN (" + qin + ")");
            }
            if (!orphanLessonIds.isEmpty()) {
                String lin = joinIds(orphanLessonIds);
                List<Long> quizIds = queryIds("SELECT id FROM quizzes WHERE lesson_id IN (" + lin + ")");
                if (!quizIds.isEmpty()) {
                    String qzin = joinIds(quizIds);
                    List<Long> attemptIds = queryIds("SELECT id FROM attempts WHERE quiz_id IN (" + qzin + ")");
                    if (!attemptIds.isEmpty()) {
                        String ain = joinIds(attemptIds);
                        jdbcTemplate.update("DELETE FROM student_responses WHERE attempt_id IN (" + ain + ")");
                        jdbcTemplate.update("DELETE FROM attempts WHERE id IN (" + ain + ")");
                    }
                    jdbcTemplate.update("DELETE FROM quiz_questions WHERE quiz_id IN (" + qzin + ")");
                    jdbcTemplate.update("DELETE FROM quizzes WHERE id IN (" + qzin + ")");
                }
                jdbcTemplate.update("DELETE FROM progress WHERE lesson_id IN (" + lin + ")");
                jdbcTemplate.update("DELETE FROM lessons WHERE id IN (" + lin + ")");
            }
            if (!orphanLessonIds.isEmpty() || !orphanQuestionIds.isEmpty()) {
                log.info("Book-alignment purge: removed {} stale lesson(s) and {} stale question(s)",
                        orphanLessonIds.size(), orphanQuestionIds.size());
            }
        } catch (Exception e) {
            log.warn("Curriculum orphan purge failed (continuing): {}", e.getMessage());
        }
    }

    private List<Long> queryIds(String sql) {
        return jdbcTemplate.queryForList(sql, Long.class);
    }

    private static String joinIds(List<Long> ids) {
        StringBuilder sb = new StringBuilder();
        for (Long id : ids) {
            if (sb.length() > 0) sb.append(',');
            sb.append(id);
        }
        return sb.toString();
    }

    private static boolean containsArabicScript(String text) {
        if (text == null) return false;
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (c >= 0x0600 && c <= 0x06FF) return true;
        }
        return false;
    }

    /**
     * ORDERING rows whose stored options already match the correct-answer
     * sequence present a pre-solved puzzle. Rotate the options by one so the
     * student actually has to reorder. Idempotent — after the rotation the
     * sequences differ and the row is never touched again. (The JSON files
     * carry the same fix via the enrichment script's fairness pass; this
     * heals rows that were seeded before it.)
     */
    private void healPresolvedOrderingQuestions() {
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT id, options, correct_answer FROM questions WHERE type = 'ORDERING'");
            int healed = 0;
            for (Map<String, Object> row : rows) {
                String optionsJson = String.valueOf(row.get("options"));
                String correct = String.valueOf(row.get("correct_answer"));
                List<String> options;
                try {
                    options = objectMapper.readValue(optionsJson,
                            new com.fasterxml.jackson.core.type.TypeReference<List<String>>() {});
                } catch (Exception parse) {
                    continue;
                }
                if (options == null || options.size() < 2) continue;

                List<String> answerSeq = new ArrayList<>();
                for (String part : correct.split("[،,]")) {
                    answerSeq.add(part.replaceAll("\\s+", ""));
                }
                List<String> optionSeq = new ArrayList<>();
                for (String o : options) {
                    optionSeq.add(o == null ? "" : o.replaceAll("\\s+", ""));
                }
                if (!optionSeq.equals(answerSeq)) continue;

                // Pre-solved — rotate by one (guaranteed different order).
                List<String> rotated = new ArrayList<>(options.subList(1, options.size()));
                rotated.add(options.get(0));
                try {
                    jdbcTemplate.update("UPDATE questions SET options = ? WHERE id = ?",
                            objectMapper.writeValueAsString(rotated), row.get("id"));
                    healed++;
                } catch (Exception write) {
                    log.warn("Could not heal pre-solved ORDERING question {}: {}",
                            row.get("id"), write.getMessage());
                }
            }
            if (healed > 0) {
                log.info("Healed {} pre-solved ORDERING question(s) (options rotated)", healed);
            }
        } catch (Exception e) {
            log.warn("Pre-solved ORDERING sweep failed (continuing): {}", e.getMessage());
        }
    }

    // =================== Quiz Generation ===================

    private void seedQuizzes() {
        createQuizzesForAllLessons();
    }

    private void createQuizzesForAllLessons() {
        List<Lesson> allLessons = lessonRepository.findAll();
        int created = 0;
        int attached = 0;
        for (Lesson lesson : allLessons) {
            List<Question> questions = questionRepository.findByLessonIdOrderByIdAsc(lesson.getId());
            if (questions.isEmpty()) continue;

            List<Quiz> existingQuizzes = quizRepository.findByLessonId(lesson.getId());
            if (!existingQuizzes.isEmpty()) {
                // Attach any questions backfilled since the quiz was first created.
                // Use a direct join-table query (not quiz.getQuestions()) to avoid
                // triggering a LazyInitializationException — the seeder doesn't run
                // inside an open Hibernate session.
                Quiz quiz = existingQuizzes.get(0);
                List<Long> attachedIds = quizRepository.findQuestionIdsByQuizId(quiz.getId());
                java.util.Set<Long> alreadyInQuiz = new java.util.HashSet<>(attachedIds);
                List<Question> toAttach = new ArrayList<>();
                for (Question q : questions) {
                    if (!alreadyInQuiz.contains(q.getId())) {
                        toAttach.add(q);
                    }
                }
                if (!toAttach.isEmpty()) {
                    // Re-fetch the quiz with its questions initialized, add new
                    // ones, save. We merge toAttach into a fresh collection so we
                    // don't rely on the original 'quiz' reference's lazy state.
                    List<Question> merged = new ArrayList<>();
                    for (Long id : alreadyInQuiz) {
                        questionRepository.findById(id).ifPresent(merged::add);
                    }
                    merged.addAll(toAttach);
                    quiz.setQuestions(merged);
                    quizRepository.save(quiz);
                    attached += toAttach.size();
                }
                continue;
            }

            Quiz quiz = new Quiz();
            quiz.setTitle("اختبار: " + lesson.getTitle());
            quiz.setLesson(lesson);
            quiz.setGamified(true);
            quiz.setGeneratedFromLesson(true);
            quiz.setQuestions(questions);
            quizRepository.save(quiz);
            created++;
        }
        if (attached > 0) {
            log.info("Attached {} newly-backfilled questions to existing quizzes", attached);
        }
        if (created > 0) {
            log.info("Created {} new quizzes for lessons without quizzes", created);
        }
    }
}
