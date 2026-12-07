# AI related background services
# Eventually, would be nice to make these Daemon-less
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.modules.services.ai;
in
{
  options.modules.services.ai = {
    enable = lib.mkEnableOption "Enable the AI services module";
  };

  config = lib.mkIf cfg.enable {
    services.llama-cpp = {
      enable = true;
      settings.models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" {
        # Requires 8GB VRAM
        "Qwen4-35B-A3B-GGUF" = {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";
          # Display name on llama UI
          alias = "qwen4";
          n-cpu-moe = "12";
          override-tensor = "per_layer_token_embd=CPU";
          spec-type = "draft-mtp";
          spec-draft-n-max = "2";
          ctx-size = "131072";
          flash-attn = "on";
          # Optimization parameters
          temp = "1.0";
          top-p = "0.95";
          top-k = "20";
          min-p = "0.0";
        };
      };
    };

    # For some unknowable reason, services.llama-cpp.enable = true; does not add llama-cli to PATH.
    environment.systemPackages = [
      config.services.llama-cpp.package
    ];
  };
}
