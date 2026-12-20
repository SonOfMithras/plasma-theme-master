# eza

Applies PTM's active color palette to [eza](https://github.com/eza-community/eza), a modern replacement for ls, via its native `theme.yml` file.

## What is themed

- **File kinds:** Files, directories, symlinks, executables, sockets, devices, pipes, and mount points.
- **Permissions:** Read, write, execute, special permissions, and extended attributes.
- **File sizes:** Byte, KB, MB, GB, and larger size indicators.
- **Users and groups:** Ownership highlighting, including root and current-user distinctions.
- **Git integration:** File status, repository branches, and clean/dirty indicators.
- **File types:** Source code, documents, images, videos, music, archives, compiled files, and build artifacts.
- **Metadata:** Dates, headers, punctuation, inodes, blocks, octal permissions, flags, and security contexts.
- **Symlinks:** Link paths, broken symlinks, and broken-path indicators.

## Generated files

- `$XDG_CONFIG_HOME/eza/theme.yml`

> **Warning:** Applying this template overwrites the existing `theme.yml`. Back up your current configuration before enabling it if you want to preserve your previous theme.

## Prerequisites

- `eza` with `theme.yml` support (v0.20.0+)

### Environment variables

eza prioritizes `LS_COLORS` and `EZA_COLORS` over its theme configuration. To ensure the PTM palette is applied correctly, unset both variables:

```bash
unset LS_COLORS
unset EZA_COLORS
```

If either variable is configured in your shell initialization files, remove or disable that configuration.