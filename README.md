# oauth-callback-handling

Local setup for nine open-source alternatives to paid tools. The apps themselves are not stored here:
`_setup/init.sh` clones them at the commits that were tested and generates local secrets.

Needs Docker with Compose, git and openssl. The images take roughly 30 GB of disk.

```bash
_setup/init.sh
```

```bash
_setup/apps.sh up openseo calcom
```

`apps.sh` takes `up`, `down` or `ps`, then app names. With no names it acts on all seven Docker apps.

| App | Replaces | `apps.sh` name | Address | Notes |
|---|---|---|---|---|
| [OpenSEO](https://github.com/every-app/open-seo) | SEMrush | `openseo` | http://localhost:3001 | SEO data needs a DataForSEO key in `open-seo/.env`. First start builds for a few minutes |
| [OpenProject](https://github.com/opf/openproject) | Asana | `openproject` | http://localhost:8080 | First start seeds the database for a few minutes |
| [Chatwoot](https://github.com/chatwoot/chatwoot) | Intercom | `chatwoot` | http://localhost:3020 | Create the admin account on first visit |
| [Cal.com](https://github.com/calcom/cal.com) | Calendly | `calcom` | http://localhost:3030 | Create the admin account on first visit |
| [Cap](https://github.com/CapSoftware/Cap) | Loom | `cap` | http://localhost:3040 | Recording uses the Cap desktop app |
| [AppFlowy](https://github.com/AppFlowy-IO/AppFlowy) | Notion | `appflowy` | http://localhost:8090 | Admin is `admin@example.com`; password is `GOTRUE_ADMIN_PASSWORD` in `appflowy-cloud/.env` |
| [VoiceStudio](https://github.com/debpalash/VoiceStudio) | ElevenLabs | `voicestudio` | http://localhost:3900 | CPU mode; voice generation not tested |
| [Open-Higgsfield](https://github.com/wide-trace/open-higgsfield) | Higgsfield | none | http://localhost:3010 | Node app, see below. Needs a platform API key |
| [OpenWhispr](https://github.com/OpenWhispr/openwhispr/releases) | Wispr Flow | none | desktop app | Tested with the 1.12.7 `.deb` |

Open-Higgsfield:

```bash
cd open-higgsfield && pnpm install --frozen-lockfile && pnpm build && pnpm exec next start -H 127.0.0.1 -p 3010
```

`_setup/*.yml` are Compose overrides: they move ports so the apps can run side by side, and turn off
AppFlowy's import worker, which crashes on hosts without IPv6 (see `_setup/appflowy.yml`).
Tested on Linux x86_64 only. The Docker images are not pinned, apart from a few set by the projects.
