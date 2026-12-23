# meshStack Training Sandboxes (AWS · Azure · GCP)

Workspace-level building blocks for meshStack that give trainees of [Corndel](https://www.corndel.com/) apprenticeships their own cloud sandbox in one click.
One definition exists per Corndel class and cloud (six in total), all tagged `BB_Environment: training`:

| Corndel class | AWS | Azure | GCP |
|---|---|---|---|
| [Level 5 Data Engineer](https://www.corndel.com/course/level-5-data-engineer) | Data Engineer – AWS Sandbox (Level 5) | … – Azure Sandbox (…) | … – GCP Sandbox (…) |
| [Level 6 Applied AI Engineer](https://www.corndel.com/course/level-6-applied-ai-engineer) | Applied AI Engineer – AWS Sandbox (Level 6) | … – Azure Sandbox (…) | … – GCP Sandbox (…) |

Definitions of the same cloud share one OpenTofu module; they differ only in name, description and readme.

| Cloud | Creates | Landing zone | Simple resource inside the tenant |
|---|---|---|---|
| **AWS** | meshProject + AWS account (meshTenant) | `likvid-aws-dev` (clearance `cloud-native`) | AWS Budget Alert (hub module `aws/budget-alert`) |
| **Azure** | meshProject + Azure subscription (meshTenant) | `likvid-azure-sandbox` (clearance `sandbox`) | Azure Subscription Budget Alert (hub module `azure/budget-alert`) |
| **GCP** | meshProject + Google Cloud project (meshTenant) | `likvid-gcp-dev` (clearance `cloud-native`) | GCP Budget Alert (hub module `gcp/budget-alert`) |

The monthly budget (50) and the budget alert recipients are fixed by the platform team (`budget_contact_emails`, `monthly_budget_amount` in `meshstack-integration`); trainees only choose a sandbox name.

The person who orders a sandbox becomes **Project Admin** of the new project and receives the budget alerts.
The marketplace text trainees see — what they get and the Corndel class it is for — is rendered from `<cloud>-sandbox/README.md.tftpl`
with the class details from `corndel_classes` in `meshstack-integration/variables.tf`. Add a class there to get three more definitions.

## How it works

Each building block follows the composition pattern of the meshStack Hub starter kits (e.g. `modules/aks/starterkit`):
its OpenTofu code uses the `meshcloud/meshstack` provider with the short-lived API key the building block runner injects, and

1. creates a `meshstack_project` with the mandatory project tags,
2. binds the orderer as `Project Admin`,
3. creates a `meshstack_tenant` on the cloud platform in the configured landing zone,
4. orders the existing **Budget Alert** building block definition (from meshStack Hub) on that tenant.

Landing zone policies match project tags against landing zone tags: the project's `environment` must be one of the
landing zone's, and its `LandingZoneClearance` must equal the landing zone's `LandingZoneFamily`. That is why AWS and GCP use
`cloud-native` development landing zones: AWS `sandbox-landing-zone` is tagged `environment: Development` (not a valid project
value), and there is no GCP sandbox landing zone.

No cloud credentials are needed here: tenant replication is done by meshStack, and the budget alert runs with the backplane of its own definition.
Deleting the sandbox building block deletes the budget alert, the tenant and the project.

```
<cloud>-sandbox/
├── README.md.tftpl        marketplace readme template (what trainees get, Corndel class)
└── buildingblock/         OpenTofu module the runner executes
meshstack-integration/     creates the six building block definitions in meshStack
```

## Deploy the definitions

```sh
meshstack login --endpoint https://federation.demo.meshcloud.io
cd meshstack-integration
tofu init
tofu plan  -var repository_url=https://github.com/younGihan/meshstack-training-sandboxes.git -var git_ref=<commit-sha>
tofu apply -var repository_url=https://github.com/younGihan/meshstack-training-sandboxes.git -var git_ref=<commit-sha>
```

Definitions start as drafts (`bbd_draft = true`), orderable only in the owning workspace `trainings-worksp`.
After a successful test order, apply with `-var bbd_draft=false` to release them to the marketplace.

Platform UUIDs, landing zones and Budget Alert definition versions are set in `meshstack-integration/variables.tf` (`clouds`), the Corndel classes in `corndel_classes`.

## Ordering sandboxes through the API (training site)

For a training site that requests sandboxes through the meshStack API, so that trainees never see meshStack,
`meshstack-integration-api/` creates a workspace `training-site`, makes you its Workspace Manager, and creates four definitions,
the site's API key and an AWS account for the site itself in it. It leaves the class definitions above unchanged.
The site is in `training-site/`, its trainee logins (Cognito) in `training-site-infra/`.

| Definition | Level | Does |
|---|---|---|
| Training Sandbox (AWS, API) | workspace | `aws-sandbox/buildingblock` with `lab_access_definition_version_uuid` set: project, AWS account, **Lab Access**. Passes up the trainee's sign-in data and the bucket link. |
| Training Sandbox (Azure, API), Training Sandbox (GCP, API) | workspace | `azure-sandbox/buildingblock`, `gcp-sandbox/buildingblock`: project and subscription or Google Cloud project. No trainee login yet. |
| Training Lab Access (AWS) | tenant | `aws-lab-access/buildingblock`: an IAM user with an access key (for one-click console sign-in) and a console password, and an S3 bucket with the files of `labs/<lab>/`. |

The budget alert is off for AWS and Azure: AWS Budget Alert v2 fails on every run, and Azure Subscription Budget Alert v13 sometimes
fails to delete (see `meshstack-integration-api/variables.tf`).

The site creates one building block of the chosen cloud's definition, polls it until it succeeded, reads its outputs, and deletes it when the lab ends.

Lab Access runs as `likvid-prod-buildingblock-cf-deploy` and assumes `LikvidBuildingBlockServiceRole` in the account,
the only role the likvid SCP `likvid-prod-DenyCreateIAMUser` lets create IAM users. A StackSet adds that role to a new account a few minutes
after the account exists, so `prerun.sh` waits until the role can be assumed. Without it, the first run fails, as the first AWS test of the
budget alert did.

The password and the access key are plain outputs: meshStack has no sensitive outputs. That is acceptable for a short-lived sandbox only.

Put `workspace_manager`, `security_contact`, `budget_contact_emails`, `lab_access_aws_access_key_id`, `repository_url`
and `git_ref` into a git-ignored `local.auto.tfvars`, and the secret access key into `TF_VAR_lab_access_aws_secret_access_key`.
A browser login acts in one workspace per provider block, and the default one acts in the new workspace, so apply twice:

```sh
cd meshstack-integration-api
tofu init
tofu apply -target=meshstack_workspace_user_binding.manager   # workspace and your role in it
tofu apply                                                    # definitions and the site's API key
```

The state holds the site's API key secret: keep it local, as the state of `meshstack-integration` is.
