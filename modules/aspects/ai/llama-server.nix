{
  # Local LLM server (llama.cpp, Vulkan) with an OpenAI-compatible API on 127.0.0.1:8080, for
  # LunaTranslator under umu and anything else that speaks /v1/chat/completions.
  #
  # Never started on its own: the GPU stays free until asked for. One unit instance per model,
  # named after a GGUF in ~/.local/share/models (outside the nix store, so gc never drops it):
  #
  #   systemctl --user start llama-server@Hy-MT3-1.8B-Q4_K_M   # serves Hy-MT3-1.8B-Q4_K_M.gguf
  #   systemctl --user stop 'llama-server@*'
  #
  # Instances share the port, so run one at a time. The GPU is picked per host with
  # LLAMA_ARG_DEVICE (`llama-server --list-devices`).

  # Models are re-downloadable and large.
  den.aspects.ai.llama-server.backup = {
    home.exclude = [ ".local/share/models/" ];
  };

  den.aspects.ai.llama-server.homeManager =
    { pkgs, ... }:
    let
      llama-cpp = pkgs.llama-cpp-vulkan;
    in
    {
      home.packages = [ llama-cpp ];

      systemd.user.services."llama-server@" = {
        Unit.Description = "llama.cpp server for %i";
        Service = {
          Environment = [
            "LLAMA_ARG_HOST=127.0.0.1"
            "LLAMA_ARG_PORT=8080"
            "LLAMA_ARG_N_GPU_LAYERS=999"
          ];
          # --jinja: use the model's own chat template, which MT models depend on.
          ExecStart = "${llama-cpp}/bin/llama-server --model %h/.local/share/models/%i.gguf --jinja";
          Restart = "on-failure";
        };
        # No [Install] section: start by hand only.
      };
    };
}
