import type { Metadata } from "next";
import { Cormorant_Garamond, Inter } from "next/font/google";
import { headers } from "next/headers";
import "./globals.css";

const sans = Inter({
  variable: "--font-sans",
  subsets: ["latin"],
});

const serif = Cormorant_Garamond({
  variable: "--font-serif",
  subsets: ["latin"],
  weight: ["500", "600", "700"],
});

export async function generateMetadata(): Promise<Metadata> {
  const requestHeaders = await headers();
  const host = requestHeaders.get("x-forwarded-host") ?? requestHeaders.get("host") ?? "localhost:3000";
  const protocol = requestHeaders.get("x-forwarded-proto") ?? (host.startsWith("localhost") ? "http" : "https");
  const origin = `${protocol}://${host}`;
  const description =
    "A calm daily journey with Scripture, reflection and prayer, shaped by the Christian year.";

  return {
    metadataBase: new URL(origin),
    title: {
      default: "Closer · A Daily Journey with God",
      template: "%s",
    },
    description,
    icons: {
      icon: "/brand/closer-icon.png",
      apple: "/brand/closer-icon.png",
    },
    openGraph: {
      title: "Closer · A Daily Journey with God",
      description,
      images: [{ url: new URL("/og.png", origin).toString(), width: 1200, height: 630 }],
      type: "website",
    },
    twitter: {
      card: "summary_large_image",
      title: "Closer · A Daily Journey with God",
      description,
      images: [new URL("/og.png", origin).toString()],
    },
    other: {
      "apple-itunes-app": "app-id=6797621396",
    },
  };
}

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body className={`${sans.variable} ${serif.variable}`}>{children}</body>
    </html>
  );
}
