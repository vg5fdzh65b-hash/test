import Image from "next/image";
import Link from "next/link";
import { Footer, Header } from "./site-chrome";

export default function Home() {
  return (
    <div className="site-shell">
      <Header />
      <main>
        <section className="hero wrap">
          <div className="hero-copy">
            <p className="eyebrow">Closer · A Daily Journey with God</p>
            <h1>A quiet place for your daily journey with God.</h1>
            <p className="hero-lede">
              Scripture, reflection and prayer shaped by the Christian year —
              thoughtfully designed for iPhone, iPad and Apple Watch.
            </p>
            <div className="hero-actions">
              <Link className="primary-link" href="/support">
                Get support
              </Link>
              <Link className="secondary-link" href="/privacy">
                Privacy policy
              </Link>
            </div>
          </div>
          <div className="hero-visual" aria-label="A sunlit path through olive trees">
            <Image
              src="/brand/season-ordinary.jpg"
              alt="A peaceful sunlit path through a green landscape"
              fill
              priority
              unoptimized
              sizes="(max-width: 800px) 100vw, 46vw"
            />
            <div className="hero-overlay">
              <span>Ordinary Time</span>
              <strong>Growth &amp; faithfulness</strong>
            </div>
          </div>
        </section>

        <section className="promise wrap" aria-labelledby="promise-title">
          <div>
            <p className="eyebrow">Our promise</p>
            <h2 id="promise-title">Faith without pressure.</h2>
          </div>
          <p>
            Closer supports a gentle rhythm, never a spiritual score. There are
            no lost streaks, no advertising profiles and no requirement to create
            an account. Your private reflections stay on your device.
          </p>
        </section>

        <section className="resource-grid wrap" aria-label="Closer resources">
          <Link className="resource-card support-card" href="/support">
            <span className="card-icon" aria-hidden="true">?</span>
            <div>
              <p className="eyebrow">Help &amp; FAQ</p>
              <h2>Closer Support</h2>
              <p>Answers for journeys, reminders, saved Psalms and Apple Watch.</p>
            </div>
            <span className="arrow" aria-hidden="true">→</span>
          </Link>
          <Link className="resource-card privacy-card" href="/privacy">
            <span className="card-icon" aria-hidden="true">✓</span>
            <div>
              <p className="eyebrow">Local by design</p>
              <h2>Privacy</h2>
              <p>See exactly what Closer stores and what never leaves your devices.</p>
            </div>
            <span className="arrow" aria-hidden="true">→</span>
          </Link>
        </section>

        <section className="scripture-band">
          <div className="wrap scripture-inner">
            <Image
              className="band-icon"
              src="/brand/closer-icon.png"
              alt="Closer app icon"
              width={92}
              height={92}
              unoptimized
            />
            <blockquote>
              “The LORD is my light and my salvation. Whom shall I fear?”
              <cite>Psalm 27 · World English Bible</cite>
            </blockquote>
          </div>
        </section>
      </main>
      <Footer />
    </div>
  );
}
