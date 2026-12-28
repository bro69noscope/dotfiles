-- Register every bro command. Run again after an edit to load the new code.
for _, name in ipairs({ "flee", "tpdemo", "pos" }) do
  package.loaded["bro/" .. name] = nil
  require("bro/" .. name)
end
