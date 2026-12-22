# Deployment

## Hosting and source

The canonical source is [fmarslan/fmarslan.github.io](https://github.com/fmarslan/fmarslan.github.io), branch `main`. GitHub Pages builds that branch from the repository root.

The public domain [fmarslan.com](https://fmarslan.com) is served by the existing public ChatGPT Sites project using Cloudflare hosting. The Site's identity is recorded in `.openai/hosting.json`. Its source repository and deployment are separate from GitHub Pages. A successful GitHub Pages deployment alone does not publish an update to the custom domain.

## Publication workflow

1. Check the GitHub and Sites source states. Prepare the article pair, original and optimized assets, and metadata. Keep draft flags until publication is authorized.
2. Run `bundle exec jekyll build`, `bundle exec ruby scripts/audit_seo.rb _site`, `node --test tests/language-suggestion.test.cjs`, and `npm run test:hosting`.
3. Commit the intended source changes to GitHub and push to `main`.
4. Open the existing Sites source using its supported source workflow and a current write credential. Synchronize the intended source changes while preserving any Site-specific configuration and unrelated changes.
5. Build Jekyll in the Sites checkout. Run `npm run build` to package the Worker and its assets. The builds produce `dist/server/index.js`, `dist/client/`, and `dist/.openai/hosting.json`.
6. Use the Sites source helper to commit/push and package the exact build. Save the archive-backed version and deploy it using the existing public audience. Wait for successful deployment.
7. Verify the affected canonical URLs on `https://fmarslan.com`, the expected article contents, language alternatives, and sitemap. If the custom domain still serves the old version, check the Sites deployment before troubleshooting the CDN.

Preserve the existing `CNAME`, canonical URLs, sitemap, RSS feed, custom domain, and Worker routing. No production container image or Kubernetes resources are required.
