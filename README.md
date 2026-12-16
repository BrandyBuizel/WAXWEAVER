# WAXWEAVER [reweaved]
![waxweaver](https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/3599070/extras/444bcc1631004be78059731eb4e44089.avif?t=1766893565)

## Table of Contents

### [Latest Windows release](https://drive.google.com/file/d/1N-ZBVvFCFcz_Hi7fTy25ulFhLlgA8k2S/view?usp=sharing)

### [Latest Linux release](https://drive.google.com/file/d/1TbEmu3O5sT7U2Q5BqFQIdGbnyO6ga4gq/view?usp=sharing)

### [Latest MacOs release](https://drive.google.com/file/d/1vN9Iq0OXHCDwcNmVtub-lACVYqqwdJR-/view?usp=sharing)

* [How to Build](#how-to-build)
* [Intro to Modding](MODDING.md)
* [Ways to Contribute](CONTRIBUTING.md)

*Feel free to ask questions in our community **[Discord Server](https://discord.gg/ZpERRbpwrP)** <3*

## How to Build

open terminal in the `waxweaver` folder and type in the following commands in order:

```bash
git submodule add -b 4.2 https://github.com/godotengine/godot-cpp
cd godot-cpp
git submodule update --init
```

**Note that ```scons``` requires [Python](https://www.python.org/downloads/)!**

* Windows: `scons platform=windows`
* Linux: `scons platform=Linux`
* macOS: `scons platform=macos`

### GET EXTENSION API:
`godot-cpp/gdextension/extension_api.json` is the magic file!

#### For Windows:

```bash
scons platform=windows custom_api_file=godot-cpp/gdextension/extension_api.json
```

#### For macOS:

```bash
scons platform=macos arch=arm64 generate_bundle=yes custom_api_file=godot-cpp/gdextension/extension_api.json
```

### Ways to Contribute: [Report Bugs / Crashes](CONTRIBUTING.md#report-bugs-crashes) • [Improve the Documentation](CONTRIBUTING.md#improve-the-documentation) • [Submit Pull Requests](CONTRIBUTING.md#submit-pull-requests)
