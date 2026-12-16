-- Exercise the installed script entry point with Hailstone's data-only loadfile contract.
package.path = './addon/?.lua;' .. package.path
local profile = 'scratch/pegworks.lua'
local function launch(exists, read)
    local bind, draw, state
    local mq = {configDir='scratch', gettime=function() return 100 end, imgui={},
        delay=coroutine.yield, pickle=function() error('unexpected save') end}
    function mq.bind(name, callback) assert(name=='/pegworks'); bind=callback end
    function mq.imgui.init(name, callback) assert(name=='pegworks'); draw=callback end
    local modules = {mq=mq, cabinet={draw=function(_,current) state=current end},
        lfs={attributes=function(path) assert(path==profile); return exists and {} end}}
    local env = setmetatable({
        ui={}, require=function(name) return modules[name] or require(name) end,
        loadfile=function(path) assert(path==profile); return read, 'invalid data' end,
    }, {__index=_G})
    assert(env.eq==nil)
    local thread = coroutine.create(assert(loadfile('addon/init.lua','t',env)))
    local ok, result = coroutine.resume(thread)
    if not ok then
        assert(not bind and not draw and tostring(result):find('Keeping the existing file',1,true))
        return nil
    end
    assert(result==10)
    bind('open')
    draw()
    return assert(state).profile
end

assert(launch(false,nil).runs==0)
assert(launch(true,function() return {runs=7} end).runs==7)
assert(not launch(true,nil))
assert(not launch(true,function() return false end))
assert(not launch(true,function() error('failed') end))
print('Pegworks start, load and profile preservation passed')
