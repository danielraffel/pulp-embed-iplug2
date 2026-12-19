# pulp-embed-iplug2

An iPlug2 adapter that puts a designed UI inside your plugin editor. Import a design from a tool such as Figma, mount it from the editor lifecycle, and bind its controls to your iPlug2 parameters by key. The adapter is a single header, `PulpEmbedEditor.h`, and no Vellum or Pulp C++ types appear in your iPlug2 translation units.

The view is rendered by [Vellum](https://github.com/Generous-Corp/vellum), a UI framework built as the front end for [Pulp](https://github.com/Generous-Corp/pulp), an audio plugin framework. The adapter talks to Vellum through the C ABI in [pulp-view-embed](https://github.com/danielraffel/pulp-view-embed).

Status: experiment. Not for production use.

## Support

| Platform | Formats | Built and tested in CI | Not supported yet |
|---|---|---|---|
| macOS arm64 | APP, VST3, AU, CLAP | Adapter tests, then the example plugin in all four formats and an offscreen capture check | |
| Windows x64 | APP, VST3, AU | Nothing. The job fails with "Vellum SDK ... not published" | Everything, until Vellum ships a Windows SDK |
| Linux x64 | APP, VST3, AU | Nothing. The job fails with "Vellum SDK ... not published" | Everything, until Vellum ships a Linux SDK |

AU is macOS only. The example build step in CI clones iPlug2 from `IPLUG2_REPO` (a repository variable, default `https://github.com/iPlug2/iPlug2.git`) at `IPLUG2_REF` (default `master`). Tests that create a window carry the `gui` label and run in GitHub CI only. Locally, use `ctest -LE gui`.

## Requirements

- Vellum SDK 0.2.6 and Pulp SDK v1.300.4, both for macOS arm64.
- A [pulp-view-embed](https://github.com/danielraffel/pulp-view-embed) checkout. CI pins commit `895394d13409ab9db8bdc2fd86dfabecd3f2f3dd`.
- For the example plugin: iPlug2 with its prebuilt dependencies and the VST3 SDK.
- CMake 3.24 or newer.

## Quickstart

Import a design, then build and test the adapter. The Vellum 0.2.6 SDK has no `vellum` binary yet. Until the launcher ships, run `python3 -s -E <vellum-sdk>/vellum_cli.py <command>` wherever this file says `vellum <command>`. python3 is required. The Figma importer drops audio widget bindings, so knobs are imported as plain shapes. Bind them by hand in code, as pulp-embed-juce-template does.

```bash
vellum create ui-project --directory ui-project --no-verify
vellum import --project ui-project --source-type figma-plugin scene.pulp.json --as main
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk" \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed
cmake --build build
ctest --test-dir build -LE gui --output-on-failure
```

Build the example plugin (APP, VST3, AU and CLAP):

```bash
cmake -S example -B example/build -DCMAKE_BUILD_TYPE=Release \
  -DIPLUG2_DIR=/path/to/iPlug2 \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk"
cmake --build example/build
```

Run the app with `PULP_EMBED_SELFCHECK=1` to capture the live view without a DAW:

```bash
PULP_EMBED_SELFCHECK=1 example/build/out/PulpEmbedIPlug.app/Contents/MacOS/PulpEmbedIPlug
```

## Using the adapter

Construct `PulpEmbedEditor` with the DesignIR path (`ui-project/design/ir/sources/main.designir.json`) or a bundle directory, then call it from the iPlug2 editor lifecycle:

```cpp
PulpEmbedEditor editor("ui-project/design/ir/sources/main.designir.json", 1000, 600);
editor.open(parent);              // NSView* from iPlug2's OpenWindow
editor.resize(w, h, scale);       // on host resize
editor.tick();                    // from your UI timer, about 30 Hz
editor.close();
```

It also supports parameter binding by key, text-field state, display text, host actions, resize hints and native-view factories. See the header for the full list. The binding test uses a small delegate and does not need the iPlug2 SDK.

## How it works

iPlug2 hands the editor a parent native window on open. The adapter creates a view through the `pulp_view_embed.h` C ABI and attaches it to that parent: `NSView*` on macOS, `HWND` on Windows and an X11 `Window` on Linux. Only the C header is included in adapter code.

## More

- [examples/native-view-plugin](examples/native-view-plugin/README.md): mounting a hand-built view.
- [NOTICE.md](NOTICE.md): third-party licenses.

## Migrating from the Pulp UI adapter

Point the build at a Vellum-backed pulp-view-embed checkout, keep the `PulpEmbedEditor` lifecycle calls and parameter map, and remove direct Pulp UI includes. Re-import designs with `vellum import`.
