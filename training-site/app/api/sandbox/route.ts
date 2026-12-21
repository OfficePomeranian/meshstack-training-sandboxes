import { NextResponse } from "next/server";
import { currentTrainee } from "@/lib/auth";
import { createSandbox, deleteSandbox, findSandboxUuid, getSandbox } from "@/lib/meshstack";

// Every route acts on the signed-in trainee's own sandbox only; there is no sandbox id in the URL.

const LAB = /^[a-z0-9-]+$/;

function unauthorized() {
  return NextResponse.json({ error: "Please sign in" }, { status: 401 });
}

function failed(error: unknown) {
  return NextResponse.json({ error: (error as Error).message }, { status: 502 });
}

export async function GET() {
  const trainee = await currentTrainee();
  if (!trainee) return unauthorized();
  try {
    const uuid = await findSandboxUuid(trainee.username);
    return NextResponse.json(uuid ? await getSandbox(uuid) : null);
  } catch (error) {
    return failed(error);
  }
}

export async function POST(request: Request) {
  const trainee = await currentTrainee();
  if (!trainee) return unauthorized();
  const { lab } = (await request.json().catch(() => ({}))) as { lab?: string };
  if (!lab || !LAB.test(lab)) return NextResponse.json({ error: "invalid lab" }, { status: 400 });
  try {
    if (await findSandboxUuid(trainee.username)) {
      return NextResponse.json({ error: "You already have a sandbox. End it before you start a new one." }, { status: 409 });
    }
    return NextResponse.json(await createSandbox(trainee.username, lab), { status: 201 });
  } catch (error) {
    return failed(error);
  }
}

export async function DELETE() {
  const trainee = await currentTrainee();
  if (!trainee) return unauthorized();
  try {
    const uuid = await findSandboxUuid(trainee.username);
    if (uuid) await deleteSandbox(uuid);
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return failed(error);
  }
}
