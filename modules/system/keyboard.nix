# The Swiss German keyboard layout, for the text console.
{ ... }:

{
  # The initrd's console counts, which makes this the layout the LUKS passphrase
  # prompt uses -- so it has to be right before a passphrase is ever set, not
  # merely before it is next typed. kbd has no "ch" keymap; "sg" is its name for
  # this one.
  #
  # Nothing here reaches the compositor. mango reads its own layout from
  # home/.config/mango/config.conf, which has to work on a machine with no Nix
  # at all and so cannot be derived from this.
  console.keyMap = "sg";
}
