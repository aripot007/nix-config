{
  lib,
  stdenv,
  fetchFromGitea,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_10,
  pnpmConfigHook,
  nodejs,
  jq,
  tidal-cycles-full,
}:

let
  dirtSamples = tidal-cycles-full.dirt-samples;

  uzuDrumkit = fetchFromGitHub {
    owner = "tidalcycles";
    repo = "uzu-drumkit";
    rev = "2f3e05c70ab4d73ad053a1467adec89bd27377a0";
    hash = "sha256-/3gVG7b90jlpXXAgLtP/dwckkW1LWEW4T9VsBCD7VNk=";
  };

  # Offline prebake: register built-in WebAudio/ZZFX synths and load Dirt-Samples + uzu-drumkit
  # from the local static server instead of fetching from strudel.b-cdn.net.
  offlinePrebake = ''
    import { Pattern, noteToMidi, valueToMidi } from '@strudel/core';
    import { registerSynthSounds, registerZZFXSounds, samples } from '@strudel/webaudio';
    import { registerSamplesFromDB } from './idbutils.mjs';
    import './piano.mjs';
    import './files.mjs';

    const { BASE_URL } = import.meta.env;
    const baseNoTrailing = BASE_URL.endsWith('/') ? BASE_URL.slice(0, -1) : BASE_URL;

    export async function prebake() {
      await Promise.all([
        registerSynthSounds(),
        registerZZFXSounds(),
        registerSamplesFromDB(),
      ]);
      // Load Dirt-Samples first, then uzu-drumkit so Strudel's default drum names stay punchy.
      await samples(
        `''${baseNoTrailing}/samples/Dirt-Samples/strudel.json`,
        `''${baseNoTrailing}/samples/Dirt-Samples/`,
        { prebake: true },
      );
      await samples(
        `''${baseNoTrailing}/samples/uzu-drumkit/strudel.json`,
        `''${baseNoTrailing}/samples/uzu-drumkit/`,
        { prebake: true, tag: 'drum-machines' },
      );
    }

    const maxPan = noteToMidi('C8');
    const panwidth = (pan, width) => pan * width + (1 - width) / 2;

    Pattern.prototype.piano = function () {
      return this.fmap((v) => ({ ...v, clip: v.clip ?? 1 }))
        .s('piano')
        .release(0.1)
        .fmap((value) => {
          const midi = valueToMidi(value);
          const pan = panwidth(Math.min(Math.round(midi) / maxPan, 1), 0.5);
          return { ...value, pan: (value.pan || 1) * pan };
        });
    };
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "strudel-web";
  version = "0-unstable-2026-12-10";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "uzu";
    repo = "strudel";
    rev = "832b8d52f87c4a0674333bdb1a5c3ce60c12ee11";
    hash = "sha256-Is4vKSAPNo4yh3ja/6GNgFHMKCThQgDUd7SB+63/TJ8=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = "sha256-xcIuqkIgkAgzez8zrPFt0ti61zFuTiKAYop1qOOiFFM=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm_10
    pnpmConfigHook
    jq
  ];

  env = {
    NODE_OPTIONS = "--max-old-space-size=4096";
    ASTRO_TELEMETRY_DISABLED = "1";
    STRUDEL_SITE = "http://127.0.0.1:4321/";
    STRUDEL_BASE = "/";
  };

  postPatch = ''
    cat > website/src/repl/prebake.mjs << 'EOF'
    ${offlinePrebake}
    EOF
  '';

  buildPhase = ''
    runHook preBuild
    pnpm run jsdoc-json
    pnpm --dir website run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/samples/Dirt-Samples" "$out/samples/uzu-drumkit"
    cp -r website/dist/. "$out/"

    for entry in ${dirtSamples}/quark/Dirt-Samples/*; do
      name="$(basename "$entry")"
      if [ "$name" != "strudel.json" ]; then
        ln -s "$entry" "$out/samples/Dirt-Samples/$name"
      fi
    done
    jq '._base = "/samples/Dirt-Samples/"' \
      ${dirtSamples}/quark/Dirt-Samples/strudel.json \
      > "$out/samples/Dirt-Samples/strudel.json"

    for entry in ${uzuDrumkit}/*; do
      name="$(basename "$entry")"
      if [ "$name" != "strudel.json" ]; then
        ln -s "$entry" "$out/samples/uzu-drumkit/$name"
      fi
    done
    jq '._base = "/samples/uzu-drumkit/"' \
      ${uzuDrumkit}/strudel.json \
      > "$out/samples/uzu-drumkit/strudel.json"

    runHook postInstall
  '';

  meta = {
    description = "Strudel live coding web REPL built for 100% local offline use";
    homepage = "https://strudel.cc";
    license = lib.licenses.agpl3Only;
  };
})
