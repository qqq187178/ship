resourceWarCell = {}

function resourceWarCell:new(vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.cellSp=nil
    return nc
end

function resourceWarCell:init(layerNum)
	local vo=self.vo
    self.vo.cell=self
    self.layerNum=layerNum
    local function clkFun()
        self:cellHandler()
    end
    -- self.cellSp=G_addSp(parentSp, ccp(vo.sx,vo.sy), vo.pic, {layerNum=layerNum, touchNum=2, callFun=clkFun, anchorCcp=ccp(0.5,0.5)})

    local touchObj={layerNum=layerNum, touchNum=2, callFun=clkFun, anchorCcp=ccp(0.5,0.5)}
    self.cellSp=resourcesWarCellVoApi:getCellSp(vo.cfg, nil, ccp(vo.sx,vo.sy), ccp(0.5,0.5), touchObj)

    self:updateCell()

    -- test
    -- local parentSp=resourcesWarVoApi:getMapMainNode()
    -- G_addLb(parentSp, ccp(vo.sx,vo.sy), vo.hNum.."/"..vo.lNum.."\n"..vo.id, 20, {anchorCcp=ccp(0,0), childNum=2})
    
    return self.cellSp
end

function resourceWarCell:updateCell()
    local hasTroops,isbh=self:hasTroops()
    if hasTroops==true then
        if self.cellEff==nil then
            self:addCellEff()
        end
        if isbh then
            if self.bhSp==nil then
                self:addBH()
            end
        else
            self:removeBH()
        end

        if self:isMe()==true then
            if self.dzSp==nil then
                local bkgSp=resourcesWarVoApi:getMapBkgNode2()
                self.dzSp=G_addSp(bkgSp, ccp(self.vo.sx-5,self.vo.sy), "resourceWar_dk.png", {anchorCcp=ccp(0.5,1)})
            end
        else
            if self.dzSp then
                self.dzSp:removeFromParentAndCleanup(true)
                self.dzSp=nil
            end
        end
    else
        self:removeCellEff()
        self:removeBH()
        if self.dzSp then
            self.dzSp:removeFromParentAndCleanup(true)
            self.dzSp=nil
        end
    end
end

function resourceWarCell:hasTroops()
    local cellTb=resourcesWarVoApi:getVo().mList
    local info=cellTb[tostring(self.vo.id)]
    if info and tonumber(info[1])==1 then
        return true, tonumber(info[2])==1
    end
    return false
end

function resourceWarCell:isMe()
    local curMapIdx=resourcesWarVoApi:getVo().curMapIdx
    local tInfoTb=resourcesWarVoApi:getVo().tInfoTb
    for i=1,3 do
        local mapIdx=tInfoTb[i][1]
        local cellIdx=tInfoTb[i][2]
        if mapIdx==curMapIdx and cellIdx==self.vo.id then
            return true
        end
    end
    return false
end

function resourceWarCell:addBH()
    self.bhSp=G_addSp(self.cellSp, ccp(-5, 50), "resWar_mbh.png", {anchorCcp=ccp(0.5,0.5)})
end

function resourceWarCell:removeBH()
    if self.bhSp then
        self.bhSp:removeFromParentAndCleanup(true)
        self.bhSp=nil
    end
end

function resourceWarCell:addCellEff()
    -- local parentSp=resourcesWarVoApi:getMapCellNode()
    self.cellEff=G_addOneEff(self.cellSp, ccp(0, 10), 8, "resWar_eff"..self.vo.quality.."_", {delay=0.12,isblend=true})
end

function resourceWarCell:removeCellEff()
    if self.cellEff then
        self.cellEff:removeFromParentAndCleanup(true)
        self.cellEff=nil
    end
end

function resourceWarCell:cellHandler()
    local function callBack(data)
        if resourcesWarVoApi:getCanClk()==false then
            resourcesWarVoApi:setCanClk(true)
            do return end
        end
        print(self.vo.hNum.."/"..self.vo.lNum)

        local topLayer=resourcesWarVoApi:getMapEffNode()
        resourcesWarVoApi:showCellInfoDialog(self.layerNum, self.vo, data)
    end

    resourcesWarVoApi:resourceFight_getCellInfo(self.vo.id, callBack)
end

function resourceWarCell:dispose()
    if self.cellSp then
        self.cellSp:removeFromParentAndCleanup(true)
        self.cellSp=nil
    end
    self.vo=nil
    self=nil
end


