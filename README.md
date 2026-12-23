# T3 Code for NixOS

A Nix flake that installs the [T3 Code](https://github.com/pingdotgg/t3code)
desktop app and `t3` command on NixOS, set up so T3 Connect works. T3 Connect
lets you reach T3 Code on this machine from your phone or another computer.

This is an unofficial package of upstream's stable AppImage. x86_64 Linux only.

## Install

Add the input to your system flake:

```nix
inputs.t3code.url = "git+https://github.com/phantomeniasll/t3code-nix";
```

The repository is private, so you need to be a collaborator, and Git needs your
GitHub login. Run `gh auth login`, choose HTTPS and let it set up Git. Run Nix
as your own user, not with `sudo`, when it fetches this input. If you were sent
the folder instead, use `git+file:///path/to/t3code-nix`.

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
the first switch.

Rebuild, then open T3 Code from your app menu or run `t3-code`. It drives coding
agents you already have, so install and sign in to at least one, such as
`claude-code` or `codex` from nixpkgs.

To try the app without installing it, run `nix run` in this directory.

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
- **"The T3 Connect address is missing from public DNS"** right after a restart
  usually means you checked too early and your network cached the answer. It
  clears within about 30 minutes. Until then, try from another network, such as
  mobile data.

## What this changes from upstream

- Telemetry is off, through environment variables and a managed policy that T3
  Code reads. The policy is the `Managed policy applies` line that `t3` prints.
- The in-app updater is off, because Nix owns the installed version.
- The T3 Connect tunnel uses `cloudflared` from nixpkgs instead of a copy that
  T3 Code downloads.
- `t3` runs inside the same FHS environment as the app. The launcher the app
  writes to `~/.t3/bin/t3` doesn't work on NixOS, so the modules replace it.

If you make this flake's `nixpkgs` follow your own, check that yours has
`cloudflared` 2026.10.3 or newer, the oldest version T3 Code accepts.

## Update

`./update` pins the latest stable T3 Code release in `source.json`, using the
SHA-512 that upstream publishes. It needs `curl` and `python3`. Commit the
change, then in your system flake run:

```sh
nix flake update t3code
```

and rebuild.
