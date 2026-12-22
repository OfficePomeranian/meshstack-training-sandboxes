"use client";

import { useCallback, useEffect, useState } from "react";
import { CLOUDS, type Cloud } from "@/lib/clouds";
import type { Sandbox } from "@/lib/meshstack";

const POLL_MS = 5000;

// AWS refuses a sign-in link while the browser still has another trainee's console session, and its
// sign-out does not redirect to a sign-in link. So the new tab signs out first, then gets the link.
const AWS_SIGN_OUT = "https://signin.aws.amazon.com/oauth?Action=logout";
const SIGN_OUT_TIMEOUT_MS = 8000;

/** Waits until the tab has loaded AWS's page after the sign-out: from then on its address is off limits to us. */
async function signedOut(tab: Window) {
  const deadline = Date.now() + SIGN_OUT_TIMEOUT_MS;
  while (Date.now() < deadline && !tab.closed) {
    try {
      void tab.location.href;
    } catch {
      return;
    }
    await new Promise((resolve) => setTimeout(resolve, 100));
  }
}

function elapsed(since?: string, now = Date.now()) {
  if (!since) return "";
  const seconds = Math.max(0, Math.floor((now - Date.parse(since)) / 1000));
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
}

function Copy({ value }: { value: string }) {
  const [copied, setCopied] = useState(false);
  return (
    <button
      className="link"
      onClick={async () => {
        await navigator.clipboard.writeText(value);
        setCopied(true);
        setTimeout(() => setCopied(false), 1500);
      }}
    >
      {copied ? "Copied" : "Copy"}
    </button>
  );
}

export default function SandboxPanel({ lab, clouds }: { lab: string; clouds: Cloud[] }) {
  const [cloud, setCloud] = useState<Cloud>(clouds[0]);
  return (
    <aside className="panel">
      <h2>Your lab environment</h2>
      {clouds.length > 1 && (
        <div className="clouds">
          {clouds.map((c) => (
            <button key={c} aria-pressed={c === cloud} onClick={() => setCloud(c)}>
              {CLOUDS[c].label}
            </button>
          ))}
        </div>
      )}
      <CloudSandbox key={cloud} cloud={cloud} lab={lab} />
    </aside>
  );
}

