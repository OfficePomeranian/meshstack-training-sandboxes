import { NextResponse } from "next/server";
import { deleteSandbox, getSandbox } from "@/lib/meshstack";

type Context = { params: Promise<{ uuid: string }> };

export async function GET(_request: Request, { params }: Context) {
  try {
    return NextResponse.json(await getSandbox((await params).uuid));
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}

export async function DELETE(_request: Request, { params }: Context) {
  try {
    await deleteSandbox((await params).uuid);
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}
