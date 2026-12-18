# CivicSense — Logic & Rules Engine

This repository contains the application's business services and reusable rule/utility code: user and complaint workflows, notifications, audit behavior, validation, password/OTP helpers, geographic and ID utilities.

## Included paths
- `backend/src/main/java/com/civicsense/service/` — business workflows/services
- `backend/src/main/java/com/civicsense/util/` — business and validation utilities (excluding integration helpers assigned to Data & Integration)

## Integration contract
Services depend on the Data & Integration engine's model and DAO packages. Controllers in Interface & Access invoke these services. This is a component repository, not a standalone deployable WAR; combine the four engine repositories using the original project-relative paths before building the full application.

## Build context
The full application uses Java 17, Maven, JPA/Hibernate, MySQL 8 and Tomcat 9 (`javax.*`). Keep passwords, SMTP credentials and database secrets out of source control.
