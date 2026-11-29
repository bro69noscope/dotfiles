#Include paths.ahk

SharedPath(key) {
  return StrReplace(IniRead(SharedPathsFile, "paths", key), "/", "\")
}

SharedPaths(section) {
  paths := []
  for kv in ReadIniSection(SharedPathsFile, section)
    paths.Push(StrReplace(kv[2], "/", "\"))
  return paths
}
