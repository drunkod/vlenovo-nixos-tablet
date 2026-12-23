# Lenovo Miix 2 10 — generation 62 Television Native

**Recorded working system, 2026-12-23.** This is a separate record of the deployed generation, not a change to the gen58 golden branch or an installer image.

## Physical user acceptance

The tablet owner reported after boot: “загрузилось нормально, тачскрин работает” (booted normally; touchscreen works). This is an owner-reported physical check, not an automated result. No fresh resolution, browser-mode, MCP, drag/rotation, suspend or performance tests were performed by the deployment agent after activation.

## Exact installed system

- NixOS generation **62**, independently confirmed by authenticated SSH after standard `switch` completed with exit code 0.
- System: `/nix/store/4z5h8wnsl9hb0pyl8jyqyf18n6wx1khj-nixos-system-vlenovo-25.05pre-git`.
- NAR hash: `sha256:1xvl8v6s8570a5ky1pkmnizdmw62jrgxk3sj4rd3lyqwv87qi12r`; `nix-store --verify-path` passed, all **1,335** requisites valid before activation.
- Kernel: `/nix/store/mifh5p043cma8pbywl2lvlkp1z1bd8i2-linux-6.12.36/bzImage`; preserves the working gen58 kernel and IA32 removable GRUB configuration on x86_64.
- Verified package outputs: `/nix/store/harf9fc8lrfkhiyvnvydlxl8l60r8qgd-television-tablet-0.1.0` and `/nix/store/n3xi4s9l6kz6cy8im5rb32f5bb4kwvwi-television-ui-kms-0.1.0`. These contain Television Native with the browser aggregate; successful build/installation does not imply fresh physical acceptance of all three browser modes.
- Actual switch output reports `televisiond.service` and `television-native.service` newly started, previous Dashboard stopped. The new profile is `system-62-link`; the previous `system-58-link` remains intact.
- Existing SSH key-only access preserved: port 22, PasswordAuthentication=no, KbdInteractiveAuthentication=no, PermitRootLogin=no, same existing declared authorized public key; the final closure was checked before activation and regular trusted SSH worked afterward. No authentication material is included here.
- Normal generation activation only; no raw disk overwrite, no tablet compilation, no EFI NVRAM changes or forced reboot by the agent.

## Build and configuration provenance

