# Every file below a directory, as paths relative to it.
#
# Built up from `readDir`'s plain directory entry names rather than by
# subtracting a prefix from the absolute paths: a string sliced out of a store
# path keeps a reference to it, and `home.file` refuses such a string as a key.
# Anything that is not a directory is one entry, symbolic links included.
#
# Usage: `import ./tree.nix lib root`, where `root` is a store path.
lib: root:

let
  below =
    dir: prefix:
    lib.concatLists (
      lib.mapAttrsToList (
        name: type:
        let
          target = if prefix == "" then name else "${prefix}/${name}";
        in
        if type == "directory" then below (dir + "/${name}") target else [ target ]
      ) (builtins.readDir dir)
    );
in

below root ""
