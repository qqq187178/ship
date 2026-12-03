acLoggingBuild4Vo = {}

function acLoggingBuild4Vo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acLoggingBuild4Vo:init(buildNode, cfg)
    self.buildNode = buildNode
    self.cfg = cfg
    self:getNewBuildSp()
end

function acLoggingBuild4Vo:refreshState()
end

function acLoggingBuild4Vo:getNewBuildSp()
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})
end