import type { Metadata } from "next";
import { Footer, Header, PageIntro } from "../site-chrome";

export const metadata: Metadata = {
  title: "Privacy Policy · Closer",
  description: "Privacy policy for Closer – A Daily Journey with God.",
};

export default function PrivacyPage() {
  return (
    <div className="site-shell">
      <Header />
      <main>
        <PageIntro
          eyebrow="Privacy Policy · Updated August 9, 2026"
          title="Your reflections stay yours."
          lead="Closer is designed around local storage, no account and no advertising tracking. The complete policy is available below in English and German."
        />

        <div className="privacy-layout wrap">
          <aside className="privacy-summary" aria-label="Privacy at a glance">
            <p className="eyebrow">At a glance</p>
            <ul>
              <li>No account required</li>
              <li>No advertising tracking</li>
              <li>No journal uploads</li>
              <li>No names or written prayers collected</li>
              <li>Delete local data anytime</li>
              <li>Direct paired-device Watch sync only</li>
            </ul>
          </aside>

          <article className="policy-copy">
            <section lang="en">
              <p className="eyebrow">English</p>
              <h2>Privacy Policy</h2>
              <p>
                Closer stores journey progress, preferences, optional reflections,
                ratings, saved Psalms, general prayer focuses, and interactions
                with curated topics locally on your device. Prayer focuses are
                limited to general themes; Closer does not collect names, written
                prayers, or personal prayer notes. In the current version, this content is not
                transmitted to Closer, its provider, or third parties. The app does
                not use advertising tracking, does not create personal profiles,
                and does not require an account.
              </p>
              <h3>Apple Watch</h3>
              <p>
                When the Apple Watch app is used, only the public daily journey,
                Psalm, completion status, and the number of moments from the last
                seven days are synchronized directly between your paired Apple
                devices. Optional reflection text and prayer focuses are never
                transferred to the Watch.
              </p>
              <h3>External links</h3>
              <p>
                When you voluntarily open an external link, iOS switches to the
                relevant website or app. From that point, the external provider’s
                privacy terms apply, for example YouTube, TikTok, or a linked
                information source. Closer does not pass journal or profile data
                with the link.
              </p>
              <h3>Your choices</h3>
              <p>
                You can delete all locally stored data, including saved Psalms and
                prayer focuses, at any time in Closer Settings. If synchronization, product analytics,
                donations, or subscriptions are introduced in the future, this
                policy will be updated before those features are enabled and any
                required consent will be requested.
              </p>
            </section>

            <hr />

            <section lang="de">
              <p className="eyebrow">Deutsch</p>
              <h2>Datenschutzerklärung</h2>
              <p>
                Closer speichert Journey-Fortschritt, Einstellungen, freiwillige
                Reflexionen, Bewertungen, gemerkte Psalmen, allgemeine
                Gebetsfokusse sowie Interaktionen mit kuratierten Themen lokal auf
                deinem Gerät. Gebetsfokusse sind auf allgemeine Themen begrenzt;
                Closer erfasst keine Namen, ausformulierten Gebete oder persönlichen
                Gebetsnotizen. Diese Inhalte werden in
                der aktuellen Version nicht an Closer, den Anbieter oder Dritte
                übertragen. Die App verwendet kein Werbe-Tracking, erstellt keine
                personenbezogenen Profile und benötigt kein Benutzerkonto.
              </p>
              <h3>Apple Watch</h3>
              <p>
                Bei Nutzung der Apple-Watch-App werden ausschließlich die
                öffentliche Tages-Journey, der Psalm, der Abschlussstatus und die
                Anzahl der Momente der letzten sieben Tage direkt zwischen deinen
                gekoppelten Apple-Geräten synchronisiert. Freiwillige
                Reflexionstexte und Gebetsfokusse werden nie an die Watch übertragen.
              </p>
              <h3>Externe Links</h3>
              <p>
                Öffnest du freiwillig einen externen Link, wechselt iOS zur
                jeweiligen Website oder App. Ab diesem Zeitpunkt gelten die
                Datenschutzbedingungen des externen Anbieters, zum Beispiel
                YouTube, TikTok oder die verlinkte Informationsquelle. Closer
                übermittelt dabei keine Journal- oder Profildaten.
              </p>
              <h3>Deine Wahlmöglichkeiten</h3>
              <p>
                Du kannst sämtliche lokal gespeicherten Daten einschließlich
                gemerkter Psalmen und Gebetsfokusse jederzeit in den
                Closer-Einstellungen löschen.
                Werden künftig Synchronisierung, Produktanalyse, Spenden oder
                Abonnements ergänzt, wird diese Erklärung vor Aktivierung der
                jeweiligen Funktion aktualisiert und erforderliche Zustimmung
                eingeholt.
              </p>
            </section>
          </article>
        </div>
      </main>
      <Footer />
    </div>
  );
}
