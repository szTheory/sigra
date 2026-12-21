---
date: "2026-12-21 10:07"
promoted: false
---

# Storybook review — batch 3 feedback (owner, live review of http://127.0.0.1:4389)

Status: **grilled 2026-12-21; decisions resolved and promoted to v1.54 scope.**
Nothing in the UI has been changed yet. The verbatim feedback below is the evidence
trail; the "Grill outcomes" section at the end is the decision record.

## Owner feedback (verbatim)

```text
btw see how it says organizations 1 organization  i mean  like on http://127.0.0.1:4389/storybook/user_flows/support_investigations/suspected_compromise#tasklane-step-confirm-account i mean if it's just 1 organization we dont need to say '1 organization' we are already showing the organization... capture this feedback dont act on it yet b/c i'm going to do a grill-with-docs i'll let u know when to start the grilling session so u can get feedback from me before u do a bunch of updates etc...  also 'Open user' that button i think it could be like 'View user' maybe? idk use the ux writing skill just open user seems a bit weird u are opening the user? also is the action alwyas just going to be that one button? if so the 'action' column seems a bit lame couldnt we just turn that into like a right chevron or something or they can just click on the user's name to open and we get rid of that colun altogether instead of spamming columns...  'Alice's email names 203.0.113.47 and the time it happened.' <--- what is this ai slop, it 'names' what is that an IP ? Wouldn't it be more like Alice's email says that the IP, the login of the IP was whatever, or the login IP was whatever and it happened at and the time it happened? Just can you DAI slot that? Use the UX writing skill. Also, I'm just wondering, so where it says suspicious sign-in detected, was that an email that she got? Are we able to capture suspicious sign-ins and send emails? Or is it that, are we able to, is sigra able to detect suspicious sign-ins? And, or did she just see a sign-in email and it was suspicious to her? I just want to clarify here. Also, for these occurred timestamps, I don't know if they're UTC or local. We need to have some kind of picker either in the top bar or in the navigation bar for picking UTC or local timestamps. And also, there should be a dark or light or system mode picker in the sigra nav shell as well, or app shells as well somewhere. Also, I'm kind of wondering do we need the outcome column with success or failure? Just making sure that provides actual value here. And then for the. It's like quick filters, failures, impersonation. Should that be under more filters? Or actually, is action prefix even something that you would typically do on the audit for an individual user? I feel like we should only show the most common things, maybe quick filters and export CSV. Well, quick filters are separate from export CSV, but I'm saying action prefix might not really be. A very common thing to do that might be under like more filters, and then just have the quick filters shown by default. Like we just have to consider what are the types of user flows and jobs to be done that are are showing this page, and make sure we're like really optimizing for the ha the happy path, and then we can kind of tuck away some of the other stuff under more filters if they're more rare. Which I feel like searching by session or admin dot impersonation for action prefix-that's kind of a more advanced power user thing. Probably a bit more rare, so we can put that under more filters. Also, between the step for compare recent sign-ins with the report and review the active sessions list, I'm not even understanding how do you get to the active sessions list from the audit for Alice? Is that like a button or something? I feel like that's kind of a blind spot or a disconnect in this user flow.

'Choose one device to end, or end every device if the whole account looks compromised.' <-- Use the UX writing skill on this because this is weird. What do you mean? Choose one device to end the session for, right? And isn't it like revoke session, not end session? Also, I feel like we don't need to have nested cards for this. We can get rid of the outer card visually for the sessions thing.

<pasted_content>
<section data-phx-loc="139" class="sg-card sg-stack sg-stack--3">
    <div data-phx-loc="140" class="sg-cluster sg-cluster--between">
      <h2 data-phx-loc="141" class="sg-section-heading">Sessions</h2>
      <button data-phx-loc="142" type="button" phx-click="open_revoke_all_sessions" class="sg-btn sg-btn--danger sg-btn--sm">
        Revoke all sessions
      </button>
    </div>

    <div data-phx-loc="152" class="sg-table-panel">
      <table data-phx-loc="153" class="sg-table">
        <thead data-phx-loc="154">
          <tr data-phx-loc="155">
            <th data-phx-loc="156">Type</th>
            <th data-phx-loc="157">IP address</th>
            <th data-phx-loc="158">Last activity</th>
            <th data-phx-loc="159" class="sg-cell-right">Action</th>
          </tr>
        </thead>
        <tbody data-phx-loc="162">
          <tr data-phx-loc="163">
            <td data-phx-loc="164"><span data-phx-loc="164" class="sg-strong">standard</span></td>
            <td data-phx-loc="165"><code data-phx-loc="165" class="sg-code" title="Click to copy">198.51.100.24</code></td>
            <td data-phx-loc="166" class="sg-muted">
              <span data-phx-loc="167" class="sg-summary-facts__num sg-nowrap">2026-05-14 9:07 AM UTC</span>
              <span data-phx-loc="168" class="sg-muted sg-text-xs">
                221d ago
              </span>
            </td>
            <td data-phx-loc="172" class="sg-cell-right">
              <button data-phx-loc="173" type="button" phx-click="open_revoke_session" phx-value-token="c3Rvcnlib29rLXNlc3Npb24tY3VycmVudA" class="sg-btn sg-btn--danger sg-btn--sm">
                Revoke session
              </button>
            </td>
          </tr><tr data-phx-loc="163">
            <td data-phx-loc="164"><span data-phx-loc="164" class="sg-strong">standard</span></td>
            <td data-phx-loc="165"><code data-phx-loc="165" class="sg-code" title="Click to copy">203.0.113.47</code></td>
            <td data-phx-loc="166" class="sg-muted">
              <span data-phx-loc="167" class="sg-summary-facts__num sg-nowrap">2026-05-14 7:10 AM UTC</span>
              <span data-phx-loc="168" class="sg-muted sg-text-xs">
                221d ago
              </span>
            </td>
            <td data-phx-loc="172" class="sg-cell-right">
              <button data-phx-loc="173" type="button" phx-click="open_revoke_session" phx-value-token="c3Rvcnlib29rLXNlc3Npb24tdW5yZWNvZ25pemVk" class="sg-btn sg-btn--danger sg-btn--sm">
                Revoke session
              </button>
            </td>
          </tr><tr data-phx-loc="163">
            <td data-phx-loc="164"><span data-phx-loc="164" class="sg-strong">remember_me</span></td>
            <td data-phx-loc="165"><code data-phx-loc="165" class="sg-code" title="Click to copy">198.51.100.24</code></td>
            <td data-phx-loc="166" class="sg-muted">
              <span data-phx-loc="167" class="sg-summary-facts__num sg-nowrap">2026-05-13 9:10 AM UTC</span>
              <span data-phx-loc="168" class="sg-muted sg-text-xs">
                222d ago
              </span>
            </td>
            <td data-phx-loc="172" class="sg-cell-right">
              <button data-phx-loc="173" type="button" phx-click="open_revoke_session" phx-value-token="c3Rvcnlib29rLXNlc3Npb24tcmVtZW1iZXJlZA" class="sg-btn sg-btn--danger sg-btn--sm">
                Revoke session
              </button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    
  </section>
</pasted_content>

the nested card here is not needed visually let's let it breathe... the table is enough we dont need to put it inside another card... Also, I find it odd how some timestamps say UTC, other ones don't. Let's keep that consistent across all of our timestamps, the way they're displayed. And then also, they should be, it should just be implicit whether the timestamp is local or UTC based on, based on if it has local or UTC selected in our app shell for how timestamps are displayed. But then, whenever you hover over a timestamp, it should have a tool tip where it shows the UTC version, and then you can copy it to copy to clipboard. You can click it to copy to clipboard, and it will have a toast notification when you copy to clipboard.
```

