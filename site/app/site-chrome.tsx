import Image from "next/image";
import Link from "next/link";

const appStoreUrl =
  "https://apps.apple.com/app/closer-daily-journey-with-god/id6797621396";

export function Header() {
  return (
    <header className="topbar">
      <div className="wrap topbar-inner">
        <Link className="brand" href="/" aria-label="Closer home">
          <Image src="/brand/closer-icon.png" alt="" width={42} height={42} unoptimized />
          <span>
            <strong>Closer</strong>
            <small>A Daily Journey with God</small>
          </span>
        </Link>
        <nav aria-label="Primary navigation">
          <a href={appStoreUrl}>Download</a>
          <Link href="/support">Support</Link>
          <Link href="/accessibility">Accessibility</Link>
          <Link href="/privacy">Privacy</Link>
        </nav>
      </div>
    </header>
  );
}

export function Footer() {
  return (
    <footer className="footer">
      <div className="wrap footer-inner">
        <div>
          <strong>Closer</strong>
          <p>Helping people grow closer to God, one day at a time.</p>
        </div>
        <nav aria-label="Footer navigation">
          <a href={appStoreUrl}>Download</a>
          <Link href="/support">Support</Link>
          <Link href="/accessibility">Accessibility</Link>
          <Link href="/privacy">Privacy</Link>
        </nav>
        <p className="copyright">© 2026 Closer</p>
      </div>
    </footer>
  );
}

export function PageIntro({
  eyebrow,
  title,
  lead,
}: {
  eyebrow: string;
  title: string;
  lead: string;
}) {
  return (
    <section className="page-intro wrap">
      <p className="eyebrow">{eyebrow}</p>
      <h1>{title}</h1>
      <p>{lead}</p>
    </section>
  );
}
