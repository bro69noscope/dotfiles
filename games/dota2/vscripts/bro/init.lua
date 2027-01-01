-- Register every bro command. Run again after an edit to load the new code.
BroCommands = BroCommands or {}

-- Console command "bro_<name>". Run again to replace fn: the command stays registered once.
function BroCommand(name, fn, help)
  local isNew = not BroCommands[name]
  BroCommands[name] = fn

  if isNew then
    Convars:RegisterCommand("bro_" .. name, function(_, ...)
      BroCommands[name](...)
    end, help, 0)
  end
end

for _, name in ipairs({ "flee", "tpdemo", "pos", "fast" }) do
  package.loaded["bro/" .. name] = nil
  require("bro/" .. name)
end
