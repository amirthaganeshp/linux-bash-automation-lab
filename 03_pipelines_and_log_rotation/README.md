# 03 · Log Rotation & Config Template Pipelines

Automate disk-safe threshold log rotation (`gzip` + retention pruning) and zero-dependency `{{KEY}}` configuration rendering without leaking unset variables.

## Guides & Scripts
- **[01_log_rotation_and_config_templates.md](01_log_rotation_and_config_templates.md)** — Visual log rotation pipeline & strict environment template substitution.
- Scripts: [rotate_logs.sh](rotate_logs.sh) · [env_template_render.sh](env_template_render.sh)
