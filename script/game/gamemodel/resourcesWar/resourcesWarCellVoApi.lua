resourcesWarCellVoApi = {
    
}

function resourcesWarCellVoApi:getCellPic(type, quality)
    return "resWar_m"..quality..".png"
end

function resourcesWarCellVoApi:getCellSp(cfg, parent, pos, anchor, touchObj)
    local parent1=parent or resourcesWarVoApi:getMapCellNode()
    local node = G_addSp(parent1, ccp(pos.x+40, pos.y), "resWar_IconBkg.png", {anchorCcp=anchor, opacity=0, scale=0.8})

    G_addSp(node, ccp(0,0), "resWar_m"..cfg.quality..".png", touchObj or {anchorCcp=ccp(0.5,0.5)})
    G_addSp(node, ccp(-5,50), "resWar_k"..cfg.quality..".png", {anchorCcp=ccp(0.5,0.5)})

    local itemBkg=G_addSp(node, ccp(-5,50), "resWar_IconBkg.png", {anchorCcp=ccp(0.5,0.5), scale=0.35})

    local itemSp
    local rd=FormatItem(cfg.reward)[1]
    local ix=pos.x+40-5-30
    local iy=pos.y-30+50-10
    if parent==nil then
        local parent2=resourcesWarVoApi:getMapMainNode()
        itemSp=G_addSp(parent2, ccp(ix-10,iy-10), rd.pic, {anchorCcp=ccp(0.5,0.5)})
        itemSp:setScale(35/G_getW(itemSp)*0.8)
    else
        itemSp=G_addSp(itemBkg, ccp(0,0), rd.pic, {anchorCcp=ccp(0,0)})
        itemSp:setScale(100/G_getW(itemSp))
    end

    return node
end

-- function resourcesWarCellVoApi:getCellCfg(cellVo)
--     local groupIdx=resourcesWarVoApi:getVo().group
--     local cfg=resourceFightCfg.cellList[groupIdx][cellVo.type][cellVo.quality]
--     return cfg
-- end

function resourcesWarCellVoApi:getCellCfg2(type, quality)
    local groupIdx=resourcesWarVoApi:getVo().group
    local cfg=resourceFightCfg.cellList[groupIdx][type][quality]
    return cfg
end

-- 根据正常索引非实际id获取行列
function resourcesWarCellVoApi:getHLById(idx)
    local mapDataCfg=resourcesWarVoApi:getCurMapData()
    local totalLNum=mapDataCfg.mapCellLNum
    local hNum=math.ceil(idx/totalLNum)
    local lNum=idx%totalLNum
    if lNum==0 then
        lNum=totalLNum
    end
    return lNum,hNum
end