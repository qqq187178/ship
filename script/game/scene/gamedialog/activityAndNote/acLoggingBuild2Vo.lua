acLoggingBuild2Vo = {}

function acLoggingBuild2Vo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.reqTick = 0
    return nc
end

function acLoggingBuild2Vo:init(buildNode, cfg)
    self.buildNode = buildNode
    self.cfg = cfg
    self.isRuning_old = false
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})
    self:refreshState()

    local function listener(event,data)
      self:refreshPro()
    end
    self.listener = listener
    eventDispatcher:addEventListener("acLoggingRefreshRes",listener)
end

function acLoggingBuild2Vo:dispose()
    eventDispatcher:removeEventListener("acLoggingRefreshRes",self.listener)
end

function acLoggingBuild2Vo:refreshState()
    self.isRuning = acLoggingVoApi:getBuildStateById(self.cfg.id)
    if self.isRuning_old==false and self.isRuning==true then
        self.isRuning_old = self.isRuning
        self:getNewBuildSp()
        G_addOneEff(self.buildSp, G_getC(self.buildSp), 21, "logging_build2_eff", {isblend=false, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
        self:refreshPro()
    end
end

function acLoggingBuild2Vo:getNewBuildSp()
    if self.buildSp then
        self.buildSp:stopAllActions()
        self.buildSp:removeFromParentAndCleanup(true)
        self.buildSp = nil
    end
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})

    -- pro1
    local proBkg = G_addSp(self.buildSp, ccp(37, 67), "acLogging_proBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    self.proSp = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proGreen.png", {anchorCcp=ccp(0.5,0)})
    self.proSpFull = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proRed.png", {anchorCcp=ccp(0.5,0)})
    G_addSp(self.buildSp, ccp(37, 143), "acLogging_p2.png", {anchorCcp=ccp(0.5,0.5), scale=0.3, childNum=10})
    local numBkg = G_addSp(self.buildSp, ccp(72, 18), "acLogging_treeNumBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    self.numLb = G_addLb(self.buildSp, ccp(G_getPx(numBkg)-G_getW(numBkg)*0.5+10, G_getPy(numBkg)), 0, 20, {anchorCcp=ccp(0,0.5), childNum=10})

    -- pro2
    local proBkg = G_addSp(self.buildSp, ccp(18-10, 67), "acLogging_proBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    self.proSp2 = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proGreen.png", {anchorCcp=ccp(0.5,0)})
    self.proSpFull2 = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proRed.png", {anchorCcp=ccp(0.5,0)})
    G_addSp(self.buildSp, ccp(18-10, 143), "acLogging_p3.png", {anchorCcp=ccp(0.5,0.5), scale=0.3, childNum=10})
    local numBkg = G_addSp(self.buildSp, ccp(-17-10, 18), "acLogging_treeNumBkg.png", {anchorCcp=ccp(0.5,0.5), scaleX=-1, childNum=10})
    self.numLb2 = G_addLb(self.buildSp, ccp(G_getPx(numBkg)+G_getW(numBkg)*0.5-10, G_getPy(numBkg)), 0, 20, {anchorCcp=ccp(1,0.5), childNum=10})
end

function acLoggingBuild2Vo:refreshPro()
    if self.proSp==nil then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    local cfg = acLoggingVoApi:getCfg2()
    -- pro1
    local havenum1 = vo.lg and vo.lg[1] or 0
    local scale = math.min(havenum1/cfg.color, 1)
    self.proSp:setScaleY(scale)
    self.proSpFull:setScaleY(scale)
    if scale>=1 then
        self.proSpFull:setVisible(true)
        self.proSp:setVisible(false)
    else
        self.proSpFull:setVisible(false)
        self.proSp:setVisible(true)
    end
    self.numLb:setString(havenum1)

    -- pro2
    local scale = math.min(vo.p3/cfg.color, 1)
    self.proSp2:setScaleY(scale)
    self.proSpFull2:setScaleY(scale)
    if scale>=1 then
        self.proSpFull2:setVisible(true)
        self.proSp2:setVisible(false)
    else
        self.proSpFull2:setVisible(false)
        self.proSp2:setVisible(true)
    end
    self.numLb2:setString(vo.p3)
end

-- 不断生产
function acLoggingBuild2Vo:making()
    if self.isRuning==false then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    if vo.lg==nil then
        return
    end
    if vo.lg[1]<=0 then
        return
    end
    local cfg = acLoggingVoApi:getCfg2()
    local needTime = cfg.smTime
    local smRat = cfg.smRat
    local lastTime = vo.lg[2]
    local runTime = base.serverTime-lastTime
    local makeNum = math.floor(runTime/needTime)
    self.reqTick = self.reqTick + 1
    if makeNum>0 and vo.lg[1] - makeNum * smRat[1]>=0 then
        vo.lg[1] = vo.lg[1] - makeNum * smRat[1]
        vo.lg[2] = vo.lg[2] + makeNum * needTime
        vo.p3 = vo.p3 + makeNum * smRat[2]
        eventDispatcher:dispatchEvent("acLoggingRefreshRes")
    elseif makeNum<0 and self.reqTick>10 then
        self.reqTick=0
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fmhd then
                acLoggingVoApi:updateData(sData.data.fmhd)
                eventDispatcher:dispatchEvent("acLoggingRefreshRes")
            end
        end
        socketHelper:fmhd_get(requestCallBack)
    end
end
