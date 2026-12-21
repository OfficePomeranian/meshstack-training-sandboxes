import { NextResponse } from "next/server";
import { consoleSignInLink } from "@/lib/aws-console";
import { getConsoleKey } from "@/lib/meshstack";

type Context = { params: Promise<{ uuid: string }> };

const DEFAULT_DESTINATION = "https://console.aws.amazon.com/";

function isConsoleUrl(value: string) {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && (url.hostname === "console.aws.amazon.com" || url.hostname.endsWith(".console.aws.amazon.com"));
  } catch {
    return false;
  }
}

export async function POST(request: Request, { params }: Context) {
  const { destination = DEFAULT_DESTINATION } = (await request.json().catch(() => ({}))) as { destination?: string };
  if (!isConsoleUrl(destination)) return NextResponse.json({ error: "destination must be an AWS Console URL" }, { status: 400 });
  try {
    const key = await getConsoleKey((await params).uuid);
    if (!key) return NextResponse.json({ error: "This sandbox has no one-click sign-in" }, { status: 404 });
    const url = await consoleSignInLink(key, destination, new URL(request.url).origin);
    return NextResponse.json({ url });
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}
