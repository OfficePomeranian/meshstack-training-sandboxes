import "server-only";
import { CognitoIdentityProviderClient, InitiateAuthCommand } from "@aws-sdk/client-cognito-identity-provider";
import { CognitoJwtVerifier } from "aws-jwt-verify";
import { cookies } from "next/headers";

export const SESSION_COOKIE = "trainee-session";

function env(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`${name} is not set`);
  return value;
}

export type Trainee = { username: string; name: string };

let verifier: ReturnType<typeof CognitoJwtVerifier.create<{ userPoolId: string; tokenUse: "id"; clientId: string }>>;

function idTokenVerifier() {
  verifier ??= CognitoJwtVerifier.create({
    userPoolId: env("COGNITO_USER_POOL_ID"),
    tokenUse: "id",
    clientId: env("COGNITO_CLIENT_ID"),
  });
  return verifier;
}

/** Signs in with Cognito and returns the ID token, or null when user name or password is wrong. */
export async function signIn(username: string, password: string): Promise<{ idToken: string; expiresIn: number } | null> {
  const cognito = new CognitoIdentityProviderClient({ region: env("COGNITO_REGION") });
  try {
    const { AuthenticationResult } = await cognito.send(
      new InitiateAuthCommand({
        AuthFlow: "USER_PASSWORD_AUTH",
        ClientId: env("COGNITO_CLIENT_ID"),
        AuthParameters: { USERNAME: username, PASSWORD: password },
      }),
    );
    if (!AuthenticationResult?.IdToken) return null;
    return { idToken: AuthenticationResult.IdToken, expiresIn: AuthenticationResult.ExpiresIn ?? 3600 };
  } catch (error) {
    if ((error as Error).name === "NotAuthorizedException" || (error as Error).name === "UserNotFoundException") return null;
    throw error;
  }
}

/** The signed-in trainee from the session cookie, or null. */
export async function currentTrainee(): Promise<Trainee | null> {
  const token = (await cookies()).get(SESSION_COOKIE)?.value;
  if (!token) return null;
  try {
    const payload = await idTokenVerifier().verify(token);
    const username = String(payload["cognito:username"]);
    return { username, name: typeof payload.name === "string" ? payload.name : username };
  } catch {
    return null;
  }
}
