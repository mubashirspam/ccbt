# Autographa Survey (ccbt_survey)

Flutter app with two environments: **staging** and **production**.

## Environments

| File              | APP_ENV      | API_BASE_URL                                   |
|-------------------|--------------|------------------------------------------------|
| `.env.staging`    | `staging`    | `https://backend.staging.autographa.io/survey` |
| `.env.production` | `production` | `https://backend.autographa.io/survey`         |

Values are compile-time defines read in `lib/utils/environment_config.dart`.
Without any defines the app defaults to **staging**.

## Run / debug

- **VS Code:** press F5. "Staging (debug)" is the default; pick "Production (debug)"
  from the Run and Debug dropdown for production.
- **CLI:**
  ```sh
  flutter run --dart-define-from-file=.env.staging
  flutter run --dart-define-from-file=.env.production
  ```

## Deploy (web, AWS Amplify)

Pushing to `main` deploys https://adminsurvey.autographa.org (production).
Pushing to `staging` deploys https://staging.adminsurvey.autographa.org.

`amplify.yml` runs `scripts/build_web.sh`, which installs Flutter and builds
`build/web` with `.env.production` (`main`) or `.env.staging` (any other branch).
Setup steps: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md).
