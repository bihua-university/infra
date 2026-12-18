{
  modules,
  ...
}:

{
  imports = builtins.attrValues modules.snippets.cloud ++ [
    modules.trivial.allowUnfreeList
  ];

  networking.proxy.default = "http://192.168.114.1:8080";

  # manage hostname through nix options
  proxmoxLXC.manageHostName = true;
}
