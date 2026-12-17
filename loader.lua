local base = "https://raw.githubusercontent.com/YinScripts/Yin-Game/main/"
local files = {
    {"p/a797f401637868be.txt", 26766, 2412773419},
    {"p/35c9f1db325ead52.txt", 26231, 2142071672},
    {"p/34e81e42d955842b.txt", 26193, 2504997981},
    {"p/40829fbea178141f.txt", 27467, 819498708},
    {"p/ebe534faf6b605d8.txt", 26214, 3425561263},
    {"p/3b11f8df5bafa423.txt", 26247, 1575486488},
    {"p/6dcec6d69a03cd7e.txt", 26579, 3884785667},
    {"p/18f0d886f69128e7.txt", 26237, 1127658751},
    {"p/c17d94e884551b6f.txt", 26317, 2664687086},
    {"p/40e8ac6e71961f05.txt", 26283, 1259495640},
    {"p/bcad632e34ee2b68.txt", 26248, 2258581511},
    {"p/ca3d3f9e7ef0ec37.txt", 26206, 249640576},
    {"p/756328bb3245dc61.txt", 26223, 226992727},
    {"p/503dc25b9b6b3bc1.txt", 26263, 4184086758},
    {"p/574bc8ef2e8bac1d.txt", 26284, 4180992036},
    {"p/c48477025bd86792.txt", 26299, 4266670715},
    {"p/3994bdeb3410bc54.txt", 26301, 2338069165},
    {"p/731f12409e20a55d.txt", 26293, 1988475540},
    {"p/f68a90b047d571d8.txt", 26337, 3518915803},
    {"p/ab0b8dd4baa81f8a.txt", 26228, 3558223930},
    {"p/b80373f1631a3500.txt", 26296, 3882455038},
    {"p/14995949123abe55.txt", 26286, 2628828717},
    {"p/76274d9e15f43cd7.txt", 26271, 2918423947},
    {"p/e16d8968cbe329a2.txt", 26215, 2414533585},
    {"p/932faf2b07ae5e09.txt", 26308, 2743856400},
    {"p/8dd4a9183b79b2fb.txt", 26214, 493778908},
    {"p/0874c8044b68853c.txt", 26268, 1998092981},
    {"p/f0740ae605d93512.txt", 26272, 2194051698},
    {"p/3dc49cf27c6f4932.txt", 26247, 865104316},
    {"p/8962c5c89a186b33.txt", 26226, 344425301},
    {"p/c340536e4e74dc78.txt", 26249, 1411547247},
    {"p/b3e70ee466eb9f1d.txt", 26275, 2182423956},
    {"p/546caf41b00b0e2e.txt", 26240, 2834523014},
    {"p/58c0ca46fc95dff3.txt", 26384, 3832280817},
    {"p/61948d1ffe182ccd.txt", 26271, 3732682114},
    {"p/35ae545ac3f362c1.txt", 26248, 2568815376},
    {"p/04d7d836543967d2.txt", 26231, 320058549},
    {"p/a23c845804996d8a.txt", 26248, 1916181236},
    {"p/dfac2ac8072a6d62.txt", 26289, 4122987085},
    {"p/022d5a9df7ee36b2.txt", 26275, 2847213001},
    {"p/af8e103e8b857537.txt", 26252, 1187901088},
    {"p/96c67e164d32791d.txt", 26223, 2797330911},
    {"p/8607b2599d71d952.txt", 26266, 1062863308},
    {"p/747bb03fb94f9b46.txt", 26225, 2343384446},
    {"p/5c61a13f2420aef1.txt", 27228, 1397518309},
    {"p/473cd31e9431a9bb.txt", 26478, 3344005077},
    {"p/fc3624d5cfd8d108.txt", 26331, 1047271158},
    {"p/1b306bb5f06a5ab1.txt", 26201, 104387906},
    {"p/aa735649712d75b8.txt", 26256, 2356841883},
    {"p/5aba42febac03a7d.txt", 26235, 1369241822},
    {"p/eefbd68e3a97ba09.txt", 26194, 381419754},
    {"p/21691c56f397d56a.txt", 26231, 1804684195},
    {"p/e2fbee4ae44d5d3d.txt", 26429, 4024751146},
    {"p/2bde0ac7b2f862b7.txt", 26232, 1299272095},
    {"p/e1a8f3eddaf081f4.txt", 26212, 2889397729},
    {"p/939e02ea274ae996.txt", 26243, 3186886887},
    {"p/c635f96fad6b5429.txt", 26301, 1169510594},
    {"p/b6f4d6b19774c408.txt", 26561, 3261974576},
    {"p/9faf82973db80b47.txt", 26438, 1579676444},
    {"p/050164810fa69a4d.txt", 24166, 103152809},
}
local result, nextIndex, completed, failure = {}, 1, 0, nil
local function checksum(s)
    local a,b = 1,0
    for i = 1, #s do
        a = (a + string.byte(s, i)) % 65521
        b = (b + a) % 65521
    end
    return b * 65536 + a
