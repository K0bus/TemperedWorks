-- Tiny JSON encoder shared by the luajit helper scripts of Tools/: `local json = dofile(dir .. "lua_json.lua"); json.encode(value)`.
local esc = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function str(s) return '"' .. s:gsub('[%c"\\]', function(c) return esc[c] or string.format("\\u%04x", c:byte()) end) .. '"' end
local function enc(v)
    local t = type(v)
    if t == "string" then return str(v) end
    if t == "number" or t == "boolean" then return tostring(v) end
    if t ~= "table" then return "null" end
    if #v > 0 or next(v) == nil then
        local o = {}
        for i = 1, #v do o[i] = enc(v[i]) end
        return "[" .. table.concat(o, ",") .. "]"
    end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local o = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        o[#o + 1] = str(k) .. ":" .. enc(val)
    end
    return "{" .. table.concat(o, ",") .. "}"
end
return { encode = enc }
