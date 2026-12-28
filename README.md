# WAXWEAVER [community edition]

![waxweaver](https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/3599070/extras/444bcc1631004be78059731eb4e44089.avif?t=1766893565)

## Table of Contents

* [How to Build](#how-to-build)
* [Intro to Modding](MODDING.md)
* [Ways to Contribute](CONTRIBUTING.md)

*Feel free to ask questions in our community **[Discord Server](https://discord.gg/ZpERRbpwrP)** <3*

## How to Build

[![godot-ci export](https://github.com/BrandyBuizel/WAXWEAVER/actions/workflows/godot-ci.yml/badge.svg?branch=main)](https://github.com/BrandyBuizel/WAXWEAVER/actions/workflows/godot-ci.yml)

Open Terminal in the `WAXWEAVER` folder and type the following commands in order:

```bash
git submodule add -f -b master https://github.com/godotengine/godot-cpp ./godot-cpp
git submodule update --init
git pull --recurse-submodules
```

`git clone https://github.com/godotengine/godot-cpp -b master`

**Note that ```scons``` requires [Python](https://www.python.org/downloads/)!**

* Windows: `scons platform=windows api_version=4.7`
* Linux: `scons platform=Linux api_version=4.7`
* macOS: `scons platform=macos api_version=4.7`
* web: `scons platform=web api_version=4.7`

### GET EXTENSION API:
[./godot-cpp/gdextension/README.md](./godot-cpp/gdextension/README.md) is the magic file to export your "`custom_api_file.json`"

```bash
godot --dump-extension-api --dump-gdextension-interface-json
scons target=template_debug custom_api_file=extension_api.json
scons target=template_release custom_api_file=extension_api.json
```

```bash
scons target=template_debug custom_api_file=godot-cpp/gdextension/extension_api-4-7.json
scons target=template_release custom_api_file=godot-cpp/gdextension/extension_api-4-7.json
```

```bash
scons api_version=4.7 --clean
scons api_version=4.7 compiledb=yes generate_bindings=yes debug_symbols=yes target=template_debug > build_debug.log 2>&1
scons api_version=4.7 compiledb=yes generate_bindings=yes target=template_release > build_release.log 2>&1
```

#### Run this to log compiling godot-cpp as single-threaded

```bash
scons api_version=4.7 -j1 > build.log 2>&1
```

#### For Windows:

```bash
scons platform=windows arch=x86_64 use_mingw=yes target=template_release custom_api_file=extension_api.json
```

#### For macOS:

```bash
scons platform=macos arch=arm64 target=template_release custom_api_file=extension_api.json
```

### Ways to Contribute

- [Report Bugs / Crashes](CONTRIBUTING.md#report-bugs-crashes)
• [Improve the Documentation](CONTRIBUTING.md#improve-the-documentation)
• [Submit Pull Requests](CONTRIBUTING.md#submit-pull-requests)
