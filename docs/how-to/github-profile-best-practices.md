# GitHub Profile Best Practices

Guide for maintaining the [susanavenda](https://github.com/susanavenda) profile and [repositories page](https://github.com/susanavenda?tab=repositories).

---

## Profile README (optional)

**Location:** Create repo `susanavenda/susanavenda` with README.md. Edit locally, push to that repo.

### Principles (per [GitHub Docs](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-github-profile/customizing-your-profile/managing-your-profile-readme))

1. **Short intro first** — Visitors scan; put value proposition in the first 1–2 lines.
2. **Clear headings** — Use `##` for sections; keep hierarchy logical.
3. **Descriptive links** — Avoid "click here"; use link text that explains the destination.
4. **Scannable layout** — Tables and `<details>` for long lists.
5. **Featured projects** — Highlight 3–6 main repos at the top.
6. **Contact/links** — Portfolio, repos list, or other key links.

### Structure

```
## Intro (1-2 lines)
## Featured (top 4-6 repos)
## Full index (<details> for Hub, Services, Libs)
## Links
```

### Accessibility

- Use plain language.
- Add alt text for images.
- Use emoji sparingly, only when they clarify meaning.

---

## Pinned Repositories

GitHub allows **6 pins** on the profile. Recommended order:

1. **devops-architecture-implementation** — Hub (services in services/)
2. **devops-libs** — Terraform, workflows, Ansible
3. **professional-portfolio** — Personal site

**How to pin:** Profile → Customize your pins → Select repos → Save.

---

## Repository Descriptions

- Keep under **350 characters** (GitHub limit).
- Use consistent tone and structure.
- Services live in the hub at `services/`.

---

## Topics

- Use **5–7 topics** per repo.
- Prefer specific over generic (e.g. `opentelemetry` over just `observability`).
- Run `./scripts/update-github-repos.sh` to sync descriptions and topics.

---

## Sync Flow

1. Update `.profile-readme/README.md` locally.
2. `cd .profile-readme && git add README.md && git commit -m "..." && git push`
3. Pin repos via profile UI.
4. Run `./scripts/update-github-repos.sh` for repo metadata.
