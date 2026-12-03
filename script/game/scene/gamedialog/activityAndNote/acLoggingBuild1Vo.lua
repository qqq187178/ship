acLoggingBuild1Vo = {}

function acLoggingBuild1Vo:new(focusBuild1, layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.focusBuild1 = focusBuild1
    self.layerNum = layerNum
    return nc
end

function acLoggingBuild1Vo:init(buildNode, cfg)
    self.buildNode = buildNode
    self.cfg = cfg
    self.isRuning_old = false
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc, layerNum=self.layerNum, touchNum=2, callFun=function() self:clkFun() end})
    self:refreshState()
end

function acLoggingBuild1Vo:refreshState()
    self.isRuning = acLoggingVoApi:getBuildStateById(self.cfg.id)
    if self.isRuning_old==false and self.isRuning==true then
        self.isRuning_old = self.isRuning
        self:getNewBuildSp()
        G_addOneEff(self.buildSp, G_getC(self.buildSp), 10, "logging_build1_effa", {isblend=false, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addOneEff(self.buildSp, G_getC(self.buildSp), 5, "logging_build1_effb", {isblend=false, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
end

function acLoggingBuild1Vo:getNewBuildSp()
    if self.buildSp then
        self.buildSp:stopAllActions()
        self.buildSp:removeFromParentAndCleanup(true)
        self.buildSp = nil
    end
    self.buildSp = G_addSp(self.buildNode, ccp(self.cfg.px, self.cfg.py), self.cfg.pic, {anchorCcp=ccp(0.5,0.5), isGray=not self.isRuning, scale=self.cfg.sc, layerNum=self.layerNum, touchNum=2, callFun=function() self:clkFun() end})
end

function acLoggingBuild1Vo:levelUp()
    self:refreshState()

    local addx,addy = 100,60
    local pos = G_getC(self.buildSp)
    local eff1=G_addOneEff(self.buildSp, ccp(pos.x+addx, pos.y+addy), 15, "logging_build_levelupb", {delay = 0.08, childNum=-1, isOne=true, scale=2, isblend=false})
    local eff2=G_addOneEff(self.buildSp, ccp(pos.x+addx, pos.y+addy), 15, "logging_build_levelupa", {delay = 0.08, childNum=10, isOne=true, scale=2, isblend=false})
end

function acLoggingBuild1Vo:clkFun()
    if G_checkClickEnable()==false then
        do return end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end
    local vo = acLoggingVoApi:getAcVo()
    if self.isRuning==true then 
        local isCan = self:canHarvest()
        if isCan==true then
            self:harvest()
        else
            self:showInfoPanel()
        end
    end
end

function acLoggingBuild1Vo:canHarvest()
    local vo = acLoggingVoApi:getAcVo()
    if self.isRuning==true then
        local blv = vo.bk[1] or 0
        blv = math.min(#acLoggingVoApi:getCfg2().bucketList, blv)
        local makeTime = vo.bk[2]
        local needTime = acLoggingVoApi:getCfg2().bucketList[blv].it
        if makeTime+needTime < base.serverTime then
            return true
        else
            return false
        end
    end
    return false
end

function acLoggingBuild1Vo:showInfoPanel()
    self.focusBuild1(function()
        local td=acLoggingBuildInfoPanel:new(self.layerNum+1, function() self.focusBuild1(nil, true) end)
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 1, 1),tbArr,nil,nil,"",true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end, false)
end

function acLoggingBuild1Vo:harvest()
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fmhd then
            acLoggingVoApi:updateData(sData.data.fmhd)
            FormatItem2(sData.data.fmhd.reward, true, true)
        end
    end
    socketHelper:fmhd_collect(requestCallBack)
end

function acLoggingBuild1Vo:refreshQiPao()
    if self.buildingSp==nil and self.isRuning==false then
        return
    end
    if self:canHarvest()==true then
        if self.qpSp==nil then
            self.qpSp = G_addSp(self.buildSp,ccp(380, 330),"acLogging_build_tips.png",{anchorCcp = ccp(0.5,0)})
            G_addSp(self.qpSp,ccp(G_getW(self.qpSp)*0.5, 30),"item_prop_8420.png",{anchorCcp = ccp(0.5,0.5), scale=0.5})

            local time = 0.1
            local rotate1=CCRotateTo:create(time, 30)
            local rotate2=CCRotateTo:create(time, -30)
            local rotate3=CCRotateTo:create(time, 20)
            local rotate4=CCRotateTo:create(time, -20)
            local rotate5=CCRotateTo:create(time, 0)

            local delay=CCDelayTime:create(1)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            self.qpSp:runAction(repeatForever)
        end
    elseif self.qpSp then
        self.qpSp:stopAllActions()
        self.qpSp:removeFromParentAndCleanup(true)
        self.qpSp = nil
    end    
end