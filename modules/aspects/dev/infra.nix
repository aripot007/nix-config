{
  # Kubernetes, GitOps and IaC clients.
  den.aspects.dev.infra.unfree = [ "terraform" ];
  den.aspects.dev.infra.lazyvim-extras = [ "lang.terraform" ];
  den.aspects.dev.infra.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        kubectl
        kubelogin-oidc
        fluxcd
        terraform
        k9s
      ];
    };
}
