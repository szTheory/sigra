# Deferred Items — Phase 273 Plan 03

- **Account finalization config access:** `Sigra.Auth.execute_deletion/3` still calls `get_in(config, [:audit, :audit_schema])` with a `%Sigra.Config{}`. The reactivation plan reproduced the same access error in `cancel_deletion/3` and fixed only that covered path. Final deletion execution is an out-of-scope destructive action and was not exercised or changed here; verify and fix it in its owning lifecycle work.
  status: acknowledged
