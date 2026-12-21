import type { Metadata } from "next";
import "./globals.css";
import { currentTrainee } from "@/lib/auth";
import SignOut from "./components/SignOut";

export const metadata: Metadata = {
  title: "Skyline Cloud Academy",
  description: "Mock training site that orders lab sandboxes through the meshStack API",
};

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const trainee = await currentTrainee();
  return (
    <html lang="en">
      <body>
        <header className="topbar">
          <span className="brand">Skyline Cloud Academy</span>
          {trainee && (
            <nav>
              <span>My courses</span>
              <span>{trainee.name}</span>
              <SignOut />
            </nav>
          )}
        </header>
        {children}
      </body>
    </html>
  );
}
