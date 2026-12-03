-- 战争飞艇
warAirShipGetApi={}

-- 获取科技树配置
function warAirShipGetApi:getTechCfg(tid)
    local techCfg=nil
    for k,v in pairs(airshipCfg.tech) do
        for m,n in pairs(v) do
            if n.tid==tid then
                return n
            end
        end
    end
    return techCfg
end