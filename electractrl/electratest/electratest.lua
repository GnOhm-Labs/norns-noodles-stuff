-- electratest
-- checks an Electra One with
-- the electractrl mod
--
-- touch everything on the
-- Electra: each line turns
-- to OK when it arrives
--
-- it picks its own knobs
-- and X/Y slots, nothing
-- to set up
--
-- SEQ: press RUN with "to"
-- on Script to hear it, then
-- press RUN again to stop

engine.name = "PolyPerc"

local g, a
local seen = {}
local held = {}
local ring = {1, 1, 1, 1}
local last = "touch something on the Electra"
local volume, clock_id
local note_at          -- the beat of the sequencer's last note

local ITEMS = {
  {"grid", "GRID pad"}, {"arc", "ARC turn"}, {"enc", "E1-E3"}, {"key", "K2 K3"},
  {"knob", "CC knobs"}, {"xy", "XY pad"}, {"vol", "volume"}, {"mute", "mute"},
  {"seq", "SEQ run"}, {"stop", "SEQ stop"},
}
local KNOBS = {"cutoff", "release", "gain", "pw", "five", "six", "seven", "eight"}

local function got(what, text)
  seen[what] = true
  last = text
end

-- knobs 1-8 and the first X and Y slot, in the file the mod reads. left alone if it is there
local function pick_knobs()
  util.make_dir(_path.data .. "electractrl")
  local path = _path.data .. "electractrl/" .. norns.state.shortname .. ".txt"
  if util.file_exists(path) then return end
  local f = io.open(path, "w")
  if not f then return end
  for k, id in ipairs(KNOBS) do f:write(k, "\t", id, "\t100\n") end
  f:write("17\tpad_x\t100\n20\tpad_y\t100\n")
  f:close()
end

local function lights()
  g:all(0)
  for x = 1, 16 do g:led(x, 1, x); g:led(x, 8, 16 - x) end
  for k in pairs(held) do g:led((k - 1) % 16 + 1, (k - 1) // 16 + 1, 15) end
  g:refresh()
  for n = 1, 4 do
    a:all(n)
    for x = 0, 7 do a:led(n, ring[n] + x, 15) end
  end
  a:refresh()
end

function init()
  for k, id in ipairs(KNOBS) do
    params:add_control(id, "knob " .. k .. " " .. id, controlspec.new(0, 1, "lin", 0.001, 0.5))
    params:set_action(id, function(v)
      got("knob", string.format("knob %d  %.2f", k, v))
      if k == 1 then engine.cutoff(200 + v * 6000) end
      if k == 2 then engine.release(0.05 + v * 2) end
    end)
  end
  for _, id in ipairs({"pad_x", "pad_y"}) do
    params:add_control(id, id == "pad_x" and "pad X" or "pad Y", controlspec.new(0, 1, "lin", 0.001, 0.5))
    params:set_action(id, function(v) got("xy", string.format("%s  %.2f", id == "pad_x" and "X" or "Y", v)) end)
  end
  pick_knobs()

  g = grid.connect()
  g.key = function(x, y, z)
    held[(y - 1) * 16 + x] = z == 1 or nil
    if z == 1 then
      got("grid", "pad " .. x .. "," .. y)
      engine.hz(110 * 2 ^ ((x - 1 + (8 - y) * 5) / 12))
    end
    lights()
  end
  a = arc.connect()
  a.delta = function(n, d)
    ring[n] = (ring[n] - 1 + d // 4) % 64 + 1
    got("arc", "ring " .. n .. "  " .. d)
    lights()
  end

  -- the sequencer's notes come in as from a keyboard on MIDI port 1
  midi.connect(1).event = function(d)
    if d[1] & 0xf0 ~= 0x90 or d[3] == 0 then return end
    note_at = clock.get_beats()
    got("seq", "SEQ note " .. d[2])
    engine.hz(440 * 2 ^ ((d[2] - 69) / 12))
  end

  volume = params:get_raw("output_level")
  local muted_from
  clock_id = clock.run(function()
    while true do
      clock.sleep(1 / 10)
      local now = params:get_raw("output_level")
      if now ~= volume then
        if now == 0 then muted_from = volume
        elseif volume == 0 and muted_from then got("mute", "mute and back")
        else got("vol", "volume moved") end
        volume = now
      end
      -- quiet for longer than the longest step: it was stopped
      if note_at and clock.get_beats() - note_at > 5 then
        note_at = nil
        got("stop", "SEQ stopped")
      end
      lights()
      redraw()
    end
  end)
end

function enc(n, d)
  got("enc", "E" .. n .. "  " .. d)
end

function key(n, z)
  if z == 1 and n > 1 then got("key", "K" .. n) end
end

function redraw()
  screen.clear()
  local count = 0
  for i, item in ipairs(ITEMS) do
    local x, y = (i - 1) // 5 * 66, 7 + (i - 1) % 5 * 9
    local ok = seen[item[1]]
    if ok then count = count + 1 end
    screen.level(ok and 15 or 4)
    screen.move(x, y)
    screen.text((ok and "OK " or "-- ") .. item[2])
  end
  screen.level(10)
  screen.move(0, 54)
  screen.text(last)
  screen.level(15)
  screen.move(0, 63)
  screen.text(count == #ITEMS and "ALL " .. count .. " WORK" or count .. " of " .. #ITEMS)
  screen.update()
end

function cleanup()
  if clock_id then clock.cancel(clock_id) end
end
