import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Skyline Cloud Academy",
  description: "Mock training site that orders lab sandboxes through the meshStack API",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <header className="topbar">
          <span className="brand">Skyline Cloud Academy</span>
          <nav>
            <span>My courses</span>
            <span>Alex Trainee</span>
          </nav>
        </header>
        {children}
      </body>
    </html>
  );
}
