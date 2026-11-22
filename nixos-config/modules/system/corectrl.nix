# modules/system/corectrl.nix
{ ... }:

{
  # CoreCtrl - GUI for controlling hardware performance (AMD GPUs/CPUs)
  programs.corectrl.enable = true;

  # Allow the primary user to use corectrl without password prompt
  users.users.stamno.extraGroups = [ "corectrl" ];
}
