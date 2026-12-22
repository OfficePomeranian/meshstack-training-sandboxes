export const CLOUDS = {
  aws: { label: "AWS", tenant: "AWS account" },
  azure: { label: "Azure", tenant: "Azure subscription" },
  gcp: { label: "Google Cloud", tenant: "Google Cloud project" },
} as const;

export type Cloud = keyof typeof CLOUDS;

/** The cloud named in the request's ?cloud= parameter, or null. */
export function cloudFrom(request: Request): Cloud | null {
  const cloud = new URL(request.url).searchParams.get("cloud") ?? "";
  return Object.hasOwn(CLOUDS, cloud) ? (cloud as Cloud) : null;
}
