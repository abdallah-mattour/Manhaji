# SATs: AI-Powered Adaptive Learning App

An Android learning app for Palestinian primary-school students (Grades 1 to 4), with a Spring Boot REST API behind it. Children learn through lessons, quizzes, and spoken answers. Parents, teachers, and admins have their own views. The app is in Arabic and English.

> SATs was developed under the name **Manhaji**, so you will still see that name in the code.

| Student dashboard | Pronunciation and tracing | AI progress report |
|---|---|---|
| ![Student dashboard](Manhaji/docs/prototypes/Student%20Home%20Dashboard.png) | ![Pronunciation and tracing](Manhaji/docs/prototypes/Pronunciation%20and%20Tracing.png) | ![AI progress report](Manhaji/docs/prototypes/AI%20Performance%20Report.png) |

## What it does

- **Spoken answers:** the phone records a child's answer, Gemini transcribes it, and the API scores it from 0 to 100 in Arabic or English.
- **Adaptive quizzes:** Bayesian knowledge tracing estimates each student's mastery and picks what to practice next.
- **Generated questions:** Gemini writes new questions for a lesson. Only questions that pass validation are saved.
- **Progress reports:** performance data becomes a written report with strengths, areas to improve, and a risk level.
- **Four roles:** student, parent, teacher, and admin, each with its own permissions.

## How it fits together

```
Flutter app  ──REST/JWT──>  Spring Boot API  ──>  MySQL
                                  │
                                  └──>  Gemini (text and audio)

PDF textbooks ──> Python extractor ──> Gemini draft ──> linter ──> human review ──> question bank
```

## Working with an unreliable model

- **Structured output:** prompts ask for JSON in a fixed shape.
- **Validation:** questions that are malformed, duplicated, or in the wrong language are dropped.
- **Time limit:** question generation stops after 10 seconds and the quiz uses the stored bank instead.
- **Cost:** a low-cost model, capped output length, and model reasoning turned off for quiz generation.
- **Content checks:** a linter and an automated audit test cover the bank of 5,600+ questions.

Start here in the code:

| Topic | File |
|---|---|
| Question generation and validation | `Manhaji/backend/src/main/java/com/springboot/manhaji/service/ai/AiQuestionGenerationService.java` |
| Gemini client, timeouts, and fallbacks | `Manhaji/backend/src/main/java/com/springboot/manhaji/service/ai/GeminiService.java` |
| Pronunciation scoring | `Manhaji/backend/src/main/java/com/springboot/manhaji/service/ai/PronunciationScoringService.java` |
| Question bank audit | `Manhaji/backend/src/test/java/com/springboot/manhaji/infrastructure/QuestionAuditTest.java` |
| Curriculum pipeline | `tools/curriculum_extractor/` |

## Run it locally

You need Java 17, MySQL 8, and Flutter.

**API**

```bash
cd Manhaji/backend
cp src/main/resources/application-local.example.properties src/main/resources/application-local.properties
# Fill in the values in that file, and create a MySQL database named manhaji_db
./gradlew bootRun
```

Set `GEMINI_API_KEY` to turn on the AI features. Without it, the app falls back to stored questions.

**App**

```bash
cd Manhaji/manhaji_app
flutter pub get
flutter run
```

**Tests**

```bash
cd Manhaji/backend && ./gradlew test
cd Manhaji/manhaji_app && flutter test
```

## How it was built

This was a graduation project at Birzeit University by **Abdallah Mattour, Basel Bahbouh, and Yaqeen Azamta**, supervised by Dr. Faisal Shehadeh.

Parts of the code were written with AI assistance.

## Known limits

- It was built for a graduation showcase and has not been used in schools.
- Speech recognition is less accurate with strong accents and background noise.
- The app needs an internet connection.
