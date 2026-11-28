local M = {}

local function strip_comment(line)
    local i = 1
    local len = #line
    while i <= len do
        local ch = line:sub(i, i)
        if ch == "\\" then
            i = i + 2
        elseif ch == "%" then
            return line:sub(1, i - 1)
        else
            i = i + 1
        end
    end
    return line
end

local function resolve_path(path)
    if not path:match("%.tex$") then
        path = path .. ".tex"
    end
    if kpse and kpse.find_file then
        local ok, found = pcall(kpse.find_file, path)
        if ok and found then
            return found
        end
    end
    return path
end

local function scan_files(paths)
    local data = { total = 0, sec = {}, ex = {} }
    local cur_sec = 0
    local cur_ex = 0

    for _, raw_path in ipairs(paths) do
        local f = io.open(resolve_path(raw_path), "r")
        if f then
            for line in f:lines() do
                local clean = strip_comment(line)
                if clean:match("\\section%s*[%[{]") then
                    cur_sec = cur_sec + 1
                    data.sec[cur_sec] = 0
                    data.ex[cur_sec] = {}
                    cur_ex = 0
                end
                local ex_pos, ex_end = clean:find("\\begin%s*{exercise}")
                if ex_pos then
                    cur_ex = cur_ex + 1
                    local rest = clean:sub(ex_end + 1)
                    local mins_str = rest:match("^%s*%[(%d+)%]")
                    local mins = tonumber(mins_str) or 0
                    if cur_sec > 0 then
                        data.ex[cur_sec][cur_ex] = mins
                        data.sec[cur_sec] = (data.sec[cur_sec] or 0) + mins
                    end
                    data.total = data.total + mins
                end
                for add_str in clean:gmatch("\\addlearntime%s*{(%d+)}") do
                    local mins = tonumber(add_str) or 0
                    if cur_sec > 0 then
                        data.sec[cur_sec] = (data.sec[cur_sec] or 0) + mins
                    end
                    data.total = data.total + mins
                end
            end
            f:close()
        end
    end

    return data
end

local function parse_input_list(filename)
    local paths = {}
    local f = io.open(resolve_path(filename), "r")
    if not f then
        return paths
    end
    for line in f:lines() do
        local clean = strip_comment(line)
        for target in clean:gmatch("\\input%s*{([^}]+)}") do
            table.insert(paths, target)
        end
    end
    f:close()
    return paths
end

local theo_inputs = parse_input_list("content/theory.tex")
local tracks = {
    prac = scan_files(parse_input_list("content.tex")),
    theo = scan_files(#theo_inputs > 0 and theo_inputs or { "content/theory.tex" }),
}

function M.total(track)
    if track == "all" then
        return tracks.prac.total + tracks.theo.total
    end
    return (tracks[track] and tracks[track].total) or 0
end

function M.daily(track, days)
    local tot = M.total(track)
    if not days or days <= 0 or tot <= 0 then
        return 0
    end
    return math.ceil(tot / days)
end

function M.sec(track, s)
    local t = tracks[track]
    return (t and t.sec[s]) or 0
end

function M.exrange(track, s, a, b)
    local t = tracks[track]
    if not t or not t.ex[s] then
        return 0
    end
    local sum = 0
    for i = a, b do
        sum = sum + (t.ex[s][i] or 0)
    end
    return sum
end

return M
