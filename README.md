<p align="center">
  <img src="packaging/icon.svg" width="96" height="96" alt="Fast Discord logo">
</p>

<h1 align="center">Fast Discord</h1>

<p align="center">
  <b>A light, fast Discord app for Windows and Linux.</b><br>
  Written in Rust, with no web browser hidden inside.
</p>

<p align="center">
  <a href="#what-you-can-do">Features</a> ·
  <a href="#install-on-windows-10-or-11">Install</a> ·
  <a href="#is-it-safe-to-use">Safety</a> ·
  <a href="#common-questions">Questions</a>
</p>

<p align="center">
  <img src="docs/images/fast-discord.png" width="840" alt="Fast Discord showing a server's channels on the left, a conversation in the middle and the member list on the right">
</p>

## Why use it?

Discord's own app runs a full web browser in the background. Fast Discord draws
its own window instead, so it opens quickly and uses far less memory.

| | Discord's web app (Vesktop) | Fast Discord |
| --- | ---: | ---: |
| Memory when idle | 724 MB | **30 MB** |
| Memory in a call | 888 MB | **44 MB** |
| Memory while sharing your screen | 1,013 MB | **113 MB** |

The layout will feel familiar: servers on the left, channels beside them, and
your chat in the middle.

<sub>Measured by the Yapfast project, which this app is based on, in October
2026. Your numbers will vary with your PC, servers and DMs.
<a href="docs/measurements/README.md">How it was measured</a></sub>

## What you can do

- **Chat:** send, edit, reply, react, pin and forward messages, with files,
  stickers and custom emoji.
- **Talk:** join voice channels and DM calls, with noise suppression and
  push-to-talk.
- **Share:** stream your screen, turn on your camera, and watch several streams
  at once.
- **Find GIFs fast:** your favorites are saved on your PC, so they show up
  right away.
- **Use forums, threads and polls:** browse posts, reply and vote.
- **Run a server:** manage roles, channels, invites, emoji and bans.
- **Make it yours:** pick one of ten themes or create your own.
- **Switch accounts:** link more than one and move between them.

<p align="center">
  <img src="docs/images/features/voice.webp" width="720" alt="A voice channel with seven people, two with their cameras on">
</p>

### Not ready yet

- Discord Activities
- Creating and changing server folders
- The forms some servers ask new members to fill in

For these, use Discord in your browser.

## Install on Windows 10 or 11

1. Download `Fast-Discord-0.4.1-windows-x64-setup.exe` from the
   [latest release](https://github.com/mogdho/FastDiscord/releases/latest) and
   run it.
2. Follow the steps in the setup window. You can choose the folder, a desktop
   icon, and whether the app starts with Windows.
3. Click **Finish**, and Fast Discord opens.

It installs just for you, so Windows doesn't ask for an administrator password.
The installer isn't signed, so Windows may show a "Windows protected your PC"
message. If you trust where you got the file, choose **More info**, then
**Run anyway**.

**To open it later:** use the Start menu or the desktop icon.

**To update:** run a newer installer. Your login and settings stay.

**To uninstall:** go to **Windows Settings → Apps → Installed apps**, find
**Fast Discord**, and choose **Uninstall**. Your saved login and settings stay
on the PC. To remove your login too, unlink your account in the app's settings
first.

### Build the installer

You only need this if you want to make the setup file yourself.

**1. Install the tools**

- [Rust](https://rustup.rs)
- [Visual Studio Build Tools](https://visualstudio.microsoft.com/downloads/),
  with **Desktop development with C++** selected
- [LLVM](https://github.com/llvm/llvm-project/releases)
- [NASM](https://www.nasm.us)
- [Python](https://www.python.org/downloads/) 3.11 or newer

**2. Run the build script**

Open PowerShell in this folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-windows-installer.ps1
```

The first build takes a while. When it finishes, the setup file is in
`target\dist\discord`. If it stops with an error, check the
[Windows build guide](docs/building.md#windows).

## Run on Linux

Install [Nix](https://nixos.org), then run this from the project folder:

```sh
nix develop path:./nix --command cargo run --locked --profile fast
```

## Sign in

Fast Discord shows a QR code. On your phone, open Discord, go to
**Settings → Scan QR Code**, and point the camera at it.

Just want to look around first? Add `-- --preview` to a `cargo run` command to
open the app with sample chats and no account:

```sh
cargo run --locked --profile fast -- --preview
```

## Is it safe to use?

> [!WARNING]
> Discord's Terms of Service don't allow third-party apps like this one. Using
> it puts your account at some risk of being suspended. If losing your account
> would be a serious problem, use Discord's official app.

As for your data:

- **Your password stays private.** You sign in with a QR code, so the app never
  sees it.
- **Your login stays on your computer**, in the system's own credential store.
- **Your messages go straight to Discord**, with no other server in between.
- **There is no tracking.** The app sends no analytics or crash reports.

## Common questions

<details>
<summary><b>Why do some folders still say "yapfast"?</b></summary>

<br>

Fast Discord is based on Yapfast. The source folders, the data folder and the
saved login keep the old name, so existing logins and settings carry on
working.

</details>

<details>
<summary><b>Should I turn on "Check for updates"?</b></summary>

<br>

Better not to. It looks for releases of the original Yapfast, not of Fast
Discord. To update, run the
installer from a newer [release](https://github.com/mogdho/FastDiscord/releases).

</details>

<details>
<summary><b>Can I use Vencord plugins?</b></summary>

<br>

No. Those plugins need a web browser engine, and Fast Discord doesn't have one.

</details>

<details>
<summary><b>Does it work on a Mac?</b></summary>

<br>

Not yet.

</details>

## For developers

```sh
cargo test --locked --profile fast --workspace
```

| Guide | What it covers |
| --- | --- |
| [Contributing](CONTRIBUTING.md) | Checks to run and how changes are reviewed |
| [Architecture](docs/architecture.md) | How the code is organized |
| [Building](docs/building.md) | Tools, build options and releases |
| [Development](docs/development.md) | Day-to-day work and local test servers |
| [Discord features](docs/discord/README.md) | What works and what's planned |

### Without Nix

On Linux you can also build with plain Cargo. Install Rust with
[rustup](https://rustup.rs), plus the libraries listed in
[`packaging/arch/PKGBUILD`](packaging/arch/PKGBUILD), then run
`cargo run --locked --profile fast`.

## Credits and license

Fast Discord is a modified version of
[Yapfast](https://github.com/yapfast/yapfast), with a new name and logo. Most of
the work is theirs, and it builds on [iced](https://iced.rs),
[LiveKit](https://livekit.io),
[DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) and
[Discord Userdoccers](https://docs.discord.food).

It is free software under the [GNU General Public License](LICENSE), version 3
or later.

<sub>Fast Discord is not affiliated with or endorsed by Discord Inc. Discord is a
trademark of Discord Inc.</sub>
