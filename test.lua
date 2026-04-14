-- Storix Protected Script
-- This loader contains no script data. Copying it is useless.
local _P = game:GetService("Players")
local _LP = _P.LocalPlayer
do
  local _req = (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) or request
  if not _req then
    if game.HttpGet then
      _req = function(t)
        local s,r = pcall(game.HttpGet, game, t.Url)
        return {Body = r, StatusCode = s and 200 or 500}
      end
    end
  end
  if not _req then
    return _LP:Kick("Storix: Unsupported executor.")
  end
  local _di = debug.info or debug.getinfo
  local function _isC(f)
    if type(f) ~= "function" then return true end
    local s,r = pcall(function()
      return (_di(f,"s") == "[C]") or (debug.getinfo and debug.getinfo(f,"S").what == "C")
    end)
    return s and r
  end
  for _,f in ipairs({loadstring, tostring, type, pcall, table.insert, string.char, string.byte, math.floor}) do
    if f and not _isC(f) then
      return _LP:Kick("Storix: Integrity check failed.")
    end
  end
  if getrawmetatable then
    local mt = getrawmetatable(game)
    if mt then
      local nc = rawget(mt, "__namecall")
      if nc and not _isC(nc) then
        return _LP:Kick("Storix: Metatable tamper detected.")
      end
    end
  end
  local _hdr = {["User-Agent"] = "Roblox/StxLoader"}
  -- Phase 2: fetch encrypted payload (one-time, consumed on use)
  local _pr = _req({Url = "https://hungquan99.site/keysystem/_otp/9v4cnoHSxoyMpATX1YfgEIxCDUvmmJm3RO6IN4Ud3sM", Method = "GET", Headers = _hdr})
  if not _pr or _pr.StatusCode ~= 200 or not _pr.Body or #_pr.Body < 4 then
    return _LP:Kick("Storix: Session expired or already used. Please re-execute the loader.")
  end
  -- Phase 3: fetch decryption key (one-time, consumed on use)
  local _kr = _req({Url = "https://hungquan99.site/keysystem/_otk/AE29vL0mBNnU3DBJUIA-TTaNBwv2QXCUPd-ucNbs8W8", Method = "GET", Headers = _hdr})
  if not _kr or _kr.StatusCode ~= 200 or not _kr.Body or #_kr.Body < 4 then
    return _LP:Kick("Storix: Key expired or already used. Please re-execute the loader.")
  end
  local function _b64d(d)
    local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    local r,bi,re = {},0,0
    for i = 1, #d do
      local v = b:find(d:sub(i,i), 1, true)
      if v then
        bi = bi * 64 + (v - 1); re = re + 6
        if re >= 8 then
          re = re - 8
          local byte = math.floor(bi / (2 ^ re))
          table.insert(r, string.char(byte))
          bi = bi - (byte * (2 ^ re))
        end
      end
    end
    return table.concat(r)
  end
  local function _xd(d, k)
    local r, p = {}, 0
    local bx = bit32 and bit32.bxor or function(a, b)
      local r, m = 0, 1
      for i = 0, 7 do
        if math.floor(a/m)%2 ~= math.floor(b/m)%2 then r = r + m end
        m = m * 2
      end
      return r
    end
    for i = 1, #d do
      local rk = bx(string.byte(k, (i-1) % #k + 1), p) % 256
      local dec = bx(string.byte(d, i), rk)
      table.insert(r, string.char(dec))
      p = string.byte(d, i)
    end
    return table.concat(r)
  end
  local _dk = _b64d(_kr.Body)
  local _raw = _b64d(_pr.Body)
  local _dec = _xd(_raw, _dk)
  if not _isC(loadstring) then
    return _LP:Kick("Storix: Integrity check failed.")
  end
  local _fn, _er = loadstring(_dec)
  if _fn then
    task.spawn(_fn)
  else
    warn("[Storix] Decryption failed: " .. tostring(_er))
    _LP:Kick("Storix: Script integrity check failed.")
  end
end
