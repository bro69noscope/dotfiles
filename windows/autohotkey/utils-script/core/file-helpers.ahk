FindUp(startDir, relPath) {
  dir := startDir
  Loop {
    if FileExist(dir "\" relPath)
      return dir "\" relPath
    parent := RegExReplace(dir, "\\[^\\]+$")
    if (parent = dir)
      return ""
    dir := parent
  }
}

ReadIniSection(file, section) {
  pairs := []
  try text := IniRead(file, section)
  catch
    return pairs

  for line in StrSplit(text, "`n", "`r") {
    kv := StrSplit(line, "=", " `t", 2)
    if (kv.Length = 2)
      pairs.Push(kv)
  }
  return pairs
}
