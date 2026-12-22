# fmarslan.com project initialization

Read this file and `docs/DEPLOYMENT.md` before changing or publishing the blog. For article preparation, use the repository's `.codex/skills/prepare-blog-post/SKILL.md`.

## Source and production

- The canonical GitHub source repository is `fmarslan/fmarslan.github.io`, branch `main`. Commit and push authorized source changes there.
- GitHub Pages also builds `main`, but the public custom domain `https://fmarslan.com` is hosted by the existing public ChatGPT Sites project on Cloudflare. Its project ID is declared in `.openai/hosting.json`.
- A successful GitHub Pages workflow does not update the Sites deployment. A publication is complete when the GitHub commit is pushed, the existing Sites source is updated, the Sites version is deployed, and the affected URLs on `https://fmarslan.com` have been verified.

## Initialize and publish

1. Check the GitHub worktree and remote head. Preserve unrelated work and keep drafts unpublished until authorized.
2. Read the Sites hosting manifest and inspect the existing Site via the Sites tools. Preserve the project ID, public audience, custom domain, and Worker routing.
3. Use the existing Jekyll development workflow. Run `bundle exec jekyll build`, `bundle exec ruby scripts/audit_seo.rb _site`, and the repository's Node tests.
4. For an authorized publication, commit and push the source to GitHub. Open the existing Sites source with its supported source workflow, synchronize the intended changes, rebuild Jekyll and run `npm run build` to package `dist/server/index.js` and `dist/client/`.
5. Save and deploy the verified Sites source version on the existing public project. Never create a replacement Site or change DNS or audience as part of article publication.
6. Confirm the GitHub commit, successful Sites deployment, and HTTP 200 on the exact canonical public URLs. Verify article language links and the expected content. Report any incomplete verification.

The GitHub repository should contain source files and required original and optimized assets. Generated `_site` and `dist` belong to the separate Sites build workflow.
