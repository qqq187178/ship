resourcesWarCellVo = {}

function resourcesWarCellVo:new(cfgTb, lNum, hNum, mapX, mapY)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.str="cell"
    nc.cellW=cellW
    nc.cellH=cellH
    nc.id=cfgTb[3]
    nc.hNum,nc.lNum=hNum,lNum
    nc.groupIdx=resourcesWarVoApi:getVo().group

    nc.posTb=self:getCellPos(nc.hNum, nc.lNum)

    nc.sx=nc.posTb.x
    nc.sy=nc.posTb.y

    nc.tSx=mapX+nc.sx
    nc.tSy=mapY+nc.sy
    nc.tPosTb=ccp(nc.tSx, nc.tSy)
    nc.cfg=resourceFightCfg.cellList[nc.groupIdx][cfgTb[1]][cfgTb[2]]
    -- G_dayin(nc.cfg)
    -- print("fdjslfjdslfjls")
    -- if nc.cfg==nil then
    --     nc.cfg=resourcesWarVoApi:getMapCellCfg(1)
    -- end
    nc.type=nc.cfg.rType --资源类型
    nc.quality=nc.cfg.quality --资源品质
    nc.pic=resourcesWarCellVoApi:getCellPic(nc.type, nc.quality)
    
    return nc
end

function resourcesWarCellVo:getCellPos(hNum, lNum)
    local mapDataCfg=resourcesWarVoApi:getCurMapData()
    local cellW=mapDataCfg.cellW
    local cellH=mapDataCfg.cellH

    local sx=lNum*cellW-20
    local sy=(hNum+1)*cellH
    return ccp(sx, sy)
end