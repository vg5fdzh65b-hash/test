# Closer Support & Privacy Site

Official public-information site for **Closer – A Daily Journey with God**.

## Routes

- `/` – product introduction and resource links
- `/support` – TestFlight support and frequently asked questions
- `/privacy` – English and German privacy policy

The site deliberately has no accounts, forms, analytics, advertising, cookies,
or persistent storage. The production project is configured in
`.openai/hosting.json`.

## Development

Requires Node.js `>=22.13.0`.

```bash
npm install
npm run dev
npm test
```

The brand imagery is shared with the native iOS app. Update privacy and support
copy whenever the app adds data collection, cloud synchronization, payments,
donations, or a new external service.
