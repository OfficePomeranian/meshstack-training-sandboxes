"use client";

export default function SignOut() {
  return (
    <button
      className="link"
      onClick={async () => {
        await fetch("/api/auth/logout", { method: "POST" });
        window.location.reload();
      }}
    >
      Sign out
    </button>
  );
}
