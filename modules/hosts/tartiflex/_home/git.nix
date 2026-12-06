{ ... }: {
  programs.git = {
    enable = true;
    settings = {
      user.name = "aripot007";
      user.email = "32022176+aripot007@users.noreply.github.com";
      core.editor = "nvim";
    };
  };
}
