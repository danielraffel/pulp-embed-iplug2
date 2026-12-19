# pulp-embed-iplug2

This repository is the iPlug2 adapter for `pulp-view-embed`. It mounts a Vellum-rendered design as the editor view in an iPlug2 plugin. Pulp supplies DSP, parameters, and state. Vellum supplies the imported UI and rendering.

The adapter uses the `pulp_view_embed.h` C ABI. It does not expose Vellum or Pulp C++ types to an iPlug2 translation unit.

## Support matrix

| Platform | Formats | CI status |
| --- | --- | --- |
| macOS arm64 | APP, VST3, AU, CLAP | Tested when the published iPlug2 checkout variable is configured. The adapter compile, Vellum import, and headless render checks run on every macOS job. |
| Windows x64 | APP, VST3, AU | Not supported yet. The Vellum SDK is not published for Windows. CI reports this as an explicit, non-required failure. |
| Linux x64 | APP, VST3, AU | Not supported yet. The Vellum SDK is not published for Linux. CI reports this as an explicit, non-required failure. |

iPlug2 format support also depends on the iPlug2 platform backend and its SDKs. The Windows and Linux jobs cannot build until Vellum publishes those SDK assets and backends.

## Requirements

- Vellum SDK 0.2.6 for macOS arm64.
- Pulp SDK 1.300.3 with the format and state targets used by `pulp-view-embed`.
- A Vellum-backed `pulp-view-embed` checkout. Set `PULP_VIEW_EMBED_DIR` or pass `-DPULP_VIEW_EMBED_DIR`.
- iPlug2 with its prebuilt dependencies and VST3 SDK for the plugin example.

The C ABI header remains `pulp_view_embed.h`. Pin `PULP_VIEW_EMBED_DIR` to the Vellum-backed port commit when that port lands. Do not use a legacy Pulp-UI checkout for this adapter.

## Quickstart

Import a design with the Pulp importer, using Vellum's design import output as the source for the embed bundle.

```bash
pulp import-design --from figma-plugin --file scene.pulp.json --emit js --output bundle/ui.js
```

Configure and build the adapter checks.

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk" \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed
cmake --build build
ctest --test-dir build --output-on-failure
```

Build the example plugin in all iPlug2 formats.

```bash
cmake -S example -B example/build -DCMAKE_BUILD_TYPE=Release \
  -DIPLUG2_DIR=/path/to/iPlug2 \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk"
cmake --build example/build
```

The example uses the imported fixture at `fixtures/figma-vst-style/bundle` from `pulp-view-embed`. Run the standalone headless check on macOS.

```bash
PULP_EMBED_SELFCHECK=1 \
  example/build/out/PulpEmbedIPlug.app/Contents/MacOS/PulpEmbedIPlug
```

A passing check prints `liveCapture=ok` and `deterministic=ok`. It verifies that the embedded view was created, attached, sized, and rendered non-blank through an offscreen capture.

## Adapter lifecycle

`PulpEmbedEditor` owns the C ABI view. Construct it with an imported bundle directory or DesignIR path. Call `open(parent)`, `resize(width, height, scale)`, `tick()`, and `close()` from the iPlug2 editor lifecycle. The parent handle is opaque to the C++ adapter. The platform implementation in `pulp-view-embed` maps it to `NSView*`, `HWND`, or X11 `Window`.

The adapter supports iPlug2 parameter binding, text-field state callbacks, display text, host actions, resize hints, and native-view factories. The binding test runs without the iPlug2 SDK by using a small delegate with the iPlug2 callback surface.

## Migration from the old Pulp-UI adapter

Replace the old Pulp-UI dependency with the Vellum-backed `pulp-view-embed` checkout. Keep the `PulpEmbedEditor` lifecycle calls and the iPlug2 parameter map. Point `PULP_VIEW_EMBED_DIR` at the pinned Vellum port and rebuild the plugin. Remove direct includes of Pulp UI C++ headers. Only `pulp_view_embed.h` and the adapter header belong in the plugin target.

## CI

The macOS job downloads and verifies the published Vellum and Pulp SDK archives, runs the Vellum design-import check, builds the adapter, and runs the headless render tests. When `IPLUG2_REPO` is configured, it also builds APP, VST3, AU, and CLAP and runs the standalone capture check. Windows and Linux jobs fail with an explicit unpublished-SDK message and are non-required until those SDKs exist.

The browser check is intentionally not part of CI. Host finisher instructions belong in `../NEEDS-LEAD.md`.

## Superseded org-move work

This branch carries the changes from the stale org-move pull request for this repository and supersedes that stale org-move PR. The coordinated update also supersedes the stale org-move pull requests for the JUCE and template repositories in the matching sibling lanes.
