{ config, ... }: {
  imports = [
    ./sops.nix
  ];

  terraform = {
    required_providers = {
      github = {
        source = "integrations/github";
      };
    };
  };

  provider = {
    github = {
      token = config.data.sops_file.secrets "data[\"github.token\"]";
    };
  };

  resource = {
    github_repository.embark-grep = {
      name = "embark-grep.el";
      description = "Embark target for grep-mode buffers.";
      visibility = "public";
    };
  };
}
