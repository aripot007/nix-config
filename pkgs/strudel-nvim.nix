{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs,
  npmHooks,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "strudel-nvim";
  version = "0-unstable-2026-04-10";

  src = fetchFromGitHub {
    owner = "gruvw";
    repo = "strudel.nvim";
    rev = "3a7e62c9048a318281328ad08d6269e50b884cd3";
    hash = "sha256-qMcZYfQQiFWc+4gie4HncyL5+WJl3ojy+zB1dXlCrgA=";
  };

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    hash = "sha256-HF8mZImw3Q5m6x5sw3fMDpw3uC7LViyDvPNyCY4Vt4U=";
  };

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
  ];

  # Chromium is provided by the system/home; never download Puppeteer's bundled browser.
  env.PUPPETEER_SKIP_DOWNLOAD = "1";

  postPatch = ''
    # Upstream passes --strudel-url through path.join(), which collapses "http://" to "http:/".
    substituteInPlace js/launch.js \
      --replace-fail \
        'userConfig.strudelUrl = path.join(arg.replace(CLI_ARGS.STRUDEL_URL, ""))' \
        'userConfig.strudelUrl = arg.slice(CLI_ARGS.STRUDEL_URL.length)'

    # Pin the node binary so strudel.nvim works without polluting the global PATH.
    substituteInPlace lua/strudel/init.lua \
      --replace-fail \
        'local cmd = "node "' \
        'local cmd = "${nodejs}/bin/node "'
  '';

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r lua js node_modules package.json "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Neovim plugin integrating with Strudel live coding";
    homepage = "https://github.com/gruvw/strudel.nvim";
    license = lib.licenses.agpl3Only;
  };
})
