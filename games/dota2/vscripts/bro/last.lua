BroCommands = BroCommands or {}

local function run(name, args)
  BroLast = { name = name, args = args }
  BroCommands[name](unpack(args))
end

-- Run the script again to replace fn: the console command stays registered once
function BroCommand(name, fn, help)
  local isNew = not BroCommands[name]
  BroCommands[name] = fn

  if isNew then
    Convars:RegisterCommand("bro_" .. name, function(_, ...)
      run(name, { ... })
    end, help, 0)
  end
end

if not BroLastOn then
  BroLastOn = true

  Convars:RegisterCommand("bro_last", function()
    if BroLast then
      run(BroLast.name, BroLast.args)
    end
  end, "Run the last bro command again", 0)
end
