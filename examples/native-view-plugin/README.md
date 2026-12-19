# native-view-plugin

This example is an iPlug2 plugin with APP, VST3, AU, and CLAP targets. Its editor uses a compiled Pulp `View` with two parameter-bound knobs. `PulpEmbedEditor` mounts that view through the `pulp_view_embed` C ABI and its native-view factory.

The example covers native-view binding, ABI v8 display text, host actions, and resize hints. The adapter's binding test covers the same surface with a small delegate and no iPlug2 checkout.

## Build

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DIPLUG2_DIR=/path/to/iPlug2 \
  -DPULP_VIEW_EMBED_DIR=/path/to/pulp-view-embed \
  -DCMAKE_PREFIX_PATH="/path/to/vellum-sdk;/path/to/pulp-sdk"
cmake --build build
```

## Render check

This command creates the standalone app. Run it on the macOS CI runner.

```bash
PULP_EMBED_SELFCHECK=1 build/out/PulpNativeViewIPlug.app/Contents/MacOS/PulpNativeViewIPlug
```

The self-check reports the number of bound parameters and whether live and deterministic captures are non-blank.

## Resources

iPlug2 locates per-format resource files by product name. Copy the templates from `../../example/resources/` and rename the `PulpEmbedIPlug` prefix to `PulpNativeViewIPlug`. Use the `Pnv1` AU subtype from `config.h`.

This scaffold is checked by `native-view-plugin-scaffold`. It was not compiled in this lane because no iPlug2 checkout was configured.
