import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Polar Bear Cycling League — 2027",
  description: "A Bowdoin-inspired fantasy cycling league.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
