# The shell's QML tree as a store path. Generated singletons are not in it: they come
# from Neticus.Generated, on the import path.
{
  runCommand,
  src,
}:
runCommand "neticus-shell" { } ''
  cp -r ${src} $out
''
