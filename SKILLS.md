## Build System

Maven multi-module project (Java 25). From repo root:

```bash
mvn -B verify           # Build all modules, run tests
mvn -B package          # Build fat JARs (skip tests)
mvn -B test -pl storyteller-api   # Run tests in a single module
mvn -B test -pl storyteller-api -Dtest=ApiServerTest   # Single test class
```
### Database
H2 embedded database, schema defined in `storyteller-db/src/main/resources/db/schema.sql`. No Flyway/Liquibase — `SchemaInitializer` runs CREATE TABLE on startup. Tables: `story_session`, `session_configuration`, `session_prompt_override`, `story_message`, `session_memory`, `turn_state`, `turn_protagonist`, `knowledge_graph`, `knowledge_entity`, `knowledge_fact`.

## Testing

JUnit Jupiter 6.1.3. Tests mirror source structure under `src/test/java`. Core test utilities (e.g., `TestAppConfigFactory`) are built as test-jar so CLI tests can depend on them.

## CI/CD

- `mvn -B verify` on push/PR to main (GitHub Actions: `.github/workflows/java-maven-ci.yml`)
- Auto-release on push to main creates GitHub release with CLI and API JARs (`.github/workflows/release-jar.yml`)
- Dependabot: weekly Maven and GitHub Actions updates

## Code Commenting Guidelines

Keep code comments to an absolute minimum.

- Write self-explanatory code instead of explaining it with comments.
- Do not add comments that describe what the code does.
- Only add comments when they provide genuinely useful context that cannot be clearly understood from the code itself.
- Prefer one short comment (1–2 lines maximum) when clarification is necessary.
- Never add comments to every function, variable, block, or operation.
- Avoid redundant, obvious, verbose, or narrational comments.
- Do not add comments just to document straightforward implementation details.
- Preserve existing useful comments and only modify them when necessary.

**Default rule: No comments unless they are genuinely needed. When in doubt, don't add one.**
