# Isolated UAT attempt 3

With the corrected offline Mix shim, the disposable host and Postgres started successfully and Playwright reached the Chromium setup test while both were live. Chromium exited before the target spec could run: macOS denied Chromium's Mach-port rendezvous bootstrap (`Permission denied (1100)`) inside the default sandbox. The isolated runner then purged the unique Docker project, verified empty final inventories, identity-safely stopped the captured Phoenix BEAM process, removed the disposable worktree and temp directory, and verified SOURCE_ROOT status and lockfiles unchanged.

The focused check needs to run with the local execution permission that allows Chromium to register its Mach service. Its Playwright cache and output/temp paths remain explicitly scoped, and browser downloads remain disabled.
