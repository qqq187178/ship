-- 金色传说
acJscsDialog=commonDialog:new()

function acJscsDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        -- btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/armyUniform/armyUniformImage.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    
    return nc
end

function acJscsDialog:resetTab()
    local btnW1=308
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acJscsDialog:refreshRedBg()
    local show_tab1=acJscsVoApi:canReward_tab1()
    local show_tab2=acJscsVoApi:canReward_tab2()
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acJscsDialog:initTableView()
    local function refreshFunc()
        if self:checkCanRefresh() == true then
            self:initContent()
            self:refreshRedBg()
        end
    end
    acJscsVoApi:requestInitData(refreshFunc)
end

function acJscsDialog:initContent()
    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)
    local vo=acJscsVoApi:getAcVo()
    local showRate = vo.acCfg.showRate 
    -- 活动时间
    local timeStr1 = acJscsVoApi:getTimeStr()
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy - 70), "common_infoBg1.png", CCRect(46, 39, 1, 1), CCSizeMake(G_VisibleSizeWidth - 10 , 78), {anchorCcp=ccp(0.5,1), childNum=2, childNum=12})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, G_getH(timebg)/2 + 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, G_getH(timebg)/2 - 5), timeStr1, fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- i
    local paramTb={{showRate}, {}}
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward("default")
        local rewardName = FormatItem(rewardData)[1].name
        paramTb={{showRate, rewardName}, {}, {rewardName}}
    end
    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={}
        for i=4,1,-1 do
            local lbStr = "ac_jscs_info"
            table.insert(tabStr,"\n")
            if (i == 1 or i == 3) and base.harmonyversion == 1 then
                lbStr = "sh_ac_jscs_info"
            end
            table.insert(tabStr,getlocal(lbStr..i, paramTb and paramTb[i] or {}))
        end
        table.insert(tabStr,"\n")
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,18),nil,nil,nil)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    infoItem:setAnchorPoint(ccp(1, 0.5))
    local infoMenu=CCMenu:createWithItem(infoItem)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    infoMenu:setPosition(ccp(G_getW(timebg) - 10, G_getH(timebg)/2))
    timebg:addChild(infoMenu)

    
    self.contentPosY = timebg:getPositionY() - G_getH(timebg) - 5
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acJscsDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acJscsDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJscsDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJscsDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acJscsTab1:new()
        elseif(tabType==2)then
            tab=acJscsTab2:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

-- 刷新数据
function acJscsDialog:refreshData()
    self.initTime = base.serverTime
    local function refreshFunc()
        if self:checkCanRefresh() == true then
            self:updateUI()
        end
    end
    acJscsVoApi:requestInitData(refreshFunc)
end

function acJscsDialog:updateUI()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acJscsDialog:tick()
    
    if acJscsVoApi:acIsStop()==true then
        self:close()
        do return end
    end

    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
    if acJscsVoApi:isToday() == false then
        self:refreshData()
    end
end

