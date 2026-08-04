return function(mod)
  mod.options:define({
    { key = "interval_min", type = "choice", label = "AUTOSAVE EVERY",
      choices = { {"1 MIN","1"}, {"3 MIN","3"}, {"5 MIN","5"} },
      default = "3" },
    { key = "notify", type = "toggle", label = "SHOW SAVE TOAST", default = true },
  })

  local game
  local lastSave
  local battling = false

  mod.events:on("game.ready", function(payload)
    game = payload.game
    lastSave = love.timer.getTime()
  end)

  mod.events:on("save.loaded", function()
    lastSave = love.timer.getTime()
  end)

  mod.events:on("battle.started", function() battling = true end)
  mod.events:on("battle.ended", function() battling = false end)

  local function maybeAutosave()
    if not game or battling or not lastSave then return end

    local interval = tonumber(mod.options:get("interval_min")) * 60
    local now = love.timer.getTime()
    if now - lastSave < interval then return end
    lastSave = now

    local written = game:writeSave()
    if written ~= false and mod.options:get("notify") then
      -- opts.auto self-dismisses the box after `delay` frames once the
      -- text finishes typing -- the same mechanism vanilla uses for
      -- "Hey! Wait!"-style transient messages (src/render/TextBox.lua).
      -- 90 frames @ 60fps =~ 1.5s on screen.
      game.stack:push(mod.ui.TextBox.new(
        game, "Autosaving...\nGame saved!", nil, { auto = { delay = 90 } }))
    end
  end

  mod.hooks:wrap("input.step", function(next, gameSelf, dt)
    maybeAutosave()
    return next(gameSelf, dt)
  end)
end