## Grounding (verified against the tree at capture time)

Not owner text — checked facts so the grill starts from the code, not from paraphrase.

1. **"1 organization"** — `lib/sigra/admin/live/user_show_live.ex:160-162`: an `<h2>Organizations</h2>` followed immediately by `pluralize(length(@detail.organizations), "organization")`. The same count-without-value pattern also appears on the Users index: `lib/sigra/admin/live/users_index_live.ex:219` and `:256`, under `row.organization_summary`. So the redundancy is a repeated pattern, not one screen.

2. **"Open user"** — `lib/sigra/admin/live/users_index_live.ex:231` (desktop) and `:273` (mobile); column header "Action" at `:203`. It is the only control in that column, one `sg-btn--secondary` link per row. Mirrored in the design gallery at `test/example/lib/example_web/live/admin/design_gallery_live.ex:693,737,775,815`.

3. **"Alice's email names 203.0.113.47…"** — `test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs:83`. The same verb "names" recurs at `:93` ("the address the email names").

4. **Does Sigra detect suspicious sign-ins and send email?** Yes, both — this is a real product capability, not story invention:
   - `lib/sigra/suspicious_login.ex` — `detect/4` compares the login IP against all active session IPs for the user; returns `{:suspicious, details}` on a new IP. It triggers on explicit login only: explicitly not on remember-me rehydration (D-45) and not on a user's first-ever login (nothing to compare against).
   - Config is `suspicious_login: [enabled: true, notify: true]`.
   - Telemetry `[:sigra, :security, :suspicious_login]` with `%{user_id, ip, geo_city, geo_country_code}` (D-57).
   - `Sigra.Auth.maybe_deliver_suspicious_login_email/3` sends the "New Sign-In Detected" email (`Example.Accounts.Emails.suspicious_login_email/2`).
   - So the audit row labelled "Suspicious sign-in detected" is Sigra's own detection event, and the email Alice forwards is the product's notification — not an inference Alice made. The story is currently ambiguous about this, which is what the owner is asking about.

