{ inputs, ... }:
{
  den.aspects.dev.reverse-engineering.homeManager =
    { pkgs, ... }:
    let
      rea-upstream = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.rea;
      rea = pkgs.symlinkJoin {
        name = "rea-ghidra-${rea-upstream.version}";
        paths = [ rea-upstream ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          for b in rea rea-agents; do
            wrapProgram $out/bin/$b \
              --set-default GHIDRA_INSTALL_DIR ${pkgs.ghidra}/lib/ghidra \
              --set-default JAVA_HOME ${pkgs.jdk25}/lib/openjdk \
              --set-default REA_ANALYSIS_PROVIDER ghidra
          done
        '';
      };
    in
    {
      home.packages = [
        rea
        pkgs.ghidra
        pkgs.rizin
      ];
    };
}
