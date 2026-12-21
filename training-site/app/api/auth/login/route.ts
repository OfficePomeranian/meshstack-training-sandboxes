import { NextResponse } from "next/server";
import { SESSION_COOKIE, signIn } from "@/lib/auth";

export async function POST(request: Request) {
  const { username, password } = (await request.json().catch(() => ({}))) as { username?: string; password?: string };
  if (!username || !password) return NextResponse.json({ error: "Enter user name and password" }, { status: 400 });

  try {
    const session = await signIn(username.trim().toLowerCase(), password);
    if (!session) return NextResponse.json({ error: "User name or password is wrong" }, { status: 401 });

    const response = new NextResponse(null, { status: 204 });
    response.cookies.set(SESSION_COOKIE, session.idToken, {
      httpOnly: true,
      sameSite: "lax",
      secure: new URL(request.url).protocol === "https:",
      maxAge: session.expiresIn,
      path: "/",
    });
    return response;
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 502 });
  }
}
