# Sanitized source template. Supply verified local device values and a local
# authorized PUBLIC key file outside this repository. Never supply a private key.
{ withTelevision ? false, localRootDevice, localBootDevice, localSwapDevice,
  localHostName, localUser, localAuthorizedKeyFile }:
(import /nix/store/qgycgcsahrjgyjxyb48izl0lm7r02b80-source/nixos/lib/eval-config.nix {
  system = "x86_64-linux";
  modules = [ ./configuration.template.nix ./ssh-preserve.template.nix ];
  specialArgs = {
    inherit withTelevision localRootDevice localBootDevice localSwapDevice
      localHostName localUser localAuthorizedKeyFile;
  };
}).config.system.build.toplevel