5. **Timestamp inconsistency** — two different formatters with different zone behaviour:
   - `lib/sigra/admin/components.ex:1309-1313` `activity_value/1`: `DateTime.shift_zone!("Etc/UTC")` then `"%Y-%m-%d %-I:%M %p %Z"` → renders `2026-05-14 9:07 AM UTC`. This is the sessions screen only.
   - `components.ex:1277` `format_timestamp/1` (`"%Y-%m-%d %H:%M:%S"`), `:1285` `format_date/1` (`"%Y-%m-%d %H:%M"`), `users_index_live.ex:714,720`, `organization_live.ex:158-159` — no `shift_zone!`, no `%Z`. These render in whatever zone the struct carries and print no zone at all. That is the visible mismatch.
   - There is **no** timezone preference anywhere: no picker, no assign, no cookie. `Etc/UTC` appears only as a hard-coded shift/parse zone (`audit/query_params.ex:151,154`, `users/query.ex:402,410,722-733`, `organizations/detail.ex:138`).

6. **Theme picker** — also absent from the admin shell. Theme today is `data-sg-admin-theme` / `data-sg-admin-theme-preference` set by the host app bundle (`test/example/lib/example_web/components/layouts/root.html.heex:27-39`), a `theme` branding setting surfaced in `branding_live.ex:246,276`, and `data-theme="light"|"dark"` pins on branding previews (`components.ex:1144,1190,1221`). The Storybook harness additionally pins theme via `data-storybook-theme` (`test/example/lib/example_web/components/layouts.ex:32-39`), which matters for how a real picker would be reviewed inside the catalog.

7. **Audit filter hierarchy** — `lib/sigra/admin/live/audit_index_live.ex:84` Failures, `:91` Impersonation, `:105` "Action prefix"; same trio at `audit_user_live.ex:89,96,283`. Export CSV is `audit_user_live.ex:339` (`…/audit/export.csv`). So the quick filters and Action prefix currently sit in the same disclosure.

