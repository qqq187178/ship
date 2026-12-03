acLoggingBuild6Vo = {}

function acLoggingBuild6Vo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acLoggingBuild6Vo:init(buildNode, cfg)
    self.buildNode = buildNode
    self.cfg = cfg
    self:getNewBuildSp()
    self:refreshState()
end

function acLoggingBuild6Vo:refreshState()
    self:refreshPro()
end

function acLoggingBuild6Vo:getNewBuildSp()
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})
    self.numLb = G_addLb(self.buildNode, ccp(self.cfg.px, self.cfg.py), 0, 22, {anchorCcp=ccp(0.5,0.5), childNum=10})
end

function acLoggingBuild6Vo:refreshPro()
    if self.buildSp==nil then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    local cfg = acLoggingVoApi:getCfg2()
    local blv = vo.bk[1] + 1
    if blv>#cfg.bucketList then
        self.numLb:setString("")
    else
        local needNum = cfg.bucketList[blv].u - (vo.bk[3] or 0)
        self.numLb:setString(needNum)
    end
end