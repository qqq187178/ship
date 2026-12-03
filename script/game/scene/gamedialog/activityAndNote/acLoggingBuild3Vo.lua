acLoggingBuild3Vo = {}

function acLoggingBuild3Vo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acLoggingBuild3Vo:init(buildNode, cfg)
    self.buildNode = buildNode
    self.cfg = cfg
    self.isRuning_old = false
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py+20), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})
    self:refreshState()

    local function listener(event,data)
      self:refreshPro()
    end
    self.listener = listener
    eventDispatcher:addEventListener("acLoggingRefreshRes",listener)
end

function acLoggingBuild3Vo:dispose()
    eventDispatcher:removeEventListener("acLoggingRefreshRes",self.listener)
end

function acLoggingBuild3Vo:refreshState(isRuning)
    self.isRuning = acLoggingVoApi:getBuildStateById(self.cfg.id)
    self.isRuning=isRuning or self.isRuning
    if self.isRuning_old==false and self.isRuning==true then
        self.isRuning_old = self.isRuning
        self:getNewBuildSp()

        local roboticArmSp = G_addSp_noTouch(self.buildSp, G_getC(self.buildSp), "logging_build3_jxb1_1.png", {anchorCcp = ccp(0.5, 0.5)})
        local frameArr = CCArray:create()
        for k = 1, 10 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("logging_build3_jxb1_%d.png", k))
            frameArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(frameArr)
        animation:setDelayPerUnit(0.1)
        local animate = CCAnimate:create(animation)
        local reverseAnimate  = animate:reverse()
        local animArr = CCArray:create()
        animArr:addObject(animate)
        animArr:addObject(CCDelayTime:create(1.5))
        animArr:addObject(reverseAnimate)
        animArr:addObject(CCDelayTime:create(1.5))
        roboticArmSp:runAction(CCRepeatForever:create(CCSequence:create(animArr)))

        local roboticArmSp = G_addSp_noTouch(self.buildSp, G_getC(self.buildSp), "logging_build3_jxb2_1.png", {anchorCcp = ccp(0.5, 0.5)})
        roboticArmSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.0), CCCallFunc:create(function ()
            local frameArr = CCArray:create()
            for k = 1, 10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("logging_build3_jxb2_%d.png", k))
                frameArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(frameArr)
            animation:setDelayPerUnit(0.1)
            local animate = CCAnimate:create(animation)
            local reverseAnimate  = animate:reverse()
            local animArr = CCArray:create()
            animArr:addObject(reverseAnimate)
            animArr:addObject(CCDelayTime:create(1.5))
            animArr:addObject(animate)
            animArr:addObject(CCDelayTime:create(1.5))
            roboticArmSp:runAction(CCRepeatForever:create(CCSequence:create(animArr)))
        end)))

        -- pro
        local proBkg = G_addSp(self.buildSp, ccp(85, 84), "acLogging_proBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
        self.proSp = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proGreen.png", {anchorCcp=ccp(0.5,0)})
        self.proSpFull = G_addSp(proBkg, ccp(G_getW(proBkg)*0.5, 0), "acLogging_proRed.png", {anchorCcp=ccp(0.5,0)})
        G_addSp(self.buildSp, ccp(85, 160), "acLogging_p2.png", {anchorCcp=ccp(0.5,0.5), scale=0.4, childNum=10})
        local numBkg = G_addSp(self.buildSp, ccp(120, 35), "acLogging_treeNumBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
        self.numLb = G_addLb(self.buildSp, ccp(G_getPx(numBkg)-G_getW(numBkg)*0.5+10, G_getPy(numBkg)), 0, 20, {anchorCcp=ccp(0,0.5), childNum=10})
    end
    self:refreshPro()
end

function acLoggingBuild3Vo:getNewBuildSp()
    if self.buildSp then
        self.buildSp:stopAllActions()
        self.buildSp:removeFromParentAndCleanup(true)
        self.buildSp = nil
    end
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py+20), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc})
end

function acLoggingBuild3Vo:refreshPro()
    if self.proSp==nil then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    local cfg = acLoggingVoApi:getCfg2()
    local hasNum = self.cfg.id==3 and vo.p2 or vo.p4
    local scale = math.min(hasNum/cfg.color, 1)
    self.proSp:setScaleY(scale)
    self.proSpFull:setScaleY(scale)
    if scale>=1 then
        self.proSpFull:setVisible(true)
        self.proSp:setVisible(false)
    else
        self.proSpFull:setVisible(false)
        self.proSp:setVisible(true)
    end
    self.numLb:setString(hasNum)
end


