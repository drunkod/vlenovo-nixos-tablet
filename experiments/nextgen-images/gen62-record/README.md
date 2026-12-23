# Generation 62 source record (sanitized)

See [the verified installation and owner acceptance record](../../../docs/GOLDEN_GENERATION_62.md).

## Provenance

HP re-read the exact retained source fingerprints, matching the prior build receipt:

| Actual retained HP file | SHA-256 |
| --- | --- |
| configuration.nix | c1f28a1892b4493442c3de4c734bbf1aac9e42a8ee182df152e60a8cd8518814 |
| build.nix | 96c44ba460d5818b830ccaffcec649ad8ba1519e21d8fb13611a1f8206434538 |
| ssh-preserve.nix | 90db10baab843fd502f1a78bbaa76273ab8e4f4a37d36a61a19b81e5ceee91b4 |
| viewport patch | 9454757293d933489213f2827c92e53163a6ceaf619cf31fa71f265e657d3140 |
| original flake.lock | c2c564dda4809ee25e58014fa2e070f00d7d525b3c338d4a77031c38defffe65 |

The exact recovered `viewport.patch` comes from HP; the `flake.lock` is fetched from the verified [upstream pinned commit](https://github.com/drunkod/miix-browser-lab/tree/18eecc851af663450b252a447ee2163e5aca72b2/television-native), whose retained HP lock matched the fingerprint above.

The three `*.template.nix` files are **sanitized templates derived from the verified HP composition**, not byte-identical originals. They replace local host/user and root/boot/swap IDs with mandatory local parameters, and the declared authorized public key with a local public-key-file parameter. Do not commit the local values or keys. No private key or runtime token is needed in the repository. The daemon code generates the runtime token locally; the record contains no token value. The retained original HP configuration and key-only module remain private.

## Reproduction outline

1. On a trusted x86_64 Nix build host, obtain exact pinned upstream commit, check the included lock, apply `viewport.patch` once from repository root after `git apply --check`. Build the `.#tablet` aggregate from `television-native` without rewriting the lock. The exact deployed aggregate and KMS UI paths are in the configuration template.
2. Keep the actual pinned NixOS evaluation source and verified package store paths. The composition uses the retained Nixpkgs source path `/nix/store/qgycgcsahrjgyjxyb48izl0lm7r02b80-source` (not an interchangeable current channel).
3. Supply the verified local filesystem device paths and hostname/user separately and the owner's existing authorized **public** key file from a trusted source outside Git. Build only on the designated Linux builder. Verify effective SSH policy, exact closure, all requisites and recovery root; see the installation record for standard missing-only transfer and generation activation.
4. The sanitized template is not yet a tested independent rebuild. Do not assume it reproduces the deployed store hash until a rebuild using the exact retained source, values and key verifies that hash. Do not automatically activate a mismatching closure.

This source record deliberately excludes raw disk images, large closure archives, network/device identifiers, private or public key contents and writable state. No new builds or device tests were performed when saving these files.
