# SATs: AI-Powered Adaptive Learning App

An Android learning app for Palestinian primary-school students (Grades 1 to 4), with a Spring Boot REST API behind it. Children learn through lessons, quizzes, and spoken answers. Parents, teachers, and admins have their own views. The interface is in Arabic, and lessons cover Arabic, English, math, and Islamic education.

> SATs was developed under the name **Manhaji**, so you will still see that name in the code.

![SATs: an AI learning app that listens to children speak, with 940 English questions, 12 question types, 246 backend tests, and 4 user roles](docs/images/hero.png)

## What it does

- **Spoken answers:** the phone records a child's answer, Gemini transcribes it, and the API scores it from 0 to 100 in Arabic or English.
- **Adaptive quizzes:** Bayesian knowledge tracing estimates each student's mastery and picks what to practice next.
- **Generated questions:** Gemini writes new questions for a lesson. Only questions that pass validation are saved.
- **Progress reports:** performance data becomes a written report with strengths, areas to improve, and a risk level.
- **Four roles:** student, parent, teacher, and admin, each with its own permissions.

## Scoring spoken answers

A child who says "aple" for "apple" should not fail. The API compares simplified sounds instead of exact spelling, then turns the difference into a score.

![Scores for sample transcripts: aple for Apple 100, kichen for Kitchen 86, bred for Bread 80, cheez for Cheese 75, dog for Egg 33](docs/images/pronunciation-scoring.png)

## Working with an unreliable model

![A generated question is checked for format, answer, options, difficulty, and duplicates. Failures are dropped, and stored questions are used after 10 seconds](docs/images/ai-checks.png)

- **Cost:** a low-cost model, capped output length, and model reasoning turned off for quiz generation.
- **Question bank:** an automated audit test checks the format of all 5,600+ questions, 940 of them for English.

## How it fits together

![Flutter apps call a Spring Boot API, which uses MySQL and Google Gemini. A separate pipeline turns PDF textbooks into reviewed questions](docs/images/architecture.png)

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
# Set app.jwt.secret in that file, create a MySQL database named manhaji_db,
# and put your database password in the MANHAJI_DB_PASSWORD environment variable
./gradlew bootRun
```

Set `GEMINI_API_KEY` to turn on the AI features, and `MANHAJI_AI_GENERATE=true` for generated questions, which are off by default. Without them, quizzes use stored questions.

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

Parts of the code were written with AI assistance. The project conventions are in [`docs/CONVENTIONS.md`](docs/CONVENTIONS.md).

## Known limits

- It was built for a graduation showcase and has not been used in schools.
- Speech recognition is less accurate with strong accents and background noise.
- Scoring compares sounds, so a similar word can still pass. "Red" scores 60 for "bread", which is the pass mark.
- The app needs an internet connection.
