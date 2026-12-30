-- the SEQ page's 8 step sequencer, for a norns without Noodles. it is Noodles' own
-- (seq_engine.h and seq_win.cc) written in Lua: the same operations in, the same state
-- out, so the Electra cannot tell which it is talking to

local seq = {}

local MODES, DIVS, OUTS = 4, 6, 5
local BEATS = { [0] = 4, 2, 1, 0.5, 0.25, 0.125 }     -- beats in a step
-- bit n is n semitones above the root
local SCALES = { [0] = 0xfff, 0xab5, 0x5ad, 0x9ad, 0xaad, 0x6ad, 0x5ab, 0xad5, 0x6b5, 0x295, 0x4a9, 0x4e9 }

local s = {
  pitch = { 0, 3, 7, 12, -2, -5, -12, 5 }, on = { 1, 1, 1, 1, 1, 1, 1, 1 },
  mode = 0, div = 3, root = 0, scale = 2, out = 0, len = 8, range = 1,
  run = false, at = -1, back = false,
}

local player, watcher      -- the running clock
local sounding             -- { out, note } while a note is on
local dirty = false

local function file() return _path.data .. "electractrl/_seq" end

-- the nearest note of the scale, the lower one when two are as near
local function snap(semi)
  local lim, notes = 12 * s.range, SCALES[s.scale]
  semi = util.clamp(semi, -lim, lim)
  for d = 0, 11 do
    if notes >> (semi - d) % 12 & 1 == 1 and semi - d >= -lim then return semi - d end
    if notes >> (semi + d) % 12 & 1 == 1 and semi + d <= lim then return semi + d end
  end
  return semi
end

local function advance()
  local n = s.len
  if s.at >= n then s.at = n - 1 end      -- it was made shorter
  if n == 1 then s.at = 0
  elseif s.mode == 3 then s.at = math.random(0, n - 1)
  elseif s.mode == 1 then s.at = s.at <= 0 and n - 1 or s.at - 1
  elseif s.mode == 2 then                  -- ping pong: the ends play once
    if s.at < 0 then s.at, s.back = 0, false return end
    if s.at >= n - 1 then s.back = true end
    if s.at <= 0 then s.back = false end
    s.at = s.at + (s.back and -1 or 1)
  else s.at = (s.at + 1) % n end
end

-- out 0 is the script itself, as if played on a keyboard at its first MIDI port
local function send(out, note, velocity)
  local status = velocity > 0 and 0x90 or 0x80
  local port = midi.vports[out == 0 and 1 or out]
  if not port then return end
  if out == 0 then
    if port.event then
      local ok, err = pcall(port.event, { status, note, velocity })
      if not ok then print("electractrl seq: " .. tostring(err)) end
    end
  else
    port:send({ status, note, velocity })
  end
end

local function note_off()
  if sounding then send(sounding[1], sounding[2], 0) end
  sounding = nil
end

local function play()
  while s.run do
    advance()
    note_off()
    if s.on[s.at + 1] == 1 then
      sounding = { s.out, 48 + s.root + snap(s.pitch[s.at + 1]) }
      send(s.out, sounding[2], 100)
      clock.sleep(BEATS[s.div] / 2 * clock.get_beat_sec())
      note_off()
    end
    clock.sync(BEATS[s.div])
  end
end

local function halt()
  if player then clock.cancel(player) end
  player = nil
  note_off()
end

local function start()
  halt()
  if s.run then player = clock.run(play) end
end

local function save()
  if not dirty then return end
  dirty = false
  util.make_dir(_path.data .. "electractrl")
  local f = io.open(file(), "w")
  if not f then return end
  f:write(table.concat(s.pitch, " "), " ", table.concat(s.on, " "), " ",
    table.concat({ s.mode, s.div, s.root, s.scale, s.out, s.len, s.range }, " "), "\n")
  f:close()
end

local function load()
  local f = io.open(file())
  if not f then return end
  local v = {}
  for word in (f:read("l") or ""):gmatch("%S+") do v[#v + 1] = math.tointeger(tonumber(word)) end
  f:close()
  if #v ~= 23 then return end
  local function within(x, low, high) return x and x >= low and x <= high end
  for i = 1, 8 do
    if within(v[i], -36, 36) then s.pitch[i] = v[i] end
    if within(v[8 + i], 0, 1) then s.on[i] = v[8 + i] end
  end
  local rest = { { "mode", 0, MODES - 1 }, { "div", 0, DIVS - 1 }, { "root", 0, 11 }, { "scale", 0, 11 },
    { "out", 0, OUTS - 1 }, { "len", 1, 8 }, { "range", 1, 3 } }
  for k, r in ipairs(rest) do
    if within(v[16 + k], r[2], r[3]) then s[r[1]] = v[16 + k] end
  end
end

-- the operations of seq_engine.h: 1-8 a step's pitch (36: the root), 11-18 step on or
-- off, 20 mode, 21-24 the next or the one before (-1 or 1), 25 run or stop, 26 reset,
-- 27 and 28 one fewer or one more
function seq.op(op, value)
  local function next(now, n) return (now + (value < 0 and -1 or 1)) % n end
  local function by(now, low, high) return util.clamp(now + (value < 0 and -1 or 1), low, high) end
  if op >= 1 and op <= 8 then s.pitch[op] = util.clamp(value - 36, -12 * s.range, 12 * s.range)
  elseif op >= 11 and op <= 18 then s.on[op - 10] = 1 - s.on[op - 10]
  elseif op == 20 and value >= 0 and value < MODES then s.mode = value
  elseif op == 21 then s.div = next(s.div, DIVS)
  elseif op == 22 then s.root = next(s.root, 12)
  elseif op == 23 then s.scale = next(s.scale, 12)
  elseif op == 24 then s.out = next(s.out, OUTS)
  elseif op == 25 then s.run = not s.run; start(); return
  elseif op == 26 then s.at, s.back = -1, false; return
  elseif op == 27 then s.len = by(s.len, 1, 8)
  elseif op == 28 then s.range = by(s.range, 1, 3)
  else return end
  dirty = true
end

-- the state as CC number -> value, as Noodles tells it
function seq.get()
  local cc = {}
  for i = 1, 8 do
    cc[i] = snap(s.pitch[i]) + 36
    cc[40 + i] = s.pitch[i] + 36
    cc[10 + i] = s.on[i]
  end
  cc[20], cc[21], cc[22], cc[23], cc[24] = s.mode, s.div, s.root, s.scale, s.out
  cc[25], cc[26], cc[27], cc[28] = s.run and 1 or 0, s.at + 1, s.len, s.range
  return cc
end

seq.save = save

-- an outside clock's start and stop (MIDI, Link): from step 1, and back there
function seq.transport(playing, watched)
  if playing and not watched then return end
  halt()
  s.run, s.at, s.back = playing, -1, false
  start()
end

-- clearing a script cancels every clock and forgets the transport functions
function seq.restart() start() end

load()

return seq
