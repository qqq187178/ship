xxlCell={}

function xxlCell:new(vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.cellSp=nil
    nc.specialEff=nil
    nc.specialSp=nil
    return nc
end

function xxlCell:init()
	local vo=self.vo
    self.vo.cell=self
    self.bkg=XXL_getSp(vo.parent, ccp(vo.sx,vo.sy), vo.bkg, {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.cellSp=XXL_getSp(vo.parent, ccp(vo.sx,vo.sy), vo.pic, {anchorCcp=ccp(0.5,0.5), childNum=vo.id+1})
    self.cellSp:setScale(vo.cellW/XXL_getW(self.cellSp))
    return cellSp
end

function xxlCell:updateCellSp()
    if self.cellSp then
        self.cellSp:stopAllActions()
        self.cellSp:removeFromParentAndCleanup(true)
        self.cellSp=nil
    end
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end

    self:init()
    self:checkSpecialEff()
end

function xxlCell:addSpecialEff()
    if self.vo.type>10 then
        if self.specialEff then
            self:removeSpecialEff()
        end
        self.specialEff,self.specialSp=xxlCellEff:ins():getSpecialEff(self.vo)
    end
end

function xxlCell:excEff()
    self:checkSpecialEff()
    self:addSpecialEff()
end

function xxlCell:checkSpecialEff()
    if self.specialEff and self.vo.type<10 then
        self:removeSpecialEff()
    end
end

function xxlCell:removeSpecialEff()
    if self.specialSp then
        self.specialSp:stopAllActions()
        self.specialSp:removeFromParentAndCleanup(true)
        self.specialSp=nil
    end
    if self.specialEff then
        self.specialEff:stopAllActions()
        self.specialEff:removeFromParentAndCleanup(true)
        self.specialEff=nil
    end
end

-- 让持有的图片移动到格子里
function xxlCell:moveCellToPos()
    self:addSpecialEff()
    if XXL_getPy(self.cellSp)~=self.vo.sy then
        XE_moveTo(self.cellSp, self.vo.posTb, XC_time_xc_move) 
    end
end

function xxlCell:dispose()
    self:removeSpecialEff()
    self.bkg:removeFromParentAndCleanup(true)
    self.bkg=nil
    self.cellSp:removeFromParentAndCleanup(true)
    self.cellSp=nil
    self.vo=nil
end