- Previous exact [golden generation 58 source record](https://github.com/drunkod/vlenovo-nixos-tablet/blob/8a422fd2acc35caf6a27cf4833491835d35b8165/docs/GOLDEN_GENERATION_58.md), commit `8a422fd2acc35caf6a27cf4833491835d35b8165`. This record branch starts from that commit.
- Television/browser source: [miix-browser-lab exact commit](https://github.com/drunkod/miix-browser-lab/tree/18eecc851af663450b252a447ee2163e5aca72b2/television-native), `18eecc851af663450b252a447ee2163e5aca72b2`.
- HP retrieved that source and applied the separately retained viewport patch for 1920×1200. Patch SHA-256 `9454757293d933489213f2827c92e53163a6ceaf619cf31fa71f265e657d3140`. Forward and reverse application checks passed. Patch source is retained with the benchmark evidence, not claimed to be included in the original upstream commit.
- Exact [flake.lock](https://github.com/drunkod/miix-browser-lab/blob/18eecc851af663450b252a447ee2163e5aca72b2/television-native/flake.lock) SHA-256 `c2c564dda4809ee25e58014fa2e070f00d7d525b3c338d4a77031c38defffe65`; runtime nixpkgs `88983d4b665fb491861005137ce2b11a9f89f203`, compiler nixpkgs `a7868a727837f3c09cee2ce0ca671c76b1589fed`. The `.#tablet` aggregate was built on HP, not the tablet.
- HP retained the existing internal-device configuration and a separate corrected system composition. Exact HP source fingerprints (not tracked by this record): `configuration.nix` SHA-256 `c1f28a1892b4493442c3de4c734bbf1aac9e42a8ee182df152e60a8cd8518814`, `build.nix` SHA-256 `96c44ba460d5818b830ccaffcec649ad8ba1519e21d8fb13611a1f8206434538`, `ssh-preserve.nix` SHA-256 `90db10baab843fd502f1a78bbaa76273ab8e4f4a37d36a61a19b81e5ceee91b4`.
- Minimal final SSH correction, for source review only: retain `services.openssh.settings.PasswordAuthentication = false;` and the existing declared public authorized key from the golden configuration, add that module to the existing system expression. The actual generated authorized-key identity matched the live pre-update system; no private key, passwords or key contents are recorded. Original password-enabled intermediate closure was **not activated**.
- HP receipts retained separately: `image-static-receipt-20261223.json` (SHA-256 `75ee573265fd6cc7d398cd474663d0308d254eb16e9bb680c8fd33077aa94188`, earlier external image only) and `system-transfer-receipt-20261223.json` (SHA-256 `92939e2fbd0d72493afd5bf054a17970367b753b9774900a4a3dc79ca4c14553`, intermediate closure archive). Neither is a receipt of gen62 activation; the exact final evidence is recorded above and below.

## Actual minimal transfer

After the previous transfer was interrupted, the new complete corrected 1,335-path requisites manifest was compared with the tablet's already valid Nix store. Only **25 paths** were missing. The source-built archive contained just those paths, was SHA-256 verified and passed `zstd -t` before standard import.

- Complete requisites manifest: `system-18eecc85-viewport-keyonly-requisites.txt`; SHA-256 `0c157a77f17d719de16ff689d04827e5d24711870f2be28e63c5d076c27f1532`.
- Missing-path list: `missing-keyonly-20261223-1640.txt`; SHA-256 `211a89872a9e4d970c2f106cef41f9a1fb88a889ca380b2b9751f28995d40baa`.
- Compressed NAR: `missing-keyonly-20261223-1640.nar.zst`; **2,254,307 bytes**, SHA-256 `d27517f04665586631b9f8c53991b34681b932e69faa583cfa14acc052e8f459`. These files are retained privately on the HP build host; this document does not upload them.
- Import exit 0; exact final system hash and all requisites verified on the tablet. Normal `nix-env --set`, GRUB boot entry update and `switch` succeeded. Independent post-switch SSH confirmed the expected active system.

## Replay procedure and recovery

For a compatible trusted NixOS target only, use the actual pinned source and corrected system configuration, confirm identity, available space, correct internal partitions and previous-generation rollback before transfer. Obtain the exact closure requisites using `nix-store -qR SYSTEM_PATH`; compare against the target using `nix-store --check-validity --print-invalid`; export only the missing verified subset. After interruption, repeat the comparison, not the entire multi-gigabyte transfer. Standard import is `zstd -dc FILE | sudo nix-store --import`; verify the resulting path and requisites, preserve authentication policy, and never turn off Nix trust checks. Standard generation profile/boot/switch is documented in [golden replay and recovery](https://github.com/drunkod/vlenovo-nixos-tablet/blob/8a422fd2acc35caf6a27cf4833491835d35b8165/docs/GOLDEN_GENERATION_58.md#L33-L49); it must be executed only on the confirmed intended tablet.

Keep generation 58 available through GRUB (and older recovery roots). From a working trusted session, the documented standard rollback is:

```sh
sudo nix-env -p /nix/var/nix/profiles/system --switch-generation 58
sudo /nix/var/nix/profiles/system-58-link/bin/switch-to-configuration switch
```

Previous generation 58 system: `/nix/store/6mx70c7wm276rax10m7hcpzdsli2ndzb-nixos-system-vlenovo-25.05.20250708.88983d4`. Do not garbage-collect recovery roots before acceptance.

## What this record does and does not preserve

The separate record branch preserves exact observed deployment evidence and source/receipt hashes. It is not a full reproducible source snapshot: the retained viewport patch, actual HP system configuration/SSH-preservation module, complete manifest, and binary archive are not committed by this document. A separate sanitized source backup would require retaining the actual verified files, excluding device-specific data and authentication material. The earlier external raw image is a different artifact from this corrected normal NixOS generation; do not treat it as the gen62 binary backup. Neither raw image nor writable user data, passwords, private credentials, network identifiers or keys are published.
