# How the Internet Works — 10-minute animated explainer

Code-generated vertical explainer using Remotion, React and TypeScript.

- 1080 × 1920 (9:16), 30 FPS
- Exactly 10 minutes / 18,000 frames
- MP4 rendered by GitHub Actions
- React, SVG and CSS visuals; no stock footage

## Run locally
```bash
npm install
npm run dev
npm run render
```

The video is currently a silent visual render. A full narration script is included at `public/narration.txt`. Add a generated voice track as `public/voiceover.mp3` and integrate it with Remotion's Audio component for spoken narration.

## GitHub Actions
Push changes under `how-the-internet-works/**` or manually run the "Render Internet Explainer" workflow. The MP4 is uploaded as the `internet-explainer-mp4` artifact for 14 days.

## Customize
Edit `src/InternetExplainer.tsx`. The `secs` array controls chapter durations and totals 600 seconds.

## Accuracy
This is a simplified teaching model. Real networks may use IPv4 or IPv6, TCP or QUIC, DNS caching, NAT, load balancers and CDNs. HTTPS uses TLS; DNS does not itself establish the web connection.