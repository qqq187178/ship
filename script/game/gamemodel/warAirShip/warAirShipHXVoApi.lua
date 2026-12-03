-- 战争飞艇
warAirShipHXVoApi={
    shipInfoTb=nil,
}

--  获取所有已经解锁的格子id
function warAirShipHXVoApi:getAllOpenCellIdTb(aid)
    local cfg=airshipCfg.airshipList[aid]
    local openTb={}
    for k,v in pairs(cfg.baseSpace) do
        openTb["o"..v]="open"
    end

    local techCfg=airshipCfg.tech[cfg.tech]
    local techLvTb=warAirShipVoApi:getInfoByShipId(aid).techLvTb

    for k,v in pairs(techCfg) do
        local techLv=techLvTb[v.tid] or 0
        if techLv>0 and v.spEffect and v.spEffect[1]==1 then
            for m,n in pairs(v.spEffect[2]) do
                openTb["o"..n]="open"--..v.tid
            end
        end
    end
    return openTb
end
