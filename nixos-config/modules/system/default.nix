# modules/system/default.nix
{ ... }:

{
  imports = [
    ./base.nix
    ./desktop.nix
    ./networking.nix
    ./flatpack.nix
    ./kdeconnect.nix
    ./trezor.nix
    ./pulsar-mouse.nix
    ./corectrl.nix
  ];
}
