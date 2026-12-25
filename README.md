# TM (Simple Task manager)

- A project-specific task and issue manager with a file structure storage system made in Jai.
- Fast cli tool
- Made in Jai

## Idea and description
A minimal, local project filesystem oriented task manager with permanent short identifiers,simple file based storage and a developer friendly cli.

## Basic Ideation

- Each project its own local tasks/ folder with its individual tasks file with name hexadecimal hash like names.
- tasks/ 
  -> a34t3e/main.md
  -> b3saev/main.md
--> Points about id
- IDs permanent,unique and 8-12 hexadecimal.
- Task content might change but not ids.

## Usage
```bash
tm init
tm edit a7345a1
tm edit a77 //Also accepted as a prefix matching.
tm edit a //If multiple commits are present will show choice.
tm add Fix compiler
tm list
tm show a7f2
tm edit a7f
tm delete a7f
tm toggle a7g45e
tm help

```

## Installation

### Option 1: Install script (Linux)

The scripts download the release binary and install it to `~/.local/bin/tm`.

**x86_64:**
```bash
curl -fsSL https://raw.githubusercontent.com/Nulldonut/tm/main/install/linux-x86_64.sh | sh
```

**ARM64 (aarch64):**
```bash
curl -fsSL https://raw.githubusercontent.com/Nulldonut/tm/main/install/linux-aarch64.sh | sh
```

Not sure which one you need? Run `uname -m`. `x86_64` means the first script, `aarch64` or `arm64` means the second.

If you'd rather read the script before running it:
```bash
git clone https://github.com/Nulldonut/tm.git
cd tm
less install/linux-x86_64.sh
sh install/linux-x86_64.sh
```

If the script prints a warning that `~/.local/bin` is not in your `PATH`, add this line to your `~/.bashrc` or `~/.zshrc` and restart your shell:
```bash
export PATH="$HOME/.local/bin:$PATH"
```

Check that it works:
```bash
tm help
```

### Option 2: Manual download

Download the binary for your system from the [releases page](https://github.com/Nulldonut/tm/releases), then:
```bash
chmod +x tm-v0.0.4-linux-x86_64
mv tm-v0.0.4-linux-x86_64 ~/.local/bin/tm
```

### Getting started

```bash
cd your-project
tm init            # creates ./tasks
tm add "Fix compiler"
tm list
```

Read [semantics.md](https://github.com/NullDonut/tm/blob/main/semantics.md) for all command list and how it works

### Uninstall

```bash
rm ~/.local/bin/tm
```

## Extra References

### For more info on semantics and working refer [semantics.md](https://github.com/NullDonut/tm/blob/main/semantics.md) that i wrote for this proj
### Image gallery [image-gallery.md](https://github.com/NullDonut/tm/blob/main/image-gallery.md)
### For a bit of devlog and backgroud read [background.md](https://github.com/NullDonut/tm/blob/main/background.md)