8. **The audit → sessions disconnect is real.** The only "Manage sessions" link lives on the **user detail** screen (`user_show_live.ex:91-92`, path built at `:299-305`), and its own risk copy names that button (`user_show_live.ex:359`: "Locked — review active sessions with Manage sessions."). Neither `audit_user_live.ex` nor `audit_index_live.ex` links to the sessions screen at all. So the flow's step 2 → step 3 transition has no in-product path — the reviewer is right that it is a blind spot.

9. **Outcome column** — column 4 of the shared audit table, documented as frozen at `components.ex:846` ("Outcome — risk pill or muted span"). The presenter defaults it: `lib/sigra/admin/audit/presenter.ex` sets `outcome: event.outcome || "success"`, i.e. most rows show "Success" by default rather than because the event carried it.

10. **Nested cards** — confirmed by the pasted markup: the flow step renders `<section class="sg-card sg-stack sg-stack--3">` wrapping the Sessions table's own `sg-table-panel`, so a card sits inside the flow step's card.

## Grill outcomes (2026-12-21) — resolved decisions

The grill-with-docs session on this note settled the items below. These are the
decisions; the verbatim feedback above is the evidence trail.

| # | Decision |
|---|----------|
| Narrative | Sigra detects the new-IP sign-in and emails the user; the audit row "Suspicious sign-in detected" is the product's own detection event, and the row and the email corroborate each other. Alice forwards Sigra's email. |
| Outcome column | Dropped. Failure is carried by the Event pill's existing risk tone. Breaks the frozen 4-column order (D-06) and the `td:nth-child(3)` selector — contract update required in the same change. |
| Users table | Action column dropped. The user's name becomes the link; a trailing chevron carries the affordance. Mobile card uses the same name link — never a whole-card link, because the card holds lock/unlock controls. |
| Timezone | Browser-local preference, **UTC default**, server always renders UTC. Hover reveals the complementary zone. CSV stays ISO-8601 UTC and is out of scope for conversion. |
| Clipboard | Always copies UTC at full precision with an explicit zone designator (`2026-05-14T07:10:13Z`), regardless of display mode. |
| Theme | The in-app Light/Dark/System switch already exists but is inert in real installs: `admin_hooks.js` is not in `lib/sigra/install/features/admin.ex` `files/1` and not in the golden tree, so `ThemeSwitch` never registers. Fix the install, do not rebuild the control. |
| Catalog | No separate catalog timezone control. Storybook's own theme picker drives every preview. In-preview theme controls may stay inert unless we are building the primitive itself. |
| Nested card | Delete the `sg-card` at `lib/sigra/admin/live/user_sessions_live.ex:139`; the `sg-table-panel` becomes the surface. Product screen change, accepted. |
| Counts | A count is shown only when it is greater than 1, on both the user detail and the Users index. |
| Audit → sessions | Add a "Manage sessions" action to the per-user audit header. There is currently no path from either audit page to the sessions screen. |
| Vocabulary | "end" → **revoke** everywhere (already canonical in `guides/reference/admin-glossary.md:21`). |
| Source of truth | `guides/reference/admin-glossary.md` owns domain language; `guides/reference/admin-persona-jtbd-rubric.md` owns jobs and flows. Both are updated in the same change as any correction. LLM discipline is the enforcement; a drift check is an optional backstop. |

### New terms to add to the glossary

- **suspicious sign-in** — Sigra's own detection event (new IP against the user's
  known session IPs).
- **sign-in report** — a user's assertion that a sign-in was not theirs. A distinct
  record from a suspicious sign-in, with its own lifecycle.

### Known gap this session surfaced

The flows currently live in three places: the JTBD rubric (`flow-support-investigator`),
the Storybook catalog stories, and `.planning/notes/sigra-support-investigation-flows.md`.
If the rubric is the source of truth, the catalog must derive from it and the rubric
must absorb the flows that exist only in the catalog.

### Deferred to its own milestone

Suspicious-login reporting (email "That was me" / "This wasn't me" actions, a
sign-in-report record, an operator queue, a proactive view, a batched digest) is a
product feature requiring backend work in Sigra. The UI is the source of truth and
ships with stubbed behaviour; the backend gap is tracked for the following milestone.

