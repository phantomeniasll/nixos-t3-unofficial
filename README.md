# Unofficial NixOS package for T3 Code

**This is an unofficial project. It is not affiliated with, endorsed by, or
maintained by T3 Tools, Inc.** T3 Code and T3 Connect are their trademarks.

A Nix flake that installs the [T3 Code](https://github.com/pingdotgg/t3code)
desktop app and `t3` command on NixOS, set up so T3 Connect works. T3 Connect
lets you reach T3 Code on this machine from your phone or another computer.

It packages upstream's stable AppImage, downloaded from upstream's GitHub release
when you build. x86_64 Linux only.

nixpkgs also has T3 Code, as `t3code`, and that is what upstream recommends for
NixOS. This flake exists to follow new releases faster. Install one or the
other, not both.

## Install

Add the input to your system flake:

```nix
inputs.t3code.url = "github:phantomeniasll/nixos-t3-unofficial";
```

Then add **one** of the two modules.

With Home Manager, in your home configuration:

```nix
{ inputs, ... }: {
  imports = [ inputs.t3code.homeModules.default ];
}
```

This needs `inputs` in Home Manager's `extraSpecialArgs`.

Without Home Manager, in your system configuration:

```nix
{ inputs, ... }: {
  imports = [ inputs.t3code.nixosModules.default ];
}
```

This needs `inputs` in `nixosSystem`'s `specialArgs`. Log out and back in after
the first switch. The module applies to every user who logs in.

Both modules replace an existing `~/.t3/bin/t3` without a backup. That is
normally the launcher the app generated.

Rebuild, then open T3 Code from your app menu or run `t3-code`. It drives coding
agents you already have, so install and sign in to at least one, such as
`claude-code` or `codex` from nixpkgs.

To try the app without installing it, run
`nix run github:phantomeniasll/nixos-t3-unofficial`.

## Turn on T3 Connect

Signing in is the one part Nix can't do for you.

1. Run `t3 connect link` in a terminal and sign in. Add `--headless` to sign in
   with a URL and code on another device.
2. Quit T3 Code completely and reopen it. The tunnel starts with the app. This
   stops any agents that are running.
3. Wait a minute, then run `t3 connect status`. It should end with
   `✓ Other devices can reach this machine`.
4. On your other device, open T3 Code, sign in to the same T3 account and pick
   this machine. Approve the device here if T3 Code asks.

To turn it off, run `t3 connect unlink`, or `t3 connect logout` to also remove
the stored sign-in.

### Good to know

- **Don't run `t3 up`, plain `t3 connect`, `t3 service install` or `t3 update`.**
  They set up or update a separate copy of T3 Code outside Nix. Use
  `t3 connect link` instead.
- **T3 Code must be open and the machine awake** for other devices to reach it.
  There is no background service.
- **If `t3 connect status` reports a DNS problem right after a restart**, such as
  an address missing from public DNS or an old cached answer, you probably
  checked too early. It usually clears within about 30 minutes. Until then, try
  from another network, such as mobile data. If it lasts longer, restart T3 Code.
- **`sudo` doesn't work in T3 Code's terminals or for its agents**, because the
  app runs in a sandboxed FHS environment. Use a normal terminal.
- **Some system-wide settings don't reach agents started from T3 Code**:
  `/etc/gitconfig`, `/etc/ssh` and `/etc/claude-code` aren't visible there,
  including any Claude Code restrictions your administrator set. Settings in your
  home directory work as usual.

## What this changes from upstream

- Telemetry from the desktop app and its server is off, through environment
  variables and a managed policy that T3 Code reads. T3 Code shows the policy as
  managed by "nixos-t3-unofficial". It replaces any
  `/etc/t3code/policy.json` on your system. It doesn't cover the mobile app,
  `app.t3.codes` or the coding agents themselves.
- The in-app updater is off, because Nix owns the installed version.
- The T3 Connect tunnel uses `cloudflared` from nixpkgs instead of a copy that
  T3 Code downloads.
- `t3` runs inside the same FHS environment as the app. The launcher the app
  writes to `~/.t3/bin/t3` doesn't work on NixOS, so the modules replace it.

If you make this flake's `nixpkgs` follow your own, check that yours has
`cloudflared` 2026.10.3 or newer, the oldest version T3 Code accepts.

## Update

In your system flake, run this and rebuild:

```sh
nix flake update t3code
```

The in-app updater is off, so you get new T3 Code versions, security fixes
included, only once this repository has them. Fork it if you want to move faster.

To pin a new release here or in a fork:

1. Run `./update`. It writes the latest stable release to `source.json`, using
   the SHA-512 that upstream publishes, and needs `curl` and `python3`.
2. Run `nix flake update` to refresh `cloudflared` and the other libraries.
3. Run `nix build`, then commit.

## License

The packaging files in this repository are under the [MIT License](LICENSE).
T3 Code itself is not included here and has its own
[license](https://github.com/pingdotgg/t3code/blob/main/LICENSE) and
[trademark policy](https://github.com/pingdotgg/t3code/blob/main/TRADEMARK.md).
