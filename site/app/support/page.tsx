import type { Metadata } from "next";
import { Footer, Header, PageIntro } from "../site-chrome";

export const metadata: Metadata = {
  title: "Support · Closer",
  description: "Official support and frequently asked questions for Closer – A Daily Journey with God.",
};

const questions = [
  {
    q: "Where is my journal stored?",
    a: "Your optional reflections, progress, feedback, saved Psalms and general prayer focuses are stored locally on your iPhone or iPad. Closer does not require an account and does not upload journal or prayer text.",
  },
  {
    q: "How do I delete my data?",
    a: "Open Settings in Closer, choose “Delete all local data” and confirm. This removes journey progress, reflections, feedback, preferences, saved Psalms and prayer focuses from the device.",
  },
  {
    q: "Why did my reminder not appear?",
    a: "Check that reminders are enabled in Closer and that notifications are allowed under iOS Settings › Notifications › Closer. Focus modes may deliver notifications quietly or later.",
  },
  {
    q: "What is synchronized with Apple Watch?",
    a: "The public daily journey, Psalm, completion status and recent moment count can be exchanged directly between paired Apple devices. Private reflection text is never sent to the Watch.",
  },
  {
    q: "Does Closer store names or written prayers?",
    a: "No. Prayer focuses are limited to general themes such as gratitude, peace or healing. Closer does not provide a field for names, written prayers or personal prayer notes.",
  },
  {
    q: "Is the Psalm of the Day an official Mass text?",
    a: "No. It is a seasonally curated public-domain excerpt shaped by the Christian year. Catholic Mode displays the lectionary cycle, but the excerpt is not presented as the official responsorial Psalm for a particular Mass.",
  },
  {
    q: "How can I report a problem during TestFlight?",
    a: "Open TestFlight, select Closer and choose “Send Beta Feedback”. A screenshot and short description help us reproduce the issue. Please do not include private journal text.",
  },
];

export default function SupportPage() {
  return (
    <div className="site-shell">
      <Header />
      <main>
        <PageIntro
          eyebrow="Closer Support"
          title="How can we help?"
          lead="Official help for Closer on iPhone, iPad and Apple Watch. During the beta, the fastest support channel is Send Beta Feedback in TestFlight."
        />

        <section className="content-wrap wrap">
          <div className="contact-callout">
            <div>
              <p className="eyebrow">TestFlight beta</p>
              <h2>Send feedback securely through TestFlight</h2>
              <p>
                This attaches the right build information without exposing your
                reflections. Open TestFlight, select Closer, then choose “Send Beta
                Feedback”. Please do not include journal or prayer text.
              </p>
            </div>
            <span aria-hidden="true">↗</span>
          </div>

          <div className="faq-list">
            {questions.map((item) => (
              <details key={item.q}>
                <summary>{item.q}</summary>
                <p>{item.a}</p>
              </details>
            ))}
          </div>

          <section className="language-note" lang="de">
            <p className="eyebrow">Deutsch</p>
            <h2>Hilfe während der TestFlight-Phase</h2>
            <p>
              Öffne TestFlight, wähle Closer und tippe auf „Beta-Feedback senden“.
              Fortschritt, Reflexionen, gemerkte Psalmen und allgemeine
              Gebetsfokusse bleiben lokal auf deinem Gerät. Bitte füge einem
              Fehlerbericht keine privaten Tagebuch- oder Gebetstexte hinzu.
            </p>
          </section>
        </section>
      </main>
      <Footer />
    </div>
  );
}
