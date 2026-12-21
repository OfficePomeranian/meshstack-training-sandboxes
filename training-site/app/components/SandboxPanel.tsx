"use client";

import { useCallback, useEffect, useState } from "react";
import type { Sandbox } from "@/lib/meshstack";

const STORAGE_KEY = "lab-sandbox-uuid";
const POLL_MS = 5000;

function traineeName() {
  return `t-${Math.random().toString(36).slice(2, 8)}`;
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

export default function SandboxPanel({ lab }: { lab: string }) {
  const [uuid, setUuid] = useState<string | null>(null);
  const [sandbox, setSandbox] = useState<Sandbox | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [now, setNow] = useState(Date.now());

  useEffect(() => setUuid(localStorage.getItem(STORAGE_KEY)), []);

  const reset = useCallback(() => {
    localStorage.removeItem(STORAGE_KEY);
    setUuid(null);
    setSandbox(null);
    setShowPassword(false);
  }, []);

  useEffect(() => {
    if (!uuid) return;
    let stopped = false;
    const poll = async () => {
      const response = await fetch(`/api/sandboxes/${uuid}`);
      const body = await response.json();
      if (stopped) return;
      if (!response.ok) return setError(body.error);
      setError(null);
      if (body.state === "deleted") return reset();
      setSandbox(body);
    };
    poll();
    const timer = setInterval(poll, POLL_MS);
    return () => {
      stopped = true;
      clearInterval(timer);
    };
  }, [uuid, reset]);

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, []);

  async function start() {
    setBusy(true);
    setError(null);
    const response = await fetch("/api/sandboxes", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name: traineeName(), lab }),
    });
    const body = await response.json();
    setBusy(false);
    if (!response.ok) return setError(body.error);
    localStorage.setItem(STORAGE_KEY, body.uuid);
    setSandbox(body);
    setUuid(body.uuid);
  }

  // The tab opens on the click itself, before the link exists, so the browser does not block it as a popup.
  async function openConsole(destination?: string) {
    const tab = window.open("about:blank", "_blank");
    const response = await fetch(`/api/sandboxes/${uuid}/console`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(destination ? { destination } : {}),
    });
    const body = await response.json();
    if (!response.ok) {
      tab?.close();
      return setError(body.error);
    }
    if (tab) tab.location.href = body.url;
    else window.location.href = body.url;
  }

  async function end() {
    if (!uuid || !confirm("End the lab? Your sandbox account and everything in it will be deleted.")) return;
    setBusy(true);
    const response = await fetch(`/api/sandboxes/${uuid}`, { method: "DELETE" });
    setBusy(false);
    if (!response.ok) return setError((await response.json()).error);
    setSandbox((s) => (s ? { ...s, state: "deleting" } : s));
  }

  return (
    <aside className="panel">
      <h2>Your lab environment</h2>

      {!uuid && (
        <>
          <p>Get your own AWS account for this lab, with a login and the lab files ready to go.</p>
          <button className="primary" onClick={start} disabled={busy}>
            {busy ? "Requesting…" : "Start lab environment"}
          </button>
        </>
      )}

      {uuid && !sandbox && !error && <p className="muted">Loading…</p>}

      {sandbox?.state === "provisioning" && (
        <>
          <p className="status provisioning">Setting up your AWS account…</p>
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
                <code>{sandbox.access.accountId}</code> <Copy value={sandbox.access.accountId} />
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
    </aside>
  );
}
