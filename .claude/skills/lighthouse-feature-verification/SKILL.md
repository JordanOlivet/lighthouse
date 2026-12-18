---
name: lighthouse-feature-verification
description: Use when verifying a lighthouse change before commit or PR.
category: workflow
---

# Lighthouse feature verification

A lighthouse change is done only when: backend tests pass, the frontend check passes, the feature was exercised against a live backend, and the docs mirror it. Run the steps in order.

1. Backend: from `lighthouse-back/` (solution root), run `dotnet test`. Expect 0 failures. Report pre-existing warnings separately from new ones.
2. Frontend: from `lighthouse-front/`, run `npm run check`. If `npm ci` fails with "Missing ... from lock file", the lockfile is out of sync with `package.json`. Run `npm install --no-package-lock --engine-strict=false` instead, and never commit a regenerated lockfile from that path.
3. Live probe: run `bash scripts/live-probe.sh <scratch-dir> <backend-dir> <compose-dir> <project> <service>` against a throwaway compose stack. It starts the backend on port 5099 (the dev port 5050 stays free), logs in with the dev admin, and prints project, dashboard, and rerun results. Check both the accepted path and the refused path.
4. Teardown: run `docker compose down` in the test stack directory, then confirm the test containers are gone.
5. Docs mirror, before commit: add a bullet to README "Features" and update the matching README section (Configuration or API). Add the subsection to CLAUDE.md "Architecture Overview" and the endpoint to CLAUDE.md "API Endpoints".

Pitfalls:
- Do not make a non-virtual service method `virtual` just to mock it. `SelfUpdateServiceTests.TriggerUpdateAsync_ReturnsError_WhenUpdateAlreadyInProgress` depends on the real, slow `ExecuteComposeCommandAsync`. Move the logic into a pure static helper and test that instead.
- Windows bash has no `python3`. Parse JSON in pipelines with `py -3 -c`.
- A targeted `docker compose up` of a one-shot does not restart its `restart: true` dependents. Confirm restarts by comparing `docker inspect <container> --format '{{.State.StartedAt}}'` before and after the action.
- `git diff` CRLF warnings are line-ending noise, not content changes. Ignore them.
- Loading a project skill bumps `use` in its `.sidecar.json` in the main checkout: an uncommitted change. Keep it out of commits and stage named paths only.
- The live probe of step 3 does not cover a frontend-only layout change. Verify it by DOM measurement at phone and desktop widths, as in `lighthouse-front-responsive-layout`.
