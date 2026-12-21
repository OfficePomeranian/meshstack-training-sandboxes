# Training site (mock)

A stand-in for the customer's training platform: a course page with a lab, and a panel that gets the trainee a
sandbox through the meshStack API. The browser only calls this site's own routes; the API key stays on the server.

| Route | meshStack call |
|---|---|
| `POST /api/sandboxes` | `POST /api/meshobjects/meshbuildingblocks` (v2): a *Training Sandbox (AWS, API)* building block in the workspace |
| `GET /api/sandboxes/:uuid` | `GET /api/meshobjects/meshbuildingblocks/:uuid`: state and outputs (sign-in URL, user, password, lab bucket) |
| `DELETE /api/sandboxes/:uuid` | `DELETE /api/meshobjects/meshbuildingblocks/:uuid`: deletes the sandbox with its account |

The browser remembers the sandbox in `localStorage`, so a reload keeps it.

## Run

```sh
cp .env.example .env.local   # fill in from ../meshstack-integration-api: tofu output
mise x -- npm install
mise x -- npm run dev
```