function CloudSandbox({ cloud, lab }: { cloud: Cloud; lab: string }) {
  const { label, tenant } = CLOUDS[cloud];
  const [loaded, setLoaded] = useState(false);
  const [sandbox, setSandbox] = useState<Sandbox | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [now, setNow] = useState(Date.now());

  // The server knows the signed-in trainee's sandbox, so a reload or another browser shows the same one.
  const refresh = useCallback(async () => {
    const response = await fetch(`/api/sandbox?cloud=${cloud}`);
    if (response.status === 401) return window.location.reload();
    const body = await response.json();
    if (!response.ok) return setError(body.error);
    setError(null);
    setSandbox(body && body.state !== "deleted" ? body : null);
    setLoaded(true);
  }, [cloud]);

  useEffect(() => {
    refresh();
    const timer = setInterval(refresh, POLL_MS);
    return () => clearInterval(timer);
  }, [refresh]);

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, []);

  async function start() {
    setBusy(true);
    setError(null);
    const response = await fetch(`/api/sandbox?cloud=${cloud}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ lab }),
    });
    const body = await response.json();
    setBusy(false);
    if (!response.ok) return setError(body.error);
    setSandbox(body);
  }

  // The tab opens on the click itself, before the link exists, so the browser does not block it as a popup.
  async function openConsole(destination?: string) {
    const tab = window.open(AWS_SIGN_OUT, "_blank");
    const [response] = await Promise.all([
      fetch("/api/sandbox/console", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(destination ? { destination } : {}),
      }),
      tab && signedOut(tab),
    ]);
    const body = await response.json();
    if (!response.ok) {
      tab?.close();
      return setError(body.error);
    }
    if (tab) tab.location.href = body.url;
    else window.location.href = body.url;
  }

  async function end() {
    if (!confirm(`End the lab? Your ${tenant} and everything in it will be deleted.`)) return;
    setBusy(true);
    const response = await fetch(`/api/sandbox?cloud=${cloud}`, { method: "DELETE" });
    setBusy(false);
    if (!response.ok) return setError((await response.json()).error);
    setSandbox((s) => (s ? { ...s, state: "deleting" } : s));
  }

  return (
    <>
      {loaded && !sandbox && (
        <>
          <p>
            {cloud === "aws"
              ? "Get your own AWS account for this lab, with a login and the lab files ready to go."
              : `Get your own ${tenant} to practise in.`}
          </p>
          <button className="primary" onClick={start} disabled={busy}>
            {busy ? "Requesting…" : "Start lab environment"}
          </button>
        </>
      )}

      {!loaded && !error && <p className="muted">Loading…</p>}

      {sandbox?.state === "provisioning" && (
        <>
          <p className="status provisioning">Setting up your {tenant}…</p>
          <p className="timer">{elapsed(sandbox.createdAt, now)}</p>
          <p className="muted">This usually takes a few minutes. Read the introduction while you wait.</p>
        </>
      )}

      {sandbox?.state === "ready" && sandbox.access && (
        <>
          <p className="status ready">Ready</p>
          {sandbox.access.oneClick ? (
            <>
              <button className="primary" onClick={() => openConsole()}>
                Open AWS Console
              </button>
              <button className="link left" onClick={() => openConsole(sandbox.access!.bucketUrl)}>
                Open the lab files in S3 →
              </button>
            </>
          ) : (
            <>
              <a className="primary button" href={sandbox.access.signInUrl} target="_blank" rel="noreferrer">
                Open AWS Console
              </a>
              <a href={sandbox.access.bucketUrl} target="_blank" rel="noreferrer">
                Open the lab files in S3 →
              </a>
            </>
          )}
          <details open={!sandbox.access.oneClick}>
            <summary className="muted">Account and password</summary>
            <dl>
              <dt>Account</dt>
              <dd>
                <code>{sandbox.tenantId}</code> <Copy value={sandbox.tenantId ?? ""} />
              </dd>
              <dt>User name</dt>
              <dd>
                <code>{sandbox.access.username}</code> <Copy value={sandbox.access.username} />
              </dd>
              <dt>Password</dt>
              <dd>
                <code>{showPassword ? sandbox.access.password : "••••••••••••"}</code>{" "}
                <button className="link" onClick={() => setShowPassword((v) => !v)}>
                  {showPassword ? "Hide" : "Show"}
                </button>{" "}
                <Copy value={sandbox.access.password} />
              </dd>
            </dl>
          </details>
          <button className="danger" onClick={end} disabled={busy}>
            End lab
          </button>
        </>
      )}

      {sandbox?.state === "ready" && !sandbox.access && (
        <>
          <p className="status ready">Ready</p>
          <dl>
            <dt>{tenant}</dt>
            <dd>
              <code>{sandbox.tenantId}</code> <Copy value={sandbox.tenantId ?? ""} />
            </dd>
          </dl>
          <p className="muted">Signing in to {label} from here is not available yet.</p>
          <button className="danger" onClick={end} disabled={busy}>
            End lab
          </button>
        </>
      )}

      {sandbox?.state === "deleting" && <p className="status provisioning">Cleaning up your sandbox…</p>}

      {(sandbox?.state === "failed" || sandbox?.state === "waiting") && (
        <>
          <p className="status failed">
            {sandbox.state === "failed" ? "Something went wrong with your lab." : "Your lab is waiting for the platform team."}
          </p>
          <p className="muted">
            Building block {sandbox.uuid}: {sandbox.detail}
          </p>
          <button onClick={end} disabled={busy}>
            Remove and start over
          </button>
        </>
      )}

      {error && <p className="error">{error}</p>}
    </>
  );
}
