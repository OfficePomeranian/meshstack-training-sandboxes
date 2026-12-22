import "server-only";
import { CLOUDS, type Cloud } from "./clouds";

const MEDIA_TYPE = "application/vnd.meshcloud.api.meshbuildingblock.v2.hal+json";

function env(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`${name} is not set`);
  return value;
}

const DEFINITION_VERSION_VARIABLES: Record<Cloud, string> = {
  aws: "SANDBOX_DEFINITION_VERSION_UUID",
  azure: "SANDBOX_DEFINITION_VERSION_UUID_AZURE",
  gcp: "SANDBOX_DEFINITION_VERSION_UUID_GCP",
};

/** The clouds this deployment has a sandbox definition for. */
export function offeredClouds(): Cloud[] {
  return (Object.keys(CLOUDS) as Cloud[]).filter((cloud) => process.env[DEFINITION_VERSION_VARIABLES[cloud]]);
}

let token: { value: string; expiresAt: number } | undefined;

async function accessToken(): Promise<string> {
  if (token && Date.now() < token.expiresAt) return token.value;

  const response = await fetch(`${env("MESHSTACK_ENDPOINT")}/api/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ clientId: env("MESHSTACK_API_KEY"), clientSecret: env("MESHSTACK_API_SECRET") }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`meshStack login failed: HTTP ${response.status}`);

  const body = (await response.json()) as { access_token: string; expires_in: number };
  token = { value: body.access_token, expiresAt: Date.now() + (body.expires_in - 30) * 1000 };
  return token.value;
}

async function meshstack(path: string, init: RequestInit = {}): Promise<Response> {
  return fetch(`${env("MESHSTACK_ENDPOINT")}${path}`, {
    ...init,
    headers: {
      Authorization: `Bearer ${await accessToken()}`,
      Accept: MEDIA_TYPE,
      ...(init.body ? { "Content-Type": MEDIA_TYPE } : {}),
    },
    cache: "no-store",
  });
}

async function failure(response: Response, what: string): Promise<Error> {
  const body = await response.text();
  return new Error(`${what} failed: HTTP ${response.status} ${body.slice(0, 500)}`);
}

type BuildingBlock = {
  metadata: { uuid: string };
  spec: { displayName: string; inputs?: Record<string, { value: unknown }> };
  status?: {
    healthStatus: string;
    action: string;
    outputs: Record<string, { value: unknown }>;
    lifecycle?: { state?: string; created?: { timestamp: string }; markedForDeletion?: unknown };
  };
};

export type SandboxState = "provisioning" | "ready" | "failed" | "waiting" | "deleting" | "deleted";

export type Sandbox = {
  uuid: string;
  displayName: string;
  state: SandboxState;
  detail: string;
  createdAt?: string;
  /** AWS account, Azure subscription or Google Cloud project ID, once the sandbox is ready. */
  tenantId?: string;
  /** The trainee's login; only AWS sandboxes have one. */
  access?: {
    signInUrl: string;
    username: string;
    password: string;
    bucketUrl: string;
    oneClick: boolean;
  };
};

const SUCCEEDED_ACTIONS = new Set(["NO_ACTION", "UPGRADE_AVAILABLE", "REVIEW_DRIFT"]);
const WAITING_ACTIONS = new Set(["PROVIDE_INPUT", "APPROVE_RUN"]);

function toSandbox(bb: BuildingBlock): Sandbox {
  const status = bb.status;
  const action = status?.action ?? "PENDING";
  const health = status?.healthStatus ?? "NONE";
  const lifecycle = status?.lifecycle;

  let state: SandboxState;
  if (lifecycle?.state === "DELETED") state = "deleted";
  else if (lifecycle?.markedForDeletion) state = action === "REVIEW_ERRORS" ? "failed" : "deleting";
  else if (action === "PENDING" || action === "IN_PROGRESS" || action === "WAITING_FOR_DEPENDENCY") state = "provisioning";
  else if (WAITING_ACTIONS.has(action)) state = "waiting";
  else if (health === "SUCCEEDED" && SUCCEEDED_ACTIONS.has(action)) state = "ready";
  else state = "failed";

  const out = (name: string) => {
    const value = status?.outputs?.[name]?.value;
    return typeof value === "string" ? value : "";
  };

  return {
    uuid: bb.metadata.uuid,
    displayName: bb.spec.displayName,
    state,
    detail: `${health} / ${action}${lifecycle?.markedForDeletion ? " while removing" : ""}`,
    createdAt: lifecycle?.created?.timestamp,
    tenantId: state === "ready" ? out("platform_tenant_id") : undefined,
    access:
      state === "ready" && out("sign_in_url")
        ? {
            signInUrl: out("sign_in_url"),
            username: out("username"),
            password: out("password"),
            bucketUrl: out("bucket_url"),
            oneClick: out("console_access_key_id") !== "",
          }
        : undefined,
  };
}

export async function createSandbox(name: string, cloud: Cloud, lab: string): Promise<Sandbox> {
  const response = await meshstack("/api/meshobjects/meshbuildingblocks", {
    method: "POST",
    body: JSON.stringify({
      kind: "meshBuildingBlock",
      apiVersion: "v2",
      spec: {
        buildingBlockDefinitionVersionRef: { kind: "meshBuildingBlockDefinitionVersion", uuid: env(DEFINITION_VERSION_VARIABLES[cloud]) },
        targetRef: { kind: "meshWorkspace", name: env("MESHSTACK_WORKSPACE") },
        displayName: cloud === "aws" ? `Lab ${lab} – ${name}` : `${CLOUDS[cloud].label} sandbox – ${name}`,
        inputs: { name: { value: name }, ...(cloud === "aws" ? { lab: { value: lab } } : {}) },
        parentBuildingBlockRefs: [],
      },
    }),
  });
  if (!response.ok) throw await failure(response, "Creating the sandbox");
  return toSandbox((await response.json()) as BuildingBlock);
}

/**
 * The uuid of the trainee's sandbox on this cloud, or null. meshStack is the only record of who owns which sandbox:
 * the trainee's user name is the sandbox's name input.
 */
export async function findSandboxUuid(trainee: string, cloud: Cloud): Promise<string | null> {
  const query = new URLSearchParams({
    workspaceIdentifier: env("MESHSTACK_WORKSPACE"),
    versionUuid: env(DEFINITION_VERSION_VARIABLES[cloud]),
    size: "200",
  });
  const response = await meshstack(`/api/meshobjects/meshbuildingblocks?${query}`);
  if (!response.ok) throw await failure(response, "Listing the sandboxes");
  const body = (await response.json()) as { _embedded?: { meshBuildingBlocks?: BuildingBlock[] } };
  const mine = (body._embedded?.meshBuildingBlocks ?? []).find((bb) => bb.spec.inputs?.name?.value === trainee);
  return mine?.metadata.uuid ?? null;
}

async function fetchBuildingBlock(uuid: string): Promise<BuildingBlock | null> {
  const response = await meshstack(`/api/meshobjects/meshbuildingblocks/${encodeURIComponent(uuid)}`);
  if (response.status === 404) return null;
  if (!response.ok) throw await failure(response, "Reading the sandbox");
  return (await response.json()) as BuildingBlock;
}

export async function getSandbox(uuid: string): Promise<Sandbox> {
  const bb = await fetchBuildingBlock(uuid);
  return bb ? toSandbox(bb) : { uuid, displayName: "", state: "deleted", detail: "not found" };
}

/** The trainee's access key, which never leaves the server. null while the sandbox is not ready. */
export async function getConsoleKey(uuid: string): Promise<{ accessKeyId: string; secretAccessKey: string } | null> {
  const bb = await fetchBuildingBlock(uuid);
  if (!bb || toSandbox(bb).state !== "ready") return null;
  const accessKeyId = bb.status?.outputs?.console_access_key_id?.value;
  const secretAccessKey = bb.status?.outputs?.console_secret_access_key?.value;
  return typeof accessKeyId === "string" && accessKeyId && typeof secretAccessKey === "string"
    ? { accessKeyId, secretAccessKey }
    : null;
}

export async function deleteSandbox(uuid: string): Promise<void> {
  const response = await meshstack(`/api/meshobjects/meshbuildingblocks/${encodeURIComponent(uuid)}`, { method: "DELETE" });
  if (!response.ok && response.status !== 404) throw await failure(response, "Deleting the sandbox");
}
