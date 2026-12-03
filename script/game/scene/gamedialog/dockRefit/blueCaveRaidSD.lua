-- 海底蓝洞 选择buff
blueCaveRaidSD=newSmallDialog:new()

function blueCaveRaidSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.raidFlag = false

    G_ap("public/dockRefit/blueCaveRaidEffectImage")
	return nc
end

function blueCaveRaidSD:disposeOther()
    if self.raidFlag == true then
        eventDispatcher:dispatchEvent("blueCave.main.refresh",{})
    end 
    G_rp("public/dockRefit/blueCaveRaidEffectImage")
end

function blueCaveRaidSD:initContent()

    if G_isNull(self.closeBtnItem) == false then
        self.closeBtnItem:setPositionY(self.dialogHeight - 40)
    end

    self.raidLayer = CCLayer:create()
    self.raidLayer:setContentSize(CCSizeMake(self.conW, self.conH))
    self.raidLayer:setPosition(0,0)
    self.contentBg:addChild(self.raidLayer, 2)

    local topLb = G_addWrapLb(self.raidLayer, ccp(self.conW/2, self.conH), getlocal("warTale_level_lb4"), G_getLS(30,26), 500,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1, fColor=G_newGoldColor})
    -- local bottomLb = G_addWrapLb(self.raidLayer, ccp(self.conW/2, 30), getlocal("blueCave_raidDesc2"), G_getLS(22,18), 500,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1, fColor=G_newGoldColor})

    self.actionSp = G_addSp(self.raidLayer, ccp(self.conW/2, self.conH-90), "blueCave_raidEffect_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    self.perWidth = 120 -- 一个关卡进度条长度
    self.barHeight = 20 -- 进度条高度
    self.perNum = 5 -- 一屏最多几个关卡
    self.endLevel = 100--blueCaveVoApi:getCfg("sdLimit") -- 终点关卡id
    self.curLevel = blueCaveVoApi:getCurLevel() -- 起始关卡id
    self.pointNum = 0 -- 已经初始化完成关卡点
    self.pointIdx = 0 -- 已经打完的关卡点
    self.stopFlag = false

    self.barBgSp = G_addScale9Sp(self.raidLayer, ccp(0, self.conH/2), "newUI_proBkg4.png", CCRect(186, 9, 2, 2), CCSizeMake(G_SW, self.barHeight), {anchorCcp=ccp(0,0.5), childNum=1})

    self.barSp = G_addSp(self.barBgSp, ccp(0, G_getH(self.barBgSp)/2), "newUI_pro4.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1})
    self.barSp:setScaleX(0)

    self:addPointHandler()

    -- 屏蔽所有触摸
    local forbidSp = G_addScale9Sp(self.raidLayer, ccp(self.conW/2, self.conH/2), "newUI_bkg3.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum = self.layerNum, touchNum=8, callFun=function()end})
    forbidSp:setVisible(false)

    local changeItem
    local function changeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if blueCaveVoApi:checkIsRestTime() == true then
            G_showTipsDialog(getlocal("blueCave_noTroops4"))
            do return end
        end
        if self.startFlag ~= true then
            self.startFlag = true
            if G_isNull(topLb) == false then
                topLb:setString(getlocal("blueCave_raidDesc1"))
            end
            if G_isNull(changeItem) == false then
                local lb = tolua.cast(changeItem:getChildByTag(37), "CCLabelTTF")
                if lb then
                    lb:setString(getlocal("blueCave_raidStop"))
                end
            end
            self:attackHandler()
            do return end
        end
        self.stopFlag = true
    end
    changeItem = G_addBtn(self.raidLayer, self.layerNum, ccp(0,0), getlocal("goStr2"), "newUI_btn5.png","newUI_btn5.png", changeHandler, {lbTag=37, fsize=G_getLS(20,16), textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=9, childNum=3})
    changeItem:setPosition(self.conW/2, 75)

    -- self:attackHandler()
end

-- 新增5个关卡点（屏幕外）
function blueCaveRaidSD:addPointHandler(cb)
    local count = self.pointNum == 0 and math.min(self.perNum, self.endLevel-self.curLevel+1) or math.min(self.perNum, self.endLevel-self.curLevel+1-self.pointNum)

    if count > 0 then
        for i=1,count,1 do
            local level = self.curLevel + self.pointNum
            local cfg = blueCaveVoApi:getCfg("levelList")[level]
            if cfg then
                self.pointNum = self.pointNum + 1

                local pointSp = G_addSp(self.barBgSp, ccp(self.perWidth*self.pointNum, G_getH(self.barBgSp)/2), "blueCave_point1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2, tag=10000+level})

                G_addWrapLb(self.barBgSp, ccp(G_getPx(pointSp), 40), getlocal("blueCave_deep",{level}), G_getLS(22,18), self.perWidth-10,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=3})

                local str = cfg.attrPool ~= nil and getlocal("blueCave_raidFloorType2") or getlocal("blueCave_raidFloorType1")
                G_addWrapLb(self.barBgSp, ccp(G_getPx(pointSp), -40), str, G_getLS(20,16), self.perWidth-10,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=3,tag=20000+level})
            end
        end
    end
    if cb then
        cb()
    end
end

function blueCaveRaidSD:showRaidAction()
    if G_isNull(self.actionSp) == false then
        self.actionSp:stopAllActions()
        local action = G_getImageSequenceAnimate("blueCave_raidEffect_", 1, 10, 0.1, false)
        self.actionSp:runAction(action)
    end
end

-- 进度条走一格
function blueCaveRaidSD:barGoAction(callBack)
    if self:checkEnd() == true then
        do return end
    end
    if G_isNull(self.barSp) == false then
        self:showRaidAction()
        local nextPoint = self.pointIdx + 1
        local acScale = CCScaleTo:create(0.75, nextPoint*self.perWidth/274, 1)
        local function scaleHHH()
            if self:checkEnd() == true then
                do return end
            end
            if callBack then
                callBack()
            end
        end
        local acFunc = CCCallFunc:create(scaleHHH)
        self.barSp:runAction(CCSequence:createWithTwoActions(acScale, acFunc))
    end
end

function blueCaveRaidSD:attackHandler(noMove)
    if self:checkEnd() == true then
        do return end
    end
    local leftNum = self.pointNum - self.pointIdx
    if leftNum <= 0 then
        do return end
    end
    local leftLevel = self.endLevel - (self.curLevel + self.pointIdx)
    -- print("attackHandler",self.pointIdx,self.pointNum, leftLevel, self.curLevel)
    if noMove ~= true and self.pointIdx > 0 and self.pointIdx%4==0 and leftLevel > 0 then
        local function moveCallBack()
            if self:checkEnd() == true then
                do return end
            end
            self:attackHandler(true)
        end
        self:moveBarHandler(moveCallBack)
    else
        local function battleCallBack()
            self.raidFlag = true
            if self:checkEnd() == true then
                do return end
            end
            if blueCaveVoApi:checkDead() == true then
                local function confirm()
                    self:close()
                end
                G_showSureSD(getlocal("blueCave_raidPrompt1"), nil, confirm)
                do return end
            end

            self:refreshBarPointStatus(3)

            self.pointIdx = self.pointIdx + 1

            local function toNext()
                self:attackHandler()
            end
            if blueCaveVoApi:checkShowSelectBuff() == true then
                local function selectCallBack()
                    if self:checkEnd() == true then
                        do return end
                    end
                    toNext()
                end
                blueCaveVoApi:showSelectBuffSD(self.layerNum+1,self,selectCallBack)
            else
                toNext()
            end
        end
        
        local function barActionCallBack()
            blueCaveVoApi:requestBattle(battleCallBack,nil,true)
        end
        self:refreshBarPointStatus(2)
        self:barGoAction(barActionCallBack)
    end 
end

function blueCaveRaidSD:refreshBarPointStatus(flag)
    if self.barBgSp then
        local level = self.curLevel+self.pointIdx
        -- print("refreshBarPointStatus == ",level,self.curLevel,self.pointIdx)
        local pointSp = tolua.cast(self.barBgSp:getChildByTag(10000+level), "CCSprite")
        if pointSp then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("blueCave_point"..flag..".png")
            if frame then
                pointSp:setDisplayFrame(frame)
            end
        end
        if flag == 3 then
            local lb = tolua.cast(self.barBgSp:getChildByTag(20000+level), "CCLabelTTF")
            if lb then
                lb:setString(getlocal("blueCave_raidFloorType3"))
                lb:setColor(G_ColorRedFlower)
            end
        end
    end
end

function blueCaveRaidSD:getActionTime(num)
    return (num*self.perWidth) / G_SW
end

function blueCaveRaidSD:moveBarHandler(cb)
    if self:checkEnd() == true then
        do return end
    end
    local function addPointCallBack()
        if self:checkEnd() == true then
            do return end
        end
        local leftNum = self.pointNum - self.pointIdx
        -- print("addPointCallBack",leftNum,self.pointNum,self.pointIdx)
        if leftNum >= 5 then
            leftNum = 4
        end
        if G_isNull(self.barBgSp) == false then
            self.barBgSp:setContentSize(CCSizeMake(self.perWidth*self.pointNum, self.barHeight))
            -- print("barBgSp posX == ",G_getPx(self.barBgSp),leftNum*self.perWidth)
            local acMove = CCMoveTo:create(self:getActionTime(leftNum), ccp(G_getPx(self.barBgSp)-leftNum*self.perWidth, G_getPy(self.barBgSp)))
            local function moveHHH()
                if self:checkEnd() == true then
                    do return end
                end
                if cb then
                    cb()
                end
            end
            local acFunc = CCCallFunc:create(moveHHH)
            self.barBgSp:runAction(CCSequence:createWithTwoActions(acMove, acFunc))
        end
    end
    self:addPointHandler(addPointCallBack)
end

function blueCaveRaidSD:checkEnd()
    if self.stopFlag == true then
        self:close()
        return true
    end
    if (self.curLevel + self.pointIdx) >= self.endLevel then
        G_showTipsDialog(getlocal("blueCave_raidPrompt2"))
        self:close()
        return true
    end
    return false
end

function blueCaveRaidSD:closeNew()
    if self.raidFlag == true then
        self.stopFlag = true
    else
        self:close()
    end
end