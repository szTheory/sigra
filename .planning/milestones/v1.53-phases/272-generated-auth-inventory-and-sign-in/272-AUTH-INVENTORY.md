# Generated Authentication Surface Inventory

This inventory follows the current installer feature manifest and rendered
router injections. Every route group below has a source-relative route key,
screen/template source, gate, mount context, configuration availability, and
evidence IDs in [272-AUTH-EVIDENCE.json](272-AUTH-EVIDENCE.json). The route
matrix distinguishes generated-host browser, source/contract, example-app, and
HTTP-only evidence. None of those evidence classes substitutes for another.

## First Reconciled Route: Passkey Options

| Method/path/action | Install condition | Source contract | Example-app reference | Fresh generated-host trace | Unproved variants |
|---|---|---|---|---|---|
| `POST /users/log_in/passkey/options` → `SessionController.passkey_authentication_options` | Passkeys feature enabled by default; omitted with `--no-passkeys`; independent of `--live`. Gate: `browser`, `require_passkeys_capability`, `redirect_if_user_is_authenticated`. | `AUTH-SOURCE-PASSKEY-OPTIONS`; actual rendered injection and installed golden router. | `EXAMPLE-PASSKEY-OPTIONS` (`passkey-options.spec.ts`), separate from generated-host proof. | `GH-PASSKEY-OPTIONS-27201` records the untouched primary action's one same-origin empty-object request, 200 response, challenge, empty credential list, and canceled status. | Request issuance does not prove registration/enrollment or a successful WebAuthn ceremony. The MFA options route is separate. |

## Installer Defaults and Branches

`mix sigra.install` always emits Core. Defaults are `--live`, organizations,
passkeys, and admin enabled; API and JWT routes are off. The generated feature
order is Core, Organizations, Passkeys, Admin.

| Option/configuration | Route and screen effect | Evidence boundary |
|---|---|---|
| Default | LiveView mode for Core; organizations, passkeys, and admin features are enabled. | `topology.branches[default]`; rendered topology and installed golden router. |
| `--no-live` | Core registration, confirmation, reset, and MFA challenge use controllers. Login remains a controller page in both modes. Core sessions, account settings, reactivation, and MFA settings routes are omitted. Organizations, passkeys, and admin still use their feature-owned routes; `--live` only controls Core. | `topology.branches[controller_mode]`; source/contract only. |
| `--no-passkeys` | Removes the seven passkey MFA, sign-in, and management POST routes and passkey-owned templates/assets. | `topology.branches[passkeys_off]`; the generated-host passkeys-off browser slice is recorded separately. |
| `--no-organizations` | Removes invitation, organization picker/switch, SSO, organization settings/member routes and organization-owned output. Admin remains independently enabled by default: the global `/admin` surface stays available, while organization-mode admin routes are omitted. | `topology.branches[organizations_off]`; the Phase 275 fresh-host matrix proves global admin access and an unavailable organization-admin path. |
| `--no-admin` | Removes the global and organization admin screens, audit/impersonation endpoints, and stop-impersonation route. | `topology.branches[admin_off]`; source/contract only. |
| `--api` | Adds four API-token management routes and API-token support files. Default is off. | `topology.branches[api_enabled]`; source/contract only. |
| `--jwt` | Implies `--api`, adds the API-token routes, and adds JWT issue, refresh, MFA exchange, and revoke routes. Default is off. | `topology.branches[jwt_enabled]`; source/contract only. |
| `--binary-id`, `--table`, `--auth-prefix`, context/schema names, `--yes` | Changes persistence identifiers, PostgreSQL schema placement, module names, or prompting; the rendered route paths/actions do not change. | Source/contract only; these fields are not browser-tested in this phase. |

Route topology comes from the actual `Core`, `Organizations`, `Passkeys`, and
`Admin` feature injections using the installer defaults and binding shape used
by the installer tests. The validator compares each supported branch in both
directions and compares the default auth routes with the installed host golden
router. The golden host's own `/` product route and conditional `/dev/dashboard`
and `/dev/mailbox` tooling routes are accounted for separately; they are not
auth surfaces.

## Default Core Routes

| Screen/action | Method/path → handler | Gate and mount | Template/source | Evidence |
|---|---|---|---|---|
| Login and magic-link landing | `GET /users/log_in` → `SessionController.new`; `POST /users/log_in` → `SessionController.create`; `GET /users/log_in/:token` → `SessionController.magic_link` | `browser`, `redirect_if_user_is_authenticated`; controller-rendered in both `--live` modes. | `core/login_html.ex`, `core/session_controller.ex` | `AUTH-SOURCE-TOPOLOGY`; generated login cases below. |
| Registration | `LIVE /users/register` → `RegistrationLive` | `browser`, `redirect_if_user_is_authenticated`; no explicit `live_session` mount. | `core/registration_live.ex` | `AUTH-SOURCE-TOPOLOGY`; browser follow-up Phase 273. |
| Confirmation | `LIVE /users/confirm` and `LIVE /users/confirm/:token` → `ConfirmationLive` (`:confirm` on the token route) | Public `browser` scope; `live_session :sigra_confirmation` mounts `UserAuth.mount_current_scope`; deliberately outside the signed-in redirect scope. | `core/confirmation_live.ex` | Retained generated confirmation proof in `GH-PASSKEY-OFF-FINAL-27203`; remaining token edge cases Phase 274. |
| Password reset | `LIVE /users/reset-password` → `ResetPasswordLive.new`; `LIVE /users/reset-password/:token` → `ResetPasswordLive.edit` | `browser`, `redirect_if_user_is_authenticated`; no explicit `live_session` mount. | `core/reset_password_live.ex` | `AUTH-SOURCE-TOPOLOGY`; request and completion follow-up Phase 273/274. |
| MFA challenge | `LIVE /users/mfa` → `MFAChallengeLive` | `browser`, `require_mfa_capability`; runtime MFA capability applies. | `core/mfa_challenge_live.ex` | LiveView enrollment and backup-code recovery are in the Phase 275 passkeys-off receipt; controller challenge is in the controller/passkeys-off receipt. |
| Logout and sudo | `DELETE /users/log_out` → `SessionController.delete`; `GET /users/sudo` and `POST /users/sudo` → `Auth.SudoController.new/create` | `browser`, `require_authenticated`; that pipeline also applies the MFA gate. | `core/session_controller.ex`, `core/sudo_controller.ex`, `core/sudo_html.ex` | `AUTH-SOURCE-TOPOLOGY`; signed-in and sudo branches Phase 275. |
| Session controls | `LIVE /users/sessions` → `Auth.SessionLive.index` | `browser`, `require_authenticated`. | `core/session_live.ex` | Phase 275 LiveView/passkeys-off receipt covers selecting and revoking one session. |
| Account settings and reactivation | `LIVE /users/settings` → `SettingsLive.edit`; `LIVE /users/reactivation` → `ReactivationLive` | `browser`, `require_authenticated`; MFA requirement is carried by that pipeline. | `core/settings_live.ex`, `core/reactivation_live.ex` | Phase 275 LiveView matrix covers settings changes, account deletion, sign-out, reactivation and cancellation. |
| MFA settings and enrollment controls | `LIVE /users/settings/mfa` → `MFASettingsLive` | `browser`, `require_auth_settings_capability`, `require_authenticated`, `require_sudo`. | `core/mfa_settings_live.ex`; passkey section is runtime-gated. | Phase 275 passkeys-off receipt covers real MFA enrollment and one-time backup-code recovery; passkeys-on receipt covers passkey management. |

## Controller-Mode Core Routes (`--no-live`)

These replace the corresponding Core LiveViews while keeping the generated
auth scope and controller actions explicit. The controller-mode MFA-settings
HTML template is emitted, but the current router has no active `/users/settings/mfa`
route in this mode; the inventory does not present that template as a reachable
screen.

| Screen/action | Method/path → handler | Gate and mount | Template/source | Evidence |
|---|---|---|---|---|
| Registration | `GET /users/register` → `RegistrationController.new`; `POST /users/register` → `RegistrationController.create` | `browser`, `redirect_if_user_is_authenticated`; controller. | `core/registration_controller.ex`, `core/registration_html.ex` | `AUTH-SOURCE-TOPOLOGY`; Phase 273 browser gap. |
| Confirmation | `GET /users/confirm` → `ConfirmationController.new`; `POST /users/confirm` → `create`; `GET /users/confirm/:token` → `confirm`; `POST /users/confirm/resend` → `resend`; `POST /users/confirm/:token` → `redeem` | Public `browser` scope, no LiveView mount. The explicit redemption action verifies the matching signed-in owner before state changes. | `core/confirmation_controller.ex`, `core/confirmation_html.ex` | Source/contract only for this configuration; Phase 274 added owner-bound link redemption in `02e16e3fd`. |
| Password reset | `GET /users/reset-password` → `ResetPasswordController.new`; `POST /users/reset-password` → `create`; `GET /users/reset-password/:token` → `edit`; `PUT /users/reset-password/:token` → `update` | `browser`, `redirect_if_user_is_authenticated`; controller. | `core/reset_password_controller.ex`, `core/reset_password_html.ex` | Source/contract only; Phase 273/274. |
| MFA challenge | `GET /users/mfa` → `MFAChallengeController.new`; `POST /users/mfa` → `create` | `browser`, `require_mfa_capability`; controller. | `core/mfa_challenge_controller.ex`, `core/mfa_challenge_html.ex` | Phase 275 controller/passkeys-off receipt covers the generated controller challenge. |

The controller-mode branch removes the Core LiveView session/settings,
reactivation, and MFA-settings routes. Organizations and admin remain
LiveView-backed because their feature routers are independently enabled; this
is an installer option boundary, not an inference that every `--no-live`
adopter's full application has no LiveViews.

## Organizations Routes

| Surface | Method/path → handler | Gate and mount | Template/source | Evidence |
|---|---|---|---|---|
| Invitation acceptance | `LIVE /invitations/:token/accept` → `InvitationAcceptLive` | Public `browser`; `live_session :invitations_public` mounts `UserAuth.mount_current_scope`. | `organizations/live/invitation_accept_live.ex` | `AUTH-SOURCE-TOPOLOGY`; token states Phase 274. |
| Organization picker and switch | `POST /organizations/switch` → `OrganizationSwitchController.update`; `LIVE /organizations` → `OrganizationsLive.Index.index`; `LIVE /organizations/new` → `OrganizationsLive.New.new` | `browser`, `require_authenticated`; LiveViews mount `ensure_authenticated` and `assign_user_organizations`. | `organization_switch_controller.ex`, `organizations_live/index.ex`, `organizations_live/new.ex` | Source/contract only; browser follows AUTHUI-07/08 scope. |
| Enterprise SSO | `GET /organizations/:org/sso` → `EnterpriseSSOController.new`; `POST` same path → `create`; `GET /organizations/:org/sso/callback` → `callback` | `browser` router scope; controller/provider checks own the SSO handoff. | `enterprise_sso_controller.ex` | `AUTH-SOURCE-TOPOLOGY`; no provider browser claim. |
| Organization settings and members | `LIVE /organizations/:org/settings` → `OrganizationSettingsLive.edit`; `LIVE /organizations/:org/members` → `OrganizationMembersLive.index` | `browser`, `require_authenticated`, `org_scoped`; `live_session :organization_scoped` mounts authenticated scope, organization assignment, and `OrganizationScope`. | `organization_settings_live.ex`, `organization_members_live.ex` | Source/contract only; signed-in organization branches are follow-up coverage. |

`--no-organizations` removes this feature's routes and output. The admin
feature remains independently on by default, but its organization pipeline
and route scopes are omitted. The Phase 275 generated-host matrix proves that a
confirmed platform admin can reach global `/admin` and that an organization
admin path returns 404; see `AUTH-ADMIN-NO-ORGANIZATIONS-275` in the evidence JSON.

## Passkey Routes

| Surface | Method/path → handler | Gate and mount | Template/source | Evidence |
|---|---|---|---|---|
| MFA passkey challenge | `POST /users/mfa/passkey` → `SessionController.complete_mfa_passkey`; `POST /users/mfa/passkey/options` → `passkey_mfa_options` | `browser`, `require_mfa_capability`, `require_passkeys_capability`; applies to the MFA-pending composition. | `passkeys/router_injection.ex`, `core/session_controller.ex` | `AUTH-SOURCE-RUNTIME-GATES`; no full ceremony claim. |
| Discoverable primary login | `POST /users/log_in/passkey` → `complete_passkey`; `POST /users/log_in/passkey/options` → `passkey_authentication_options` | `browser`, `require_passkeys_capability`, `redirect_if_user_is_authenticated`; login HTML is a controller page. | `passkeys/router_injection.ex`, `core/login_html.ex`, `passkeys/passkey_browser.js` | `GH-PASSKEY-OPTIONS-27201` is the exact empty-body options-request trace; final mode-specific cases are `GH-PASSKEY-ON-FINAL-27203`. |
| Passkey management | `POST /users/settings/mfa/passkeys/options` → `passkey_registration_options`; `POST /users/settings/mfa/passkeys` → `complete_passkey_registration`; `POST /users/settings/mfa/passkeys/:id/delete` → `delete_passkey` | `browser`, `require_passkeys_capability`, `require_authenticated`, `require_sudo`. | `passkeys/router_injection.ex`, `core/session_controller.ex`, `core/mfa_settings_live.ex` | The Phase 275 LiveView/passkeys-on receipt covers registration, persistence after reload, recovery/cancellation and removal; passkeys-off receipts cover absent controls. |

The first inventory entry is reconciled against the rendered passkeys feature
injection and installed golden router. It exists in the default/passkeys-on
branch and is absent when the feature is disabled. The separately scoped
`/users/mfa/passkey/options` route has its own handler and gate; it is not the
anonymous discoverable-login request.

## Admin Routes and Access Boundaries

| Surface | Method/path → handler | Gate and mount | Template/source | Evidence |
|---|---|---|---|---|
| Global admin actions | `POST /admin/users/:id/impersonation` → `Admin.ImpersonationController.create`; `GET /admin/audit/export.csv` and `/admin/users/:id/audit/export.csv` → `Admin.AuditExportController.index` | `browser`, `require_authenticated`, `admin_global`; `RequireAdminAccess` checks the global policy. | `admin/router_injection.ex`, `admin/impersonation_controller.ex`, `admin/audit_export_controller.ex` | The verification diagnostic in 272-AUTH-EVIDENCE.json records named passing/failed cases from the full lane; it is not a passing all-lane receipt. |
| Global admin screens | `LIVE /admin` → `IndexLive.index`; `/admin/audit` → `AuditIndexLive.index`; `/admin/auth-branding` → `BrandingLive.index`; `/admin/users` → `UsersIndexLive.index`; `/admin/users/:id` → `UserShowLive.show`; `/admin/users/:id/audit` → `AuditUserLive.show`; `/admin/users/:id/sessions` → `UserSessionsLive.show` | `browser`, `require_authenticated`, `admin_global`; `live_session :admin_global` mounts `ensure_authenticated` and `AdminScope` in global mode, with no Organizations dependency when disabled. | `admin/router_injection.ex`, generated `admin/*` screens. | `AUTH-ADMIN-NO-ORGANIZATIONS-275` proves fresh-host access to the global admin index without Organizations. It does not claim full admin-screen coverage. |
| Organization admin actions | `POST /admin/organizations/:org/users/:id/impersonation` → `create`; `GET /admin/organizations/:org/audit/export.csv` and `/admin/organizations/:org/users/:id/audit/export.csv` → `index` | `Organizations` enabled; `browser`, `require_authenticated`, `admin_organization`; organization policy. | `admin/router_injection.ex`, admin controllers. | Source/contract when Organizations is on; omitted when `--no-organizations` is selected. |
| Organization admin screens | `LIVE /admin/organizations/:org` → `OrganizationLive.show`; `/audit` → `AuditIndexLive.index`; `/users` → `UsersIndexLive.index`; `/users/:id` → `UserShowLive.show`; `/users/:id/audit` → `AuditUserLive.show`; `/users/:id/sessions` → `UserSessionsLive.show` | `Organizations` enabled; `browser`, `require_authenticated`, `admin_organization`; `live_session :admin_organization` mounts `ensure_authenticated` and `AdminScope` in organization mode. | `admin/router_injection.ex`, generated `admin/*` screens. | Source/contract when Organizations is on; matrix confirms the organization-admin path is absent when the feature is off. |
| Stop impersonation | `DELETE /impersonation` → `Admin.ImpersonationController.delete` | `browser`, `require_authenticated`; app-wide stop action. | `admin/router_injection.ex`, `admin/impersonation_controller.ex` | The full-lane diagnostic records the named impersonation test as passing. |

Ordinary host product home and development dashboard/mailbox routes found in
the golden-router scan are explicitly excluded from the auth inventory with a
reason in the JSON. Admin product pages remain listed above because their
authentication and authorization boundary is part of this generated surface.

## Optional API and JWT Routes

| Surface | Method/path → handler | Gate and mount | Template/source | Availability/evidence |
|---|---|---|---|---|
| API-token management | `GET /api/tokens` → `APITokenController.index`; `POST /api/tokens` → `create`; `DELETE /api/tokens/:id` → `delete`; `DELETE /api/tokens` → `delete_all` | `api`, `api_authenticated`; bearer scopes; token creation requires sudo. | `core/api_token_controller.ex`, `core/user_api_token.ex` | `--api` or `--jwt`; source/contract only. |
| JWT lifecycle | `POST /api/auth/token` → `TokenController.create`; `/api/auth/token/refresh` → `refresh`; `/api/auth/token/mfa` → `mfa`; `DELETE /api/auth/token` → `revoke` | `api`; token controller. | `core/token_controller.ex` | `--jwt` implies `--api`; source/contract only. |

## Runtime Presentation and Security Conditions

Installer route emission is separate from runtime capability and session
state. The generated auth context checks MFA, passkeys, auth settings,
enterprise sign-in and OAuth/provider configuration independently.

| Runtime branch | Actual condition and behavior | Evidence class/status |
|---|---|---|
| Passkey primary on/off | The controller renders the passkey-first composition only when the passkeys runtime capability and `passkey_primary_enabled` are true. Otherwise it retains the email-link primary composition. `--no-passkeys` also removes passkey routes/templates. | Both required generated-host login compositions are in the final receipt set; source gate `AUTH-SOURCE-RUNTIME-GATES`. |
| Work sign-in | Enterprise sign-in is shown only when `enterprise_sign_in_enabled` and provider configuration are present. Provider/OAuth integrations are separate from the core installer. | Source/contract only; no provider behavior claim. |
| MFA and passkey capabilities | MFA, passkeys, and auth-settings gates are independent. Passkey management additionally requires authentication and sudo; MFA challenge supports the MFA-pending state. | Source/contract; HTTP-only fail-closed probe is separately identified and is not a browser result. |
| Signed-out, pending, signed-in, sudo | Public login and token routes, MFA-pending challenge, authenticated routes, and sudo-sensitive actions use distinct router pipelines and LiveView mounts. | Phase 275 local generated-host receipts cover signed-in settings, MFA, passkey, session and destructive-action paths; hosted CI remains pending under PROOF-05. |
| Confirmation/reset/magic-link lifecycle | Route existence does not establish token validity, expiry, single-use behavior, or account binding. The retained confirmation journey covers its named paste/retry/success behavior only. | Generated-host confirmation evidence; reset completion and broader token branches remain Phase 274. |
| Admin authorization | Admin controllers and LiveViews require authentication and the appropriate global or organization grant; LiveView `AdminScope` receives the matching mode. The no-Organizations host uses `organizations: nil` for global admin and emits no organization-admin routes. | Phase 275 proves the no-Organizations global admin path; the older full admin acceptance diagnostic remains mixed and is not a full-screen pass. |

## Evidence Index and Remaining Gaps

See [272-AUTH-EVIDENCE.json](272-AUTH-EVIDENCE.json) for stable IDs, exact
commands/selections, source revisions, fixture identity, configuration,
named scenarios and results. `generated_host_browser` entries require a
non-skipped browser result from a freshly installed host. `source_contract`
proves source/topology only. `example_app` proves only the example application.
`http_only` proves a request-level behavior only. A missing or mismatched
receipt blocks a generated-host claim.

| High-risk unproved surface | Follow-up owner |
|---|---|
| Registration, reactivation and password-reset request outcomes | Phase 273 / AUTHUI-06; existing generated-auth W-3 record. |
| Password-reset completion and invitation token branches, including invalid/expired/mismatched outcomes | Phase 274 / AUTHUI-07; keep current confirmation receipt scoped to the cases it actually runs. |
| Hosted PR/push CI for the generated-host auth matrix | Phase 275 / PROOF-05; local fresh-host receipts pass, but hosted CI was not run from the current broad dirty branch. |
| Provider-specific SSO/OAuth journeys | Outside this installer-auth phase; the core installer emits an organization SSO seam, not a separately generated OAuth provider integration. Keep provider claims out of this inventory until a scoped integration record exists. |

The v1.53 gaps remain visible rather than being relabeled as passes. The
final phase claim is green only when the passkeys-off login/confirmation slice
and the passkeys-on login slice both have qualifying generated-host results;
the retained example-app passkey cases are reported separately.

## Verification Outcomes and Full-Lane Diagnostic

The mode-specific generated-host checks are recorded separately: `GH-PASSKEY-OFF-FINAL-27203` covers the passkeys-off login composition, `GH-CONFIRMATION-FINAL-27203` covers the retained confirmation journey, and `GH-PASSKEY-ON-FINAL-27203` covers the passkeys-on sign-in cases. `EXAMPLE-PASSKEY-CASES-27203` is an example-app result and cannot substitute for those generated-host receipts.

The required `scripts/ci/admin-acceptance-smoke.sh --test all` command was attempted. Chromium launch succeeded after running with local browser permission, but the passkeys-off/admin-generated batch finished with 6 passing, 2 failing, and 1 skipped cases. The failures were `generated host admin shell renders on desktop and mobile` (the expected admin overview link was absent) and `generated host admin denial responses show explicit copy` (the expected organization header was absent). They are retained as a non-passing verification diagnostic in 272-AUTH-EVIDENCE.json. The targeted auth-only, confirmation, and passkeys-on cases are run independently. No admin UI or Storybook files were changed in this auth inventory plan.