-- 第一个页签的抽奖结果展示
function acJscsDialog:displayReward(reward, oldPoint, newPoint, useCritProp)

    if self.effectLayer then
        do return end
    end

    local vo = acJscsVoApi:getAcVo()
            
    
    local lotteryNum = SizeOfTable(reward)
    
    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.effectLayer:setAnchorPoint(ccp(0.5, 0))
    self.effectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.effectLayer, 13)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(self.effectLayer:getContentSize().width / 2, G_VisibleSizeHeight - 600)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        self.effectLayer:removeFromParentAndCleanup(true)
        self.effectLayer = nil
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEndFunc, fadeOut})
    effectSp:runAction(seq)
    
    local function clickRewardLayer()
        if self.showRewardEndFlag == true and self.rewardLayer then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.rewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    self.rewardLayer:setOpacity(0)
    self.rewardLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.rewardLayer, 14)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    self.rewardLayer:addChild(heiseSp, 1)
    
    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    for k, v in pairs(reward) do
        local uniformVo = armyUniformVoApi:getUniformVo(v)
        local iconSp = armyUniformVoApi:getIconSp(uniformVo, {layerNum = self.layerNum + 1, showType = 0, bg = 1})
        iconSp:setAnchorPoint(ccp(0.5, 0.5))
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.rewardLayer:addChild(iconSp, 2)
        iconSp:setScale(0)
        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local uniformCfg = armyUniformVoApi:getUniformCfg(uniformVo.key)
        if uniformCfg and uniformCfg.quality then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. (uniformCfg.quality + 1) .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if (uniformCfg.quality + 1) == 5 then
                -- local kuangSp = CCSprite:createWithSpriteFrameName("adj_effect_kuang.png")
                -- kuangSp:setAnchorPoint(ccp(0.5, 0.5))
                -- kuangSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                -- kuangSp:setVisible(false)
                -- self.rewardLayer:addChild(kuangSp, 3)
                -- table.insert(iconSp.childList, kuangSp)
                
                -- local kuangFadeOut = CCFadeOut:create(0.5)
                -- local kuangFadeIn = CCFadeIn:create(0.5)
                -- local kuangSeq = G_getActionSequence({kuangFadeOut, kuangFadeIn})
                -- local kuangRepeat = CCRepeatForever:create(kuangSeq)
                -- kuangSp:runAction(kuangRepeat)
                
                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan1Sp, 1)
                table.insert(iconSp.childList, xuanzhuan1Sp)
                
                local xuanzhuan1Rotate = CCRotateBy:create(1, 90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)
                
                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan2Sp, 1)
                table.insert(iconSp.childList, xuanzhuan2Sp)
                
                local xuanzhuan2Rotate = CCRotateBy:create(1, -90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)
    
    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2, scale3, scale4 = 1.2, 1, 2.4, 2
        for k, v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            if k == lotteryNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)

    local lbY = G_VisibleSizeHeight/2 + 290
    if lotteryNum == 1 then
        lbY = G_getH(self.rewardLayer)/2 + 90
    end

    -- 进度增加的lb
    local lbNode = CCNode:create()
    lbNode:setAnchorPoint(ccp(0.5, 0.5))
    lbNode:setPosition(G_SW/2, lbY)
    self.rewardLayer:addChild(lbNode, 2)

    if vo and vo.acCfg and oldPoint and newPoint then
        if newPoint < oldPoint then
            newPoint = newPoint + vo.acCfg.maxValue
        end

        local addPoint = newPoint - oldPoint - (lotteryNum * vo.acCfg.addValue)
        if addPoint > 0 then -- 如果有增加额外进度的话做个提示
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jscs_lb20",{addPoint}),30)
        end

        -- 累计增加的进度值
        local descLb1 = G_addLb(lbNode, ccp(0, 0), getlocal("ac_jscs_lb18", {lotteryNum * vo.acCfg.addValue}), G_getLS(24, 20), {anchorCcp=ccp(0, 0.5)})
        local descLb2 = G_addLb(lbNode, ccp(G_getW(descLb1) + 10, 0), "", G_getLS(24, 20), {anchorCcp=ccp(0, 0.5), fColor=ccc3(234,154,102)})
        -- 额外增加的进度值
        if addPoint > 0 then
            descLb2:setString(getlocal("ac_jscs_lb19", {addPoint}))
        end
        local lbWidth = G_getW(descLb1) + 10 + G_getW(descLb2)
        lbNode:setContentSize(CCSizeMake(lbWidth,1))
        lbNode:setScale(0)
    end

    local function rwdHandler4()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2 = 1.2, 1
        local nodeDelayTime = CCDelayTime:create(delayTmp)
        local nodeScale1 = CCScaleTo:create(time1, scale1, scale1)
        local nodeScale2 = CCScaleTo:create(time2, scale2, scale2)
        local acList = {nodeDelayTime, nodeScale1, nodeScale2}
        local iconSeq = G_getActionSequence(acList)
        lbNode:runAction(iconSeq)
    end

    local rwdFunc4 = CCCallFunc:create(rwdHandler4)
    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3, rwdFunc4})
    self.rewardLayer:runAction(rwdSeq)

end

function acJscsDialog:dispose()
    spriteController:removePlist("public/armyUniform/armyUniformImage.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    
    self.layerNum = nil
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end