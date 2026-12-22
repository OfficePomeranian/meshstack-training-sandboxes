import { NextResponse } from "next/server";
import { currentTrainee } from "@/lib/auth";
import { consoleSignInLink } from "@/lib/aws-console";
import { findSandboxUuid, getConsoleKey } from "@/lib/meshstack";

const DEFAULT_DESTINATION = "https://console.aws.amazon.com/";

function isConsoleUrl(value: string) {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && (url.hostname === "console.aws.amazon.com" || url.hostname.endsWith(".console.aws.amazon.com"));
  } catch {
    return false;
  }
}

export async function POST(request: Request) {
  const trainee = await currentTrainee();
  if (!trainee) return NextResponse.json({ error: "Please sign in" }, { status: 401 });
  const { destination = DEFAULT_DESTINATION } = (await request.json().catch(() => ({}))) as { destination?: string };
  if (!isConsoleUrl(destination)) return NextResponse.json({ error: "destination must be an AWS Console URL" }, { status: 400 });
  try {
    const uuid = await findSandboxUuid(trainee.username, "aws");
    const key = uuid ? await getConsoleKey(uuid) : null;
    if (!key) return NextResponse.json({ error: "Your sandbox has no one-click sign-in" }, { status: 404 });
    // Behind a proxy request.url holds an internal address; the browser's Origin header has the public one.
    const issuer = request.headers.get("origin") ?? new URL(request.url).origin;
    return NextResponse.json({ url: await consoleSignInLink(key, destination, issuer) });
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}
