# 02 · Users, Permissions, `umask` & Safe Batch File Loops

Understand how default file permissions subtract from `0666`/`0777` via `umask`, decode octal vs symbolic modes, and process space-containing filenames safely with `find -print0`.

## Guides & Scripts
- **[01_umask_permissions_and_safe_find.md](01_umask_permissions_and_safe_find.md)** — Visual `umask 027` subtraction diagram + `find -print0 | xargs -0` space-safe loop.
- Script: [acl_umask_lab.sh](acl_umask_lab.sh)
