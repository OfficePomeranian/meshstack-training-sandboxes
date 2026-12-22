# Training site (mock)

A stand-in for the customer's training platform: a course page with a lab, and a panel that gets the trainee a
sandbox through the meshStack API. The browser only calls this site's own routes; the API key stays on the server.

Trainees sign in against a Cognito user pool (`../training-site-infra`: three users, no self sign-up).
The site keeps the ID token in an httpOnly cookie. Every sandbox route acts on the signed-in trainee's own
sandbox: the trainee's user name is the sandbox's `name` input, so meshStack is the only record of who owns
which sandbox. One sandbox per trainee and cloud.

Trainees pick AWS, Azure or Google Cloud. Only AWS sandboxes come with a login and lab files; for the other two
the site shows the subscription or project ID.

| Route | What it does |
|---|---|
| `POST /api/auth/login`, `POST /api/auth/logout` | Sign in with Cognito (`USER_PASSWORD_AUTH`), sign out |
| `GET /api/sandbox?cloud=aws\|azure\|gcp` | Finds the trainee's sandbox (`GET /api/meshobjects/meshbuildingblocks`, filtered by definition version and `name` input) and returns its state |
| `POST /api/sandbox?cloud=…` | Orders that cloud's *Training Sandbox (…, API)* building block (`POST /api/meshobjects/meshbuildingblocks`, v2) |
| `DELETE /api/sandbox?cloud=…` | Deletes it, which also deletes the account, subscription or project |
| `POST /api/sandbox/console` | Turns the trainee's access key into an AWS Console sign-in link (`sts:GetFederationToken` and the AWS federation endpoint), valid for 15 minutes |

The meshStack API key and the trainee's access key stay on the server.

## Run

```sh
cp .env.example .env.local   # fill in from ../meshstack-integration-api and ../training-site-infra: tofu output
mise x -- npm install
mise x -- npm run dev
```

Trainee passwords: `tofu -chdir=../training-site-infra output -json trainee_passwords`.
"Open AWS Console" first signs the browser out of AWS, because AWS refuses a sign-in link while another
account's console session is active. This also ends any other AWS Console session in that browser.

`npm run dev` ignores `MESHSTACK_*` variables from your shell, because Next.js would prefer them over
`.env.local` and the site would talk to a different meshStack.

## Deploy

The site runs on Amplify Gen 3 in the training site's own AWS account, in `eu-west-1` (Amplify isn't offered in
`eu-central-1`). `amplify.jsonc` holds the build settings. The settings from `.env.example` are stored in Amplify
per environment (`aws amplifygen3 var set`), `MESHSTACK_API_SECRET` with `--secret`. They apply from the next deployment.

```bash
export AWS_PROFILE=training-site-platform AWS_REGION=eu-west-1
aws amplifygen3 deploy                 # preview
aws amplifygen3 deploy -e production   # needs its own settings: var set ... -e production
```

This needs a recent AWS CLI (2.44.5 works, 2.41.1 doesn't have the command). `deploy` uploads the working tree, including
uncommitted changes.
