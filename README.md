# pulp-embed-iplug2

This repository provides an iPlug2 adapter for the `pulp_view_embed.h` C ABI. It mounts a Vellum-rendered design as an iPlug2 editor view. The adapter does not expose Vellum or Pulp C++ types to an iPlug2 translation unit.

## Support matrix

| Platform | Formats | Evidence in this round |
| --- | --- | --- |
| macOS arm64 | APP, VST3, AU, CLAP | Adapter checks passed locally with the published SDKs. Format builds and the offscreen render check run in the macOS CI job when `IPLUG2_REPO` is configured. |
| Windows x64 | APP, VST3, AU | Not run. The Vellum SDK release used here has no Windows asset. |
| Linux x64 | APP, VST3, AU | Not run. The Vellum SDK release used here has no Linux asset. |

The Windows and Linux rows do not claim support.

## Requirements

- Vellum SDK 0.2.6 for macOS arm64.
- Pulp SDK 1.300.4 for macOS arm64.
- The Vellum-backed `pulp-view-embed` checkout at `895394d13409ab9db8bdc2fd86dfabecd3f2f3dd`.
- iPlug2 with its prebuilt dependencies and VST3 SDK for the plugin example.

The adapter uses the Vellum-backed port at the commit above. Do not use a legacy Pulp UI checkout.

## Adapter checks

Import a design with the Pulp importer, then configure and build the adapter.

```bash
pulp import-design --from figma-plugin --file scene.pulp.json --emit js --output bundle/ui.js
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk" \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed \
  -DVELLUM_SDK_DIR=/path/to/vellum-sdk
cmake --build build
ctest --test-dir build -LE gui --output-on-failure
```

The local non-GUI run for this round passed 4/4 tests. The Vellum port's GUI and offscreen render checks are CI tests because they create native views.

## iPlug2 example

```bash
cmake -S example -B example/build -DCMAKE_BUILD_TYPE=Release \
  -DIPLUG2_DIR=/path/to/iPlug2 \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk"
cmake --build example/build
```

The example declares APP, VST3, AU, and CLAP targets. The standalone capture check creates an application and must run on the macOS CI runner.

## Adapter lifecycle

Construct `PulpEmbedEditor` with an imported bundle directory or DesignIR path. Call `open(parent)`, `resize(width, height, scale)`, `tick()`, and `close()` from the iPlug2 editor lifecycle. The parent handle is opaque to the adapter.

The adapter also supports parameter binding, text-field state callbacks, display text, host actions, resize hints, and native-view factories. The binding test uses a small delegate and does not require the iPlug2 SDK.

## Migration

Replace the old Pulp UI dependency with the Vellum-backed `pulp-view-embed` checkout. Keep the `PulpEmbedEditor` lifecycle calls and parameter map. Remove direct Pulp UI C++ includes. The plugin target needs `pulp_view_embed.h` and the adapter header.

## CI

The macOS job downloads the pinned Pulp 1.300.4 and Vellum 0.2.6 release assets, verifies each archive against its release `SHA256SUMS`, checks out the Vellum port at `PULP_VIEW_EMBED_REF`, builds the adapter, and runs the tests. When `IPLUG2_REPO` is configured, it also builds the four iPlug2 formats and runs the offscreen capture check. The Windows and Linux jobs report that their Vellum SDK assets are unavailable.

The browser check is not run in this lane. Host browser check:

```bash
cd /path/to/pulp-embed-iplug2
cmake -S example -B example/build -DCMAKE_BUILD_TYPE=Release -DIPLUG2_DIR=/path/to/iPlug2 -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk"
cmake --build example/build
example/build/out/PulpEmbedIPlug.app/Contents/MacOS/PulpEmbedIPlug
```
