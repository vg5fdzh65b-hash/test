import type { Metadata } from "next";
import { Footer, Header, PageIntro } from "../site-chrome";

export const metadata: Metadata = {
  title: "Accessibility · Closer",
  description: "Accessibility support information for Closer on iPhone, iPad, and Apple Watch.",
};

const support = [
  {
    device: "iPhone and iPad",
    features: [
      "VoiceOver: common journeys can be explored with the screen reader.",
      "Differentiate Without Color: labels and symbols accompany important states and actions.",
    ],
  },
  {
    device: "Apple Watch",
    features: [
      "VoiceOver: the daily journey, Psalm, and prayer moment can be read with Apple’s screen reader.",
    ],
  },
];

export default function AccessibilityPage() {
  return (
    <div className="site-shell">
      <Header />
      <main>
        <PageIntro
          eyebrow="Accessibility"
          title="A calm journey should be open to everyone."
          lead="Closer supports everyday use with assistive technologies on iPhone, iPad, and Apple Watch. This page describes the support currently available in version 1.0."
        />

        <section className="content-wrap wrap">
          <div className="contact-callout">
            <div>
              <p className="eyebrow">Our approach</p>
              <h2>Clear language, meaningful labels, no pressure.</h2>
              <p>
                Closer is designed for gentle daily reflection. It does not use streaks,
                spiritual scores, or countdown pressure. Private reflections remain on your device.
              </p>
            </div>
            <span aria-hidden="true">◌</span>
          </div>

          <div className="faq-list" aria-label="Supported accessibility features">
            {support.map((item) => (
              <details key={item.device} open>
                <summary>{item.device}</summary>
                <ul>
                  {item.features.map((feature) => (
                    <li key={feature}>{feature}</li>
                  ))}
                </ul>
              </details>
            ))}
          </div>

          <section className="language-note" lang="de">
            <p className="eyebrow">Deutsch</p>
            <h2>Bedienungshilfen in Closer</h2>
            <p>
              Auf iPhone und iPad unterstützt Closer VoiceOver sowie die Option
              „Nicht nur durch Farben differenzieren“. Auf der Apple Watch wird
              VoiceOver für die tägliche Journey, den Psalm und den Gebetsmoment unterstützt.
              Wir veröffentlichen nur Funktionen als unterstützt, die wir für die häufigen
              Aufgaben der App geprüft haben.
            </p>
            <p>
              Wenn du auf ein Problem stößt, sende bitte Beta-Feedback über TestFlight
              und füge keine privaten Reflexions- oder Gebetstexte bei.
            </p>
          </section>
        </section>
      </main>
      <Footer />
    </div>
  );
}
