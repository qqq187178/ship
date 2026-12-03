TDCellVo = {}

function TDCellVo:new(id, px, py, cellW, cellH)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.str="cell"
    nc.cellW=cellW
    nc.cellH=cellH
    nc.id=id
    nc.hNum,nc.lNum=TDCellVoApi:getHLById(id)
    nc.type=TDMapSceneVoApi:getCurMapData().mapFlagArr[id]

    nc.pic=TDCellVoApi:getCellPic(nc.type)

    nc.posTb=TDCellVoApi:getCellPos(nc.hNum, nc.lNum)

    nc.sx=nc.posTb.x
    nc.sy=nc.posTb.y

    nc.tSx=px+nc.sx
    nc.tSy=py+nc.sy
    nc.tPosTb=ccp(nc.tSx, nc.tSy)
    
    return nc
end
