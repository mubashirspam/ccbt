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

## Deploy to Vercel (web)

`vercel.json` runs `scripts/vercel-build.sh`, which installs Flutter, builds
`build/web`, and serves it as a single-page app.

Environment variables (Project → Settings → Environment Variables):

| Key            | Production (`main`)                     | Preview (`staging` branch)                     |
|----------------|-----------------------------------------|------------------------------------------------|
| `APP_ENV`      | `production`                            | `staging`                                      |
| `API_BASE_URL` | `https://backend.autographa.io/survey`  | `https://backend.staging.autographa.io/survey` |

Both are optional: if `APP_ENV` is unset, production deployments build
production and everything else builds staging; if `API_BASE_URL` is unset the
value from `.env.<APP_ENV>` is used.
