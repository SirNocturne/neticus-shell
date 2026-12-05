# The shell as one store path: the QML tree plus the generated singletons.
{
  runCommand,
  generated,
  src,
}:
runCommand "neticus-shell" {} ''
  cp -r ${src} $out
  chmod -R u+w $out
  mkdir -p $out/generated
  cp ${generated}/* $out/generated/
''