end
local function yyXor(s)
    local key = {121, 55, 81, 33, 107, 90, 50, 35, 112, 76, 57, 118, 72, 52}
    local bxor = bit32 and bit32.bxor
    if not bxor then return nil end
    if type(buffer) == "table" and buffer.fromstring and buffer.readu8 and buffer.writeu8 and buffer.tostring then
        local b = buffer.fromstring(s)
        for i = 0, #s - 1 do
            buffer.writeu8(b, i, bxor(buffer.readu8(b, i), key[i % #key + 1]))
        end
        return buffer.tostring(b)
    end
    local out = {}
    for i = 1, #s do
        out[i] = string.char(bxor(string.byte(s, i), key[(i - 1) % #key + 1]))
    end
    return table.concat(out)
end
local fs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local dirOk = fs and type(makefolder) == "function" and type(isfolder) == "function"
local manifest = {}
for i, item in ipairs(files) do
    manifest[i] = item[1] .. ":" .. tostring(item[2]) .. ":" .. tostring(item[3])
end
local cacheTag = string.format("%08x", checksum(table.concat(manifest, "|")))
local cachePath = (dirOk and "yyc/g_" or "yyc_g_") .. cacheTag .. ".bin"
local function validCache(source)
    if type(source) ~= "string" then return false end
    local pos = 1
    for _, item in ipairs(files) do
        local part = source:sub(pos, pos + item[2] - 1)
        if #part ~= item[2] or checksum(part) ~= item[3] then return false end
        pos = pos + item[2]
    end
    return pos - 1 == #source
end
if fs and bit32 and bit32.bxor then
    local ok, cached = pcall(function()
        if isfile(cachePath) then return yyXor(readfile(cachePath)) end
    end)
    if ok and validCache(cached) then
        local fn = loadstring(cached, "Yin Yang")
        if fn then
            print("[Yin Yang] cargado desde caché local")
            return fn()
        end
    end
    if type(delfile) == "function" then pcall(delfile, cachePath) end
end
for _ = 1, 6 do
    task.spawn(function()
        while true do
            local i = nextIndex
            nextIndex = nextIndex + 1
            if i > #files then break end
            local item, body, lastError = files[i], nil, nil
            for attempt = 1, 3 do
                local ok, data = pcall(function() return game:HttpGet(base .. item[1], true) end)
                if ok and type(data) == "string" and #data == item[2] and checksum(data) == item[3] then
                    body = data
                    break
                end
                lastError = ok and "integridad" or tostring(data)
                if attempt < 3 then task.wait(0.5 * attempt) end
            end
            if body then result[i] = body else failure = failure or (item[1] .. ": " .. tostring(lastError)) end
            completed = completed + 1
        end
    end)
end
while completed < #files do task.wait() end
if failure then error("Yin Yang: " .. failure) end
local source = table.concat(result)
local fn, err = loadstring(source, "Yin Yang")
if not fn then error("Yin Yang: " .. tostring(err)) end
if fs and bit32 and bit32.bxor then
    task.spawn(function()
        pcall(function()
            if dirOk and not isfolder("yyc") then makefolder("yyc") end
            local encoded = yyXor(source)
            if encoded then writefile(cachePath, encoded) end
        end)
    end)
end
return fn()
