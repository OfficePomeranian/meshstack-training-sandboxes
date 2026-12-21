import "server-only";
import { GetFederationTokenCommand, STSClient } from "@aws-sdk/client-sts";

const FEDERATION = "https://signin.aws.amazon.com/federation";
const SESSION_SECONDS = 12 * 60 * 60;

// Without a session policy a federated session has no permissions. This one grants everything, so
// the session gets exactly the rights of the trainee's IAM user.
const SESSION_POLICY = JSON.stringify({
  Version: "2012-10-17",
  Statement: [{ Effect: "Allow", Action: "*", Resource: "*" }],
});

/**
 * Turns the trainee's access key into an AWS Console link that signs in without a password.
 * See https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_enable-console-custom-url.html
 * The link must be opened within 15 minutes.
 */
export async function consoleSignInLink(
  key: { accessKeyId: string; secretAccessKey: string },
  destination: string,
  issuer: string,
): Promise<string> {
  const sts = new STSClient({ region: "us-east-1", credentials: key });
  const { Credentials } = await sts.send(
    new GetFederationTokenCommand({ Name: "trainee", DurationSeconds: SESSION_SECONDS, Policy: SESSION_POLICY }),
  );
  if (!Credentials) throw new Error("AWS returned no federation credentials");

  const session = JSON.stringify({
    sessionId: Credentials.AccessKeyId,
    sessionKey: Credentials.SecretAccessKey,
    sessionToken: Credentials.SessionToken,
  });
  const tokenResponse = await fetch(`${FEDERATION}?Action=getSigninToken&SessionType=json&Session=${encodeURIComponent(session)}`, {
    cache: "no-store",
  });
  if (!tokenResponse.ok) throw new Error(`AWS federation endpoint answered HTTP ${tokenResponse.status}`);
  const { SigninToken } = (await tokenResponse.json()) as { SigninToken: string };

  const login = new URLSearchParams({ Action: "login", Issuer: issuer, Destination: destination, SigninToken });
  return `${FEDERATION}?${login}`;
}
