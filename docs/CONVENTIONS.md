# Project conventions

Guidance for working on this codebase.

## Layout

- `Manhaji/backend/`: Spring Boot 4, Java 17, MySQL 8
- `Manhaji/manhaji_app/`: Flutter app, Provider for state, Dio for requests
- `Manhaji/scripts/curriculum/`: scripts that build the question bank
- `Manhaji/docs/question-authoring-spec.md`: rules every question must follow
- `tools/curriculum_extractor/`: turns textbook PDFs into draft questions

## Backend

- Keep the controller, service, repository layering, with DTOs at the API boundary.
- Never commit secrets. Read them from environment variables or the untracked `application-local.properties`.
- Calls to Gemini need a timeout and a fallback. An AI failure must never break a quiz.
- Update the mocks in `QuizServiceTest` when the `QuizService` constructor changes.

## Curriculum

`DataSeeder` loads `src/main/resources/curriculum/*.json` at startup. To add a question type:

1. Add the value to `QuestionType`.
2. Add scoring and DTO fields if the server scores it.
3. Add the matching Flutter widget under `lib/widgets/question_widgets/`.
4. Add questions to the curriculum JSON.

`QuestionAuditTest` checks every question and fails the build on a broken one.

## Flutter

- Arabic is the main language, so layouts are right to left and text uses the Cairo font.
- Use the colors in `AppTheme`, not raw `Colors.*`.
- Answer widgets report through callbacks. `LearningProvider` holds attempts, retries, and stars.
- Keep the wording child-friendly, and reuse the existing rating phrases.

## Before merging

```bash
cd Manhaji/backend && ./gradlew test
cd Manhaji/manhaji_app && flutter analyze && flutter test
```
