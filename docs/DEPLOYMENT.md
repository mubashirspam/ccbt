# Hosting on AWS Amplify

AWS Amplify is connected to the GitHub repo `Geneza-Tech/autographa_survey_admin_flutter`. It builds the admin panel in AWS and deploys it automatically on every push.

| Branch    | Site                                       |
|-----------|--------------------------------------------|
| `main`    | https://adminsurvey.autographa.org         |
| `staging` | https://staging.adminsurvey.autographa.org |

The build settings are already in the repo: `amplify.yml`, `scripts/build_web.sh` and `customHttp.yml`.

## 1. Create the app
1. AWS Console → **Amplify → Create new app → GitHub**.
2. Allow Amplify to access the **Geneza-Tech** org, then select the repo and the branch `main`.
3. Leave the build settings as they are (Amplify reads `amplify.yml`), then click **Save and deploy**.
4. **Branch settings → Add branch → `staging`**.

## 2. Environment variables
None are needed. `main` builds with `.env.production`. Every other branch builds with `.env.staging`.

To override a value, set it in Hosting → **Environment variables**: `APP_ENV`, `API_BASE_URL`, or `BUILD_ENV` (`production` or `staging`).

## 3. Rewrite rule
Hosting → **Rewrites and redirects → Add rule**:
- Source: `</^[^.]+$|\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|woff2|ttf|map|json|wasm|mjs|otf)$)([^.]+$)/>`
- Target: `/index.html`
- Type: `200 (Rewrite)`

## 4. Domains
Hosting → **Custom domains → Add domain** → `autographa.org`:
1. Map `adminsurvey` → `main` and `staging.adminsurvey` → `staging`. Remove the root and `www` entries.
2. Add the CNAME records Amplify shows at your DNS provider: one for the SSL check, plus `adminsurvey` and `staging.adminsurvey`. On Cloudflare, set them to **DNS only**. If these names already point to Vercel, replace the old records.
3. Wait until the status says **Available** (usually 15–30 minutes).

## 5. Backend
Allow CORS requests from `https://adminsurvey.autographa.org` and `https://staging.adminsurvey.autographa.org`.

## Releasing
- Push to `staging` → test on the staging site → merge into `main` → production deploys.
- To roll back: branch → **Deployments** → **Redeploy this version** on an earlier build.

## Local build
```sh
BUILD_ENV=staging bash scripts/build_web.sh   # output in build/web
```
