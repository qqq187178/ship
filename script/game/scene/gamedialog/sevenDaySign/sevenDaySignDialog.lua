-- 新版七日签到界面（2021.07 原来的是 newGiftsDialog）
sevenDaySignDialog=commonDialog:new()

function sevenDaySignDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dayBtns={}
    nc.dayBtns1={}
    nc.hasOpenEndFlag=false
    nc.rewardIconTb={}
    nc.redPoints={}

    G_ap("public/sevenDaySign/sevenDaySignImages")
    G_ap("public/sevenDaySign/sevenDaySignEff")
    G_ap("public/sevenDaySign/sevenDaySignEff1")
    G_ap("public/sevenDaySign/sevenDaySignEff2")

    return nc
end

function sevenDaySignDialog:initTableView()
    local btnNum = newGiftsVoApi:getNewGiftsNum()
    local loginDay = newGiftsVoApi:getLoginDay()

    self.dayIdx = math.min(loginDay, btnNum) -- 当前选中的是第几天


    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 界面关闭
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:showCloseEff()
    end

    self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.bgLayer:setOpacity(0)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(G_SW*0.5, G_SH*0.5)
    self.bgLayer:addChild(touchDialogBg)

    -- 半透明背景
    local bgSp = G_addScale9Sp(self.bgLayer, getCenterPoint(self.bgLayer), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=255})
    self.bgSp = bgSp

    -- 内容的背景
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/sevenDaySign/sevenDaySign_bg_bottom.png", ccp(G_SW*0.5, G_SH*0.5), {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.contentBg = contentBg

    -- 海面背景
    self.seaBg = G_addSp_noPlist(contentBg, "public/sevenDaySign/sevenDaySign_bg_sea.png", ccp(G_getW(contentBg)/2, G_getH(contentBg) - 278), {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0})

    local tvBg = G_addScale9Sp(contentBg, ccp(G_getW(contentBg)/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(contentBg), 225), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0})

    -- 顶部的大奖预览
    self.topBgPos = ccp(G_getW(contentBg)/2, G_getH(contentBg))
    self:refreshTopContent()

    -- 每日登陆奖励展示 tv
    self.tvWidth = G_getW(tvBg)
    self.tvHeight = G_getH(tvBg)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth, self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0, 3))
    self.tv:setMaxDisToBottomOrTop(120)
    tvBg:addChild(self.tv,1)


    -- 领奖按钮

    -- 第{1}天按钮
    local btnY = self.tvHeight + 80
    local function dayClickHandler(object,name,tag)  
        PlayEffect(audioCfg.mouseClick)
        local idx=tag-1000
        -- local dayUnlock = ((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
        -- if(idx>dayUnlock)then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_sevendays_unlock",{idx}),30)
        --     return
        -- end

        self.dayIdx=idx

        self:refreshTabBtn()

        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        if self.smallTitleBg then
            self.smallTitleBg:setScaleX(1)
            self.smallTitleBg:setOpacity(255)
        end
    end

    for i = 1, btnNum do
        local isSuper = newGiftsVoApi:isSuperReward(i) -- 是不是大奖

        local posTb=ccp(10+(i-1)*80, btnY)

        local dayBtn = G_addSp(contentBg, posTb, "sevenDaySign_bg_DayBtn2.png", {anchorCcp=ccp(0, 1), childNum=3, opacity=0})
        dayBtn:setVisible(false)
        self.dayBtns[i]=dayBtn

        local btnImgStr = "sevenDaySign_bg_DayBtn3.png"
        local fontColor = ccc3(30, 24, 14)
        if isSuper == true then
            btnImgStr = "sevenDaySign_bg_DayBtn1.png"
            fontColor = G_ColorWhite
        end
        local dayBtnDown = G_addSp(contentBg, posTb, btnImgStr, {anchorCcp=ccp(0, 1), childNum=2, tag=1000+i, touchNum=5, callFun=dayClickHandler, layerNum=self.layerNum, opacity=0})
        self.dayBtns1[i] = dayBtnDown
        -- 第几天文字
        local dayTitle = G_addLb(contentBg, ccp(dayBtn:getPositionX()+G_getW(dayBtn)/2, dayBtn:getPositionY() - 10), getlocal("ac_bzdl_lb3"), 18, {anchorCcp=ccp(0.5,0.5), childNum=4})
        local dayCountLb = G_addLb(contentBg, ccp(dayTitle:getPositionX(), dayBtn:getPositionY() - 47), i, 30, {anchorCcp=ccp(0.5,0.5), childNum=4, fColor=fontColor})

        -- 奖励红点提示
        local redPointIcon = G_addSp(contentBg, ccp(dayBtn:getPositionX()+G_getW(dayBtn) - 8, btnY+5), "newNumBg.png", {anchorCcp=ccp(0.5, 1), childNum = 4, scale=0.8})
        redPointIcon:setVisible(false)
        self.redPoints[i] = redPointIcon
		local newGiftsVo = newGiftsVoApi:getNewGiftsVo(i)
        if newGiftsVo.num<=0 and loginDay >= i then
            redPointIcon:setVisible(true)
        end

    end

    self:refreshTabBtn()

    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end

end

function sevenDaySignDialog:hideMainUI()
end

function sevenDaySignDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth, self.tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 标题背景
        local titleBg = G_addScale9Sp(cell, ccp(self.tvWidth/2, self.tvHeight), "sevenDaySign_bg_title.png", CCRect(41, 36, 1, 1), CCSizeMake(295, 36), {anchorCcp=ccp(0.5, 1), childNum=1})
        
        if self.hasOpenEndFlag == false then
            titleBg:setScaleX(0)
            titleBg:setOpacity(0)
        else
            titleBg:setScaleX(1)
            titleBg:setOpacity(255)
        end
        self.smallTitleBg = titleBg
        -- 标题
        local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("sevenDaySign_rewardTitle",{self.dayIdx}), 20, {anchorCcp=ccp(0.5,0.5), childNum=1})

		local newGiftsVo = newGiftsVoApi:getNewGiftsVo(self.dayIdx)
		local award = newGiftsVo.award
        local iconY = 135

        local rewardBtnY = 50
        local iconSize = 80
		
        if award then
    		for k,v in pairs(award) do

                local iconX = 55 + (iconSize/2) +(k-1)*90

                local iconContiner = G_addScale9Sp(cell, ccp(iconX, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconSize, iconSize), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=2, layerNum=self.layerNum})

    			local icon, iconScale = G_getItemIcon(v,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true)
    	        icon:setAnchorPoint(ccp(0.5, 0.5))
    	      	icon:setPosition(getCenterPoint(iconContiner))
    			icon:setIsSallow(false)
    			icon:setTouchPriority(-(self.layerNum-1)*20-3)
    			iconContiner:addChild(icon,2)

                -- iconBg
                local isSuper = newGiftsVoApi:isSuperReward(self.dayIdx) -- 是不是大奖
                local bgStr = "sevenDaySign_bg_item1.png"
                if isSuper == true then
                    bgStr = "sevenDaySign_bg_item.png"
                end
                local iconBg = G_addSp(iconContiner, getCenterPoint(iconContiner), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
                
                if self.hasOpenEndFlag == false then
                    iconContiner:setScale(0)

                    iconContiner:setPositionX(self.tvWidth/2)
                    iconContiner:setPositionX(self.tvWidth/2)
                end

                if icon and iconBg then
                    local data = {iconContiner=iconContiner, pos=ccp(iconX, iconY)} -- 位置、背景以及奖励图标
                    table.insert(self.rewardIconTb, data) 
                end
    		end
        end
		
		local loginDay=newGiftsVoApi:getLoginDay()

        local btnStr = getlocal("daily_scene_get")
        -- if newGiftsVo.num>0 then -- 已经领过奖励
        --     btnStr = getlocal("activity_hadReward")
        -- else
        --     if loginDay < self.dayIdx then
        --         btnStr = getlocal("noReached")
        --     end
        -- end

        local function rewardHandler(tag,object)
            PlayEffect(audioCfg.mouseClick)

            -- 奖励已经领取
            local tipStr
            if newGiftsVo.num > 0 then
                tipStr = getlocal("backstage10007")
            elseif loginDay < self.dayIdx then
                local leftDay = self.dayIdx - loginDay
                tipStr = getlocal("sevenDaySign_topDesc_lb1", {leftDay})
            end

            if tipStr ~= nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                do return end
            end

            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local function newuserawardCallback(fn,data)
                    if base:checkServerData(data)==true then
                        local callsVo = activityVoApi:getActivityVo("calls")
                        if callsVo ~= nil and activityVoApi:isStart(callsVo) == true then
                            activityVoApi:updateShowState(callsVo)
                            callsVo.stateChanged = true -- 强制更新数据
                        end

                        if self.redPoints[self.dayIdx] then
                            self.redPoints[self.dayIdx]:setVisible(false)
                        end
                        
                        if self==nil or self.tv==nil then
                            do return end
                        end
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                        local awardTb=newGiftsVoApi:getAwardStr(self.dayIdx)
                        G_showRewardTip(awardTb)

                        -- 刷新上面的奖励展示
                        self:refreshTopContent()
                    end
                end
                socketHelper:newuseraward(self.dayIdx,newuserawardCallback)
            end
        end

        -- 领奖按钮
        local menuItemAward=GetButtonItem("sevenDaySign_btn.png","sevenDaySign_btn_down.png","sevenDaySign_btn_down.png",rewardHandler,nil,btnStr,G_getLS(20, 16))
        local menuAward=CCMenu:createWithItem(menuItemAward)
        menuAward:setAnchorPoint(ccp(0.5,0.5))
        menuAward:setPosition(ccp(self.tvWidth/2, 40))
        menuAward:setTouchPriority(-(self.layerNum-1)*20-5)
        cell:addChild(menuAward,1)

        self.rewardBtn = menuItemAward

        if self.hasOpenEndFlag == false then
            menuItemAward:setOpacity(0)
        end

        -- 按钮状态处理
		if newGiftsVo.num<=0 and loginDay >= self.dayIdx then
        else
            menuItemAward:setEnabled(false)
		end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function sevenDaySignDialog:refreshTabBtn()
    local btnNum = newGiftsVoApi:getNewGiftsNum()
    for i=1, btnNum do
        self.dayBtns[i]:setVisible(false)
    end
    -- self.dayBtns[self.dayIdx]:setVisible(true)
end

function sevenDaySignDialog:refreshTopContent()
    if self.topBg and tolua.cast(self.topBg,"LuaCCScale9Sprite") then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end
    self.topBg = G_addScale9Sp(self.contentBg, self.topBgPos, "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.contentBg), 540), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})

    -- 奖励名字底图
    local topTitleBg = G_addSp(self.topBg, ccp(-500, G_getH(self.topBg) - 70), "sevenDaySign_bg_topTItle.png", {anchorCcp=ccp(0, 0), childNum=1})
    if self.hasOpenEndFlag == false then
        topTitleBg:setPositionX(-500)
    else
        topTitleBg:setPositionX(-30)
    end

    local dayNum, showRewardCfg = newGiftsVoApi:getShowRewardDay() -- 需要展示的是哪天的奖励
    local loginDay = newGiftsVoApi:getLoginDay() -- 已经的登陆了多少天
    local showType -- 奖励展示形式 1 是船
    if showRewardCfg then
        showType = showRewardCfg.showType
    end

    local topDescStr = ""
    local nameStr = ""

    if loginDay < dayNum then -- 再登录{1}可获得领取
        local leftDay = dayNum - loginDay
        if leftDay > 1 then
            topDescStr = getlocal("sevenDaySign_topDesc_lb1", {leftDay})
        else
            topDescStr = getlocal("sevenDaySign_topDesc_lb3")
        end
    elseif loginDay == dayNum then -- 今日可领取
        topDescStr = getlocal("sevenDaySign_topDesc_lb2")
    elseif loginDay > dayNum then -- 登录{1}天可领取
        topDescStr = getlocal("sevenDaySign_topDesc_lb4", {dayNum})
    end
    -- 顶上的描述
    local topDescBg = G_addSp(self.topBg, ccp(G_getW(self.topBg)/2, -30), "sevenDaySign_bg_topDesc.png", {anchorCcp=ccp(0.5, 0), childNum=4})
    local topDescLb = G_addWrapLb(topDescBg, ccp(G_getW(topDescBg)/2, 36), topDescStr, G_getLS(20, 18), 510, {anchorCcp=ccp(0.5, 0), lbType="center"})
    self.topDescBg = topDescBg
    -- 大奖图标
    if showType == 1 then -- 船
        local strShip = boatSkinVoApi:getFleetPicWithSkin(3,showRewardCfg.show, nil, true)
        self.shipSp = G_addSp(self.topBg, getCenterPoint(self.topBg), strShip, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        if self.hasOpenEndFlag == false then
            self.shipSp:setOpacity(0)
            self.shipSp:setScale(2.5)
        else
            self.shipSp:setOpacity(255)
            self.shipSp:setScale(1)
        end
        local fleetId = tonumber(RemoveFirstChar(showRewardCfg.show))
        if tankCfg[fleetId] then
            namestr = getlocal(tankCfg[fleetId].name)
        end
    end
    -- 大奖名字
    local lbW = 340
    local nameLb = G_addWrapLb(topTitleBg, ccp(G_getW(topTitleBg)/2, G_getH(topTitleBg) - 25), namestr, G_getLS(40, 28), G_getW(topTitleBg) - 20, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(249, 238, 195), lbType="center", childNum=1})
    self.topTitleBg = topTitleBg

    self:addTopEff()
end

-- 标题文字上的横光
function sevenDaySignDialog:showTitleEff()
    if self.topTitleBg and tolua.cast(self.topTitleBg, "LuaCCSprite") then
        -- 横光
        local lineSp = CCSprite:createWithSpriteFrameName("sevenDaySign_lb_light.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(252, G_getH(self.topTitleBg) - 53)
        lineSp:setScaleX(1.2)
        lineSp:setScaleY(1)
        self.topTitleBg:addChild(lineSp)

        local scale1 = CCScaleTo:create(1.5, 0.6, 0.4)
        local scale2 = CCScaleTo:create(1.5, 1.2, 1)
        local fade1 = CCFadeTo:create(1.5, 0)
        local fade2 = CCFadeTo:create(1.5, 255)

        local spawn1 = G_getActionSpawn({fade1,scale1})
        local spawn2 = G_getActionSpawn({fade2,scale2})
        local lineSeq = G_getActionSequence({spawn1, spawn2})
        local lineRepeat = CCRepeatForever:create(lineSeq)
        lineSp:runAction(lineRepeat)
    end
end

-- 船上面的特效
function sevenDaySignDialog:addTopEff()
    if self.topBg and tolua.cast(self.topBg, "LuaCCScale9Sprite") then
        -- 火光
        local scaleHgEff = 2.0
        local hgSp = CCSprite:createWithSpriteFrameName("sevenDaySign_huoxing_1.png")
        hgSp:setAnchorPoint(ccp(0.5, 0))
        hgSp:setPosition(ccp(G_getW(self.topBg)/2, -30 * scaleHgEff))
        self.topBg:addChild(hgSp, 4)

        local hgAnimArr=CCArray:create()
        local hgFrame   
        for kk=1,13 do
            hgFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("sevenDaySign_huoxing_"..kk..".png")
            if hgFrame then
                hgAnimArr:addObject(hgFrame)
            end
        end
        local hgAnimation=CCAnimation:createWithSpriteFrames(hgAnimArr)
        hgAnimation:setDelayPerUnit(0.07)
        local hgAnimate=CCAnimate:create(hgAnimation)
        hgSp:runAction(CCRepeatForever:create(hgAnimate))
        hgSp:setScale(scaleHgEff)
        -- G_setBlendFunc(hgSp, GL_ONE, GL_ONE)

        hgSp:setOpacity(0)
        self.hgSp = hgSp
    end
    self:showTitleEff()
end

-- 界面关闭动画
function sevenDaySignDialog:showCloseEff()
    local bgScaleEffSp

    -- 滚着的那个块
    local hightLightSp = G_addSp_noPlist(self.bgLayer, "public/sevenDaySign/sevenDaySign_highLight_bg.png", getCenterPoint(self.bgLayer), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=0, opacity=0})
    -- 界面关闭
    local function overEffFun()
        self:close()
    end

    -- 位移动画
    local function moveToIcon()
        local posX = 507
        local posY = G_SH - 142

        if mainUiQuickBtn then
            local globalPos = mainUiQuickBtn:getBtnGlobalPos("newGift")
            if globalPos then
                posX = globalPos.x
                posY = globalPos.y
            end
        end

        -- 缩放、滚动、位移
        local function callBack1()
            -- 位移结束后收进图标的序列帧
            local eff1=G_addOneEff(self.bgLayer, ccp(posX, posY), 20, "sevenDaySign_eff_sq_", {delay = 0.03, childNum=3, isOne=true, callBack=overEffFun, scale=1})
            G_setBlendFunc(eff1, GL_SRC_ALPHA, GL_ONE)
        end
        local scale1 = CCScaleTo:create(0.23,0.5,0.5)
        local scale2 = CCScaleTo:create(0.27,0.1, 0.067)
        local scale3 = CCScaleTo:create(0.5,0.04, 0.027)
        local moveTo1=CCMoveTo:create(0.5,ccp(posX,posY))
        local fade1=CCFadeIn:create(0.13)
        local fade2=CCFadeOut:create(0.13)
        local scaleSeq = G_getActionSequence({fade1, scale1,scale2,scale3})
        local acRotation = CCRotateTo:create(0.5,180)

        local endfunc = CCCallFunc:create(callBack1)
        local fadeSeq = G_getActionSequence({moveTo1, fade2, endfunc})
        local acSpawn = G_getActionSpawn({scaleSeq,acRotation,fadeSeq})
        
        if hightLightSp then
            hightLightSp:runAction(acSpawn)
        end
    end
    -- 面板叠加层
    local function callBack()
        -- 面板缩放序列帧
        bgScaleEffSp=G_addOneEff(self.bgLayer, getCenterPoint(self.bgLayer), 20, "sevenDaySign_eff_scale_", {delay = 0.03, childNum=3, isOne=true, callBack=moveToIcon, scale=2})
        G_setBlendFunc(bgScaleEffSp, GL_SRC_ALPHA, GL_ONE)
    end
    local function showHighLightBgFunc()
        -- 渐入、缩放
        local scale1 = CCScaleTo:create(0.13, 0.5, 0.5)
        local fade1 = CCFadeTo:create(0.13, 0)
        local func1 = CCCallFunc:create(callBack)

        local acSpawn = G_getActionSpawn({fade1,scale1})
        local hightLightSeq = G_getActionSequence({acSpawn, func1})
        G_setBlendFunc(hightLightSp, GL_SRC_ALPHA, GL_ONE)
        hightLightSp:runAction(hightLightSeq)
    end

    -- 界面整体缩小
    local scale1=CCScaleTo:create(0.13, 0)
    local acArr=CCArray:create()
    local callFunc=CCCallFunc:create(showHighLightBgFunc)
    acArr:addObject(scale1)
    acArr:addObject(callFunc)

    local seq=CCSequence:create(acArr)
    self.contentBg:runAction(seq)

    -- 终止关闭动画
    local function stopCloseEff()
        self.bgLayer:stopAllActions()
        self:close()
    end
    local closeSp = G_addScale9Sp(self.bgLayer, getCenterPoint(self.bgLayer), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum, callFun=stopCloseEff})
end

-- 界面出现动画
function sevenDaySignDialog:show() 
    local function callBack()
        
        self:hideMainUI()

        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end

    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    callBack()

    -- 透明背景渐入
    local fade1=CCFadeIn:create(0.25)
    local acArr1=CCArray:create()
    acArr1:addObject(fade1)

    local seq1=CCSequence:create(acArr1)
    self.bgSp:runAction(seq1)

    -- UI面板底图透明度淡入0.5S
    local fade2=CCFadeIn:create(0.5)
    local acArr2=CCArray:create()
    acArr2:addObject(fade2)

    local seq2=CCSequence:create(acArr2)
    self.contentBg:runAction(seq2)

    -- 海面背景出现
    local delay1 = CCDelayTime:create(0.1)
    local scale1=CCScaleTo:create(0.35, 1)
    local acArr1=CCArray:create()
    acArr1:addObject(delay1)
    acArr1:addObject(scale1)

    local seq1=CCSequence:create(acArr1)
    self.seaBg:runAction(seq1)    

    -- 大奖标题出现
    local function func3()
        -- 文字扫光
        local txtSgSp = CCSprite:createWithSpriteFrameName("sevenDaySign_sg_glow_1.png")
        txtSgSp:setAnchorPoint(ccp(0, 0))
        txtSgSp:setPosition(ccp(0, 28 - 100))
        self.topTitleBg:addChild(txtSgSp, 3)
        local sgAnimArr=CCArray:create()
        local sgFrame
        for kk=1,13 do
            sgFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("sevenDaySign_sg_glow_"..kk..".png")
            if sgFrame then
                sgAnimArr:addObject(sgFrame)
            end
        end
        local sgAnimation=CCAnimation:createWithSpriteFrames(sgAnimArr)
        sgAnimation:setDelayPerUnit(0.07)
        -- txtSgSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(sgAnimation),CCDelayTime:create(2))))
        txtSgSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(sgAnimation),CCDelayTime:create(2)))
        -- G_setBlendFunc(txtSgSp, GL_ONE, GL_ONE)
    end
    local tarX = -30
    local tarY = G_getH(self.topBg) - 70
    local delay3 = CCDelayTime:create(0.25)
    local moveTo3=CCMoveTo:create(0.25,ccp(tarX,tarY))
    local acArr3=CCArray:create()
    local callFunc3=CCCallFunc:create(func3)
    acArr3:addObject(delay3)
    acArr3:addObject(moveTo3)
    acArr3:addObject(callFunc3)

    local seq3=CCSequence:create(acArr3)
    self.topTitleBg:runAction(seq3)

    -- 船出现
    local delay4 = CCDelayTime:create(0.25)
    local fade4 = CCFadeTo:create(0.3, 255)
    local scale4 = CCScaleTo:create(0.3, 1)

    local spawn1 = G_getActionSpawn({fade4,scale4})
    local shipSeq = G_getActionSequence({delay4, spawn1})
    self.shipSp:runAction(shipSeq)

    -- 日期栏淡入
    for k, v in pairs(self.dayBtns) do
        local delay = CCDelayTime:create(0.25)
        local fade = CCFadeTo:create(0.5, 255)

        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fade)
    
        local seq=CCSequence:create(acArr)
        v:runAction(seq)
    end

    for k, v in pairs(self.dayBtns1) do
        local delay = CCDelayTime:create(0.25)
        local fade = CCFadeTo:create(0.5, 255)

        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fade)
    
        local seq=CCSequence:create(acArr)
        v:runAction(seq)
    end

    -- 小横条出现
    if self.hasOpenEndFlag == false and self.smallTitleBg and tolua.cast(self.smallTitleBg, "LuaCCScale9Sprite") then
        local delay = CCDelayTime:create(0.25)
        local fade = CCFadeTo:create(0.5, 255)
        local scale = CCScaleTo:create(0.5, 1, 1)
    
        local spawn = G_getActionSpawn({fade,scale})
        local titleSeq = G_getActionSequence({delay, spawn})
        self.smallTitleBg:runAction(titleSeq)
    end

    -- 奖励图标
    if self.rewardIconTb then
        for k, v in pairs(self.rewardIconTb) do
            local iconContiner = v.iconContiner
            local pos = v.pos

            -- 图标的动画
            if iconContiner then
                local scale1 = CCScaleTo:create(0.2, 1.2)
                local scale2 = CCScaleTo:create(0.36, 1)
                local delay1 = CCDelayTime:create(0.25)
                local delay2 = CCDelayTime:create(0.45)
                local moveTo1=CCMoveTo:create(0.36,pos)
                local scaleSeq1 = G_getActionSequence({delay1, scale1, scale2})
                local moveSeq1 = G_getActionSequence({delay2, moveTo1})
                local acSpawn1 = G_getActionSpawn({scaleSeq1,moveSeq1})
                iconContiner:runAction(acSpawn1)
            end
        end
    end

    -- 领奖按钮出现
    if self.rewardBtn then
        local delay = CCDelayTime:create(0.5)
        local fade = CCFadeTo:create(0.75, 255)
    
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fade)
    
        local seq=CCSequence:create(acArr)
        self.rewardBtn:runAction(seq)
    end

    -- 聚焦序列帧
    local btnNum = newGiftsVoApi:getNewGiftsNum()
    local loginDay = newGiftsVoApi:getLoginDay()

    local dayIdx = math.min(loginDay, btnNum) -- 定位到第几天
    if dayIdx then
        local posx = 50+(dayIdx-1)*80
        local posy = self.tvHeight + 80 - 37

        local function showFocus()
            local eff1=G_addOneEff(self.contentBg, ccp(posx, posy), 21, "sevenDaySign_eff_jvjiao_", {delay = 0.05, childNum=4, isOne=true, scale=1})
            G_setBlendFunc(eff1, GL_SRC_ALPHA, GL_ONE)
        end

        local delay1 = CCDelayTime:create(0.55)
        local callFunc3=CCCallFunc:create(showFocus)

        local acArr=CCArray:create()
        acArr:addObject(delay1)
        acArr:addObject(callFunc3)
    
        local seq=CCSequence:create(acArr)
        self.contentBg:runAction(seq)
    end

    -- 火星淡入
    if self.hgSp then
        local delay = CCDelayTime:create(0.25)
        local fade = CCFadeTo:create(0.35, 255)
    
        local seq = G_getActionSequence({delay, fade})
        self.hgSp:runAction(seq)
    end

    if self.topDescBg then
        local delay = CCDelayTime:create(0.25)
        local fade = CCFadeTo:create(0.35, 255)
    
        local seq = G_getActionSequence({delay, fade})
        self.topDescBg:runAction(seq)
    end

    self.hasOpenEndFlag = true
end


function sevenDaySignDialog:dispose()

    G_rp("public/sevenDaySign/sevenDaySignImages")
    G_rp("public/sevenDaySign/sevenDaySignEff")
    G_rp("public/sevenDaySign/sevenDaySignEff1")
    G_rp("public/sevenDaySign/sevenDaySignEff2")
    G_rj("public/sevenDaySign/sevenDaySign_bg_bottom.png")
    G_rj("public/sevenDaySign/sevenDaySign_highLight_bg.png") 
    G_rj("public/sevenDaySign/sevenDaySign_bg_sea.png")

    self.topDescBg = nil
    self.hgSp= nil
    self.rewardBtn = nil
    self.rewardIconTb = nil
    self.hasOpenEndFlag = nil
    self.dayBtns = nil
    self.dayBtns1 = nil
    self.dayIdx = nil
    self.tvWidth = nil
    self.tvHeight = nil
    self.tv = nil
    self.topBgPos = nil
    self.topBg = nil
    self.bgSp = nil
    self.seaBg = nil
    self.topTitleBg = nil
    self.shipSp = nil
    self.smallTitleBg = nil
    self.contentBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

