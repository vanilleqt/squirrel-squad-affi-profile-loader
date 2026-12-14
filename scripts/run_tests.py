"""Ersatzläufer für busted auf Windows: Lua 5.1 über Python lupa.

Aufruf im Repo: uv run --with lupa python scripts/run_tests.py
Unterstützt describe, it, before_each und die hier genutzten assert Formen.
"""
import glob
import sys

from lupa.lua51 import LuaRuntime

SHIM = r"""
local results, stack, befores = { pass = 0, fail = {} }, {}, {}
local function deepeq(a, b)
  if a == b then return true end
  if type(a) ~= "table" or type(b) ~= "table" then return false end
  for k, v in pairs(a) do if not deepeq(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end
local function show(v)
  if type(v) ~= "table" then return tostring(v) end
  local parts = {}
  for k, x in pairs(v) do parts[#parts + 1] = tostring(k) .. "=" .. show(x) end
  table.sort(parts)
  return "{" .. table.concat(parts, ", ") .. "}"
end
local function fail(msg) error(msg, 3) end
local A = setmetatable({}, { __call = function(_, v, msg, ...) if not v then fail(msg or "assertion failed") end return v, msg, ... end })
A.are = {
  equal = function(e, a) if e ~= a then fail("erwartet " .. show(e) .. ", war " .. show(a)) end end,
  same = function(e, a) if not deepeq(e, a) then fail("erwartet " .. show(e) .. ", war " .. show(a)) end end,
}
A.equal, A.same = A.are.equal, A.are.same
A.is_true = function(v) if v ~= true then fail("erwartet true, war " .. show(v)) end end
A.is_false = function(v) if v ~= false then fail("erwartet false, war " .. show(v)) end end
A.is_nil = function(v) if v ~= nil then fail("erwartet nil, war " .. show(v)) end end
A.truthy = function(v) if not v then fail("erwartet wahr") end end
A.falsy = function(v) if v then fail("erwartet falsch") end end
assert = A
function describe(name, fn)
  stack[#stack + 1] = name; befores[#befores + 1] = false
  fn()
  stack[#stack] = nil; befores[#befores] = nil
end
function before_each(fn) befores[#befores] = fn end
function it(name, fn)
  local full = table.concat(stack, " ") .. " " .. name
  local ok, err = pcall(function()
    for _, b in ipairs(befores) do if b then b() end end
    fn()
  end)
  if ok then results.pass = results.pass + 1 else results.fail[#results.fail + 1] = full .. "\n    " .. tostring(err) end
end
return results
"""


def main():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute('package.path = "./?.lua;./?/init.lua;" .. package.path')
    results = lua.execute(SHIM)
    for path in sorted(p.replace("\\", "/") for p in glob.glob("spec/*_spec.lua")):
        try:
            lua.execute(f'assert(loadfile("{path}"))()')
        except Exception as exc:  # Fehler beim Laden der Spec Datei selbst
            results.fail[len(results.fail) + 1] = f"{path}\n    {exc}"
    fails = list(results.fail.values())
    for f in fails:
        print("FAIL", f)
    print(f"{results['pass']} grün, {len(fails)} rot")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
