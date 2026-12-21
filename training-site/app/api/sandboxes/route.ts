import { NextResponse } from "next/server";
import { createSandbox } from "@/lib/meshstack";

const NAME = /^[a-z0-9][a-z0-9-]{0,11}$/;
const LAB = /^[a-z0-9-]+$/;

export async function POST(request: Request) {
  const { name, lab } = (await request.json()) as { name?: string; lab?: string };
  if (!name || !NAME.test(name) || !lab || !LAB.test(lab)) {
    return NextResponse.json({ error: "invalid name or lab" }, { status: 400 });
  }
  try {
    return NextResponse.json(await createSandbox(name, lab), { status: 201 });
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}
