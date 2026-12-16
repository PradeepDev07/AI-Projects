# How the Internet Works — 30-minute animated explainer

Code-generated vertical explainer using Remotion, React and TypeScript.

- 1080 × 1920 (9:16), 30 FPS
- Exactly 30 minutes / 54,000 frames
- Female English narration generated automatically with Piper TTS
- No paid TTS API key or external voice subscription required
- MP4 rendered by GitHub Actions and uploaded as an artifact

## Free narration engine

The workflow downloads the open-source Piper voice **en_US-amy-medium**, generates `public/voiceover.wav` from `public/narration.txt`, and adds the WAV track to the Remotion composition. The voice model and generated WAV are build-time assets; they are not committed to the repository.

The voice model is distributed through the Piper voices repository on Hugging Face. Check that repository's model card and license before redistributing generated audio or model files.

## Run locally

Install Node.js 20, Python 3.11, Piper TTS and the same Amy voice model, then run:

```bash
npm install
npm run dev
npm run render
```

## GitHub Actions

Push changes under `how-the-internet-works/**` or manually run **Render Internet Explainer**. The workflow generates narration, type-checks the app, renders the MP4 and uploads it as `internet-explainer-30min-female-narrated` for 14 days.

## Customize

Edit `src/InternetExplainer.tsx` for visuals and chapter timing. Edit `public/narration.txt` for spoken narration. The current script is the initial narration draft; expand it to a full 30-minute spoken script (roughly 3,600–4,200 words at a typical educational narration pace) to avoid extended silent sections after the narration ends.

## Accuracy

This is a simplified teaching model. Real networks may use IPv4 or IPv6, TCP or QUIC, DNS caching, NAT, load balancers and CDNs. HTTPS uses TLS; DNS does not itself establish the web connection.
