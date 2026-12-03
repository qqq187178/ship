TDTowerSp={}

function TDTowerSp:new(vo, parent, layerNum, isHideInfo, scale)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.shipSp=nil

    self:init(vo, parent, layerNum, scale)
    return nc
end

function TDTowerSp:init(vo, parent, layerNum, scale)
    local bkgSp=G_addSp(parent, ccp(50,-5), vo.bkgStr, {anchorCcp=ccp(0.5,0), opacity=0})
    -- self.shipSp=G_addSp(bkgSp, G_getC(bkgSp), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    self.shipSp=self:getSp(vo, bkgSp, G_getC(bkgSp))
    local scaleTb={0.4, 0.4, 0.4, 0.4}
    local scale=scale or scaleTb[vo.cfg.type]
    self.shipSp:setScale(scale)
    self.bkgSp=bkgSp

end

function TDTowerSp:getSp(tvo, parent, pos)
    local imageId=tvo.cfg.imageId
    local addY=0
    local addX=0
    -- if tvo.type==3 then
    --     addX=2
    --     addY=80
    -- elseif tvo.type==4 then
    --     addX=5
    --     addY=80
    -- end
    local tNode=G_addSp(parent, ccp(pos.x+addX, pos.y), "t"..imageId.."_dz.png", {anchorCcp=ccp(0.5,0.5)})
    
    local cx=G_getW(tNode)*0.5
    local cy=G_getH(tNode)*0.5
    G_addSp(tNode, ccp(cx, cy), "t"..imageId.."_a1_4.png", {tag=6688, anchorCcp=ccp(0.5,0.5)})

    if tvo.cfg.type==2 then
        local cx=G_getW(tNode)*0.5
        local cy=G_getH(tNode)*0.5
        G_addSp(tNode, ccp(cx, cy), "t"..imageId.."_a2_4.png", {tag=6689, anchorCcp=ccp(0.5,0.5), chilNum=10})
    end

    return tNode
end
