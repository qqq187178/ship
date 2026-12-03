mainUiBtnBar3={}

function mainUiBtnBar3:new(layer)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layer=layer
    self.layerNum=-25
    self.sy=G_VisibleSizeHeight-332--350
    self.switchFlag = 0--0 展开  1 关闭
    self.tabIcon = {}
    self.tabFlicker = {}
    self.tabFlickerFlag={}
    self.iconMaxNum = 20
    return nc
end 

function mainUiBtnBar3:show()
    --2021 番茄节新加
    local isShowHBtn2 = self:showWy()
    if isShowHBtn2 == true then --acWyjzVoApi:acIsStop() == false
        if sx==G_VisibleSizeWidth then
            sx = sx - 0
        end
        self:showFqhd2021(sx,self.sy)
        if self.switchFlag == 0 then
            sx = sx - 100
        end
    end
end

function mainUiBtnBar3:showWy()
    local xsndVo = activityVoApi:getActivityVo("xsnd") -- 小试牛刀
    local jnttVo = activityVoApi:getActivityVo("jntt") -- 金牛踏蹄
    local zzjx2Vo = activityVoApi:getActivityVo("zzjx2") -- 指针精选2
    local nqctVo = activityVoApi:getActivityVo("nqct") -- 牛气冲天
    local wyhdVo = activityVoApi:getActivityVo("wyhd") -- 五一活动
    local pfzmVo = activityVoApi:getActivityVo("pfzm") -- 皮肤专卖
    local zsfdVo = activityVoApi:getActivityVo("zsfd") -- 赠送福袋
    if  (xsndVo~=nil and xsndVo.acCfg and activityVoApi:isStart(xsndVo) and xsndVo.acCfg.version == 7) or
        (jnttVo~=nil and jnttVo.acCfg and activityVoApi:isStart(jnttVo) and jnttVo.acCfg.version == 7) or
        (zzjx2Vo~=nil and zzjx2Vo.acCfg and activityVoApi:isStart(zzjx2Vo) and zzjx2Vo.acCfg.version == 10) or
        (pfzmVo~=nil and activityVoApi:isStart(pfzmVo) and pfzmVo.acCfg.version == 37) or
        (wyhdVo~=nil and activityVoApi:isStart(wyhdVo) and wyhdVo.acCfg.version == 3) or
        (zsfdVo~=nil and zsfdVo.acCfg and activityVoApi:isStart(zsfdVo) and zsfdVo.acCfg.version == 3)
    then
        return true
    end
    return false
end

function mainUiBtnBar3:showDw()
    local xsndVo = activityVoApi:getActivityVo("xsnd") -- 小试牛刀
    local jnttVo = activityVoApi:getActivityVo("jntt") -- 金牛踏蹄
    local zzjx2Vo = activityVoApi:getActivityVo("zzjx2") -- 指针精选2
    local nqctVo = activityVoApi:getActivityVo("nqct") -- 牛气冲天
    local wyhdVo = activityVoApi:getActivityVo("wyhd") -- 五一活动
    local pfzmVo = activityVoApi:getActivityVo("pfzm") -- 皮肤专卖
    local zsfdVo = activityVoApi:getActivityVo("zsfd") -- 赠送福袋
    if  (xsndVo~=nil and xsndVo.acCfg and activityVoApi:isStart(xsndVo) and xsndVo.acCfg.version == 6) or
        (jnttVo~=nil and jnttVo.acCfg and activityVoApi:isStart(jnttVo) and jnttVo.acCfg.version == 6) or
        (zzjx2Vo~=nil and zzjx2Vo.acCfg and activityVoApi:isStart(zzjx2Vo) and zzjx2Vo.acCfg.version == 8) or
        (zzjx2Vo~=nil and zzjx2Vo.acCfg and activityVoApi:isStart(zzjx2Vo) and zzjx2Vo.acCfg.version == 9) or
        (pfzmVo~=nil and activityVoApi:isStart(pfzmVo) and pfzmVo.acCfg.version == 36) or
        (wyhdVo~=nil and activityVoApi:isStart(wyhdVo) and wyhdVo.acCfg.version == 2) or
        (zsfdVo~=nil and zsfdVo.acCfg and activityVoApi:isStart(zsfdVo) and zsfdVo.acCfg.version == 2)
    then
        return true
    end
    return false
end

function mainUiBtnBar3:showBz()
    local bzdlVo = activityVoApi:getActivityVo("bzdl")
    if (bzdlVo == nil) or (bzdlVo and (activityVoApi:isStart(bzdlVo) == false)) or (bzdlVo and bzdlVo.showIcon and bzdlVo.showIcon == 0) then
        return false
    end
    return true
end

function mainUiBtnBar3:tick()

end

function mainUiBtnBar3:resetBtn()
    self.pauseTick = true
    self:disPose()
    self:show()
    self.pauseTick = false
end

function mainUiBtnBar3:disPose()
    if self.tabIcon then
        for k,v in pairs(self.tabIcon) do
            if v then
                v:removeFromParentAndCleanup(true)
                v=nil
            end
        end
    end
    if self.officialWebsiteBtn then
        self.officialWebsiteBtn:removeFromParentAndCleanup(true)
        self.officialWebsiteBtn=nil 
    end
    if self.switchBtn then
        self.switchBtn:removeFromParentAndCleanup(true)
        self.switchBtn = nil
    end
    self.tabIcon = {}
    self.tabFlicker = {}
    self.tabFlickerFlag = {}
end

--荣耀密令
function mainUiBtnBar3:showRymlBtn(sx)
    
end

function mainUiBtnBar3:checkRymlIsStart()
    
end

--自动续费月卡
function mainUiBtnBar3:showCardBtn(sx)
    
end

--德国召回礼包按钮222
function mainUiBtnBar3:showGerrecallBtn(sx)
    
end

--显示3k绑定手机按钮
function mainUiBtnBar3:show3KBindPhoneBtn(sx)
    
end

--显示德国绑定邮箱按钮
function mainUiBtnBar3:showMovgaBindMailBtn(sx)
    
end

--实名认证按钮??
function mainUiBtnBar3:showRNRegisterIcon(sx)
    
end

function mainUiBtnBar3:getSwitchFlag()
    return self.switchFlag
end
function mainUiBtnBar3:setSwitchFlag(flag)
    self.switchFlag = flag
end


--将左边图标按钮折叠
function mainUiBtnBar3:foldIcons()
    local iconNum = 0
    local costTime = 0
    if self.tabIcon then
        local icon = nil
        for i=1,self.iconMaxNum do
            icon = self.tabIcon["icon"..i]
            if icon~=nil then
                costTime = 0.1+iconNum*0.1
                self:foldOneIcon(icon,i,G_VisibleSizeWidth,self.sy,costTime)
                iconNum = iconNum + 1
            end
        end
    end 
    if costTime > 0 then
        return  costTime+0.1,iconNum
    end
    return 0,iconNum
end

function mainUiBtnBar3:foldOneIcon(icon,index,iconX,iconY,moveTime)
    if icon~=nil then
        icon:stopAllActions()
        local function hideAll()
            --光圈
            local metalSp=tolua.cast(icon:getChildByTag(10101),"CCSprite")
            if metalSp ~= nil then
                metalSp:removeFromParentAndCleanup(true)
                metalSp = nil

                self.tabFlicker["f"..index] = nil
                self.tabFlickerFlag["f"..index] = true
            end

            local txtLb = tolua.cast(icon:getChildByTag(1),"CCLabelTTF")
            if txtLb ~= nil then
                txtLb:setVisible(false)
            end

            local newsIcon = tolua.cast(icon:getChildByTag(10),"LuaCCScale9Sprite")
            if newsIcon ~= nil then
               newsIcon:setVisible(false)
            end

            if index == 3 then
                local btnItem = tolua.cast(icon:getChildByTag(11),"CCMenuItemSprite")
                if btnItem then
                    local btnLabel = tolua.cast(btnItem:getChildByTag(12),"CCLabelTTF")
                    if btnLabel then
                        btnLabel:setVisible(false)
                    end
                end
            end
            icon:setPosition(ccp(iconX + mainUI.m_changePosXWhenIconsHide,iconY))--移到屏幕外
        end

        local moveTo=CCMoveTo:create(moveTime,CCPointMake(iconX,iconY))
        local fadeOut = CCFadeOut:create(0.1)
        local callFunc=CCCallFuncN:create(hideAll)
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fadeOut)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        icon:runAction(seq)                
    end
end

--将左边图标按钮折叠
function mainUiBtnBar3:unFoldIcons()
    local iconNum = 0
    local costTime = 0
    if self.tabIcon then
        local iconX = G_VisibleSizeWidth
        local icon = nil
        for i=1,self.iconMaxNum do
            icon = self.tabIcon["icon"..i]
            if icon~=nil then
                costTime = 0.1+iconNum*0.1
                if iconX ~= G_VisibleSizeWidth and i == 4 then--召回付费另起一行
                    self:unFoldOneIcon(icon,i,G_VisibleSizeWidth-10,self.sy - 100,costTime)
                else
                    self:unFoldOneIcon(icon,i,iconX,self.sy,costTime)
                    iconX=iconX-100
                end
                iconNum = iconNum + 1
            end
        end
    end
    if costTime > 0 then
        return costTime + 0.1
    end
    return 0
end

function mainUiBtnBar3:unFoldOneIcon(icon,index,iconX,iconY,moveTime)
    if icon~=nil then
        icon:stopAllActions()
        icon:setPosition(ccp(icon:getPositionX() - mainUI.m_changePosXWhenIconsHide,iconY))--先回到屏幕内
        local function showAll()
            --光圈
            --如果flicker不使用通用的样式，就参照index～=12处理
            local metalSp=tolua.cast(icon:getChildByTag(10101),"CCSprite")
            if metalSp==nil and self.tabFlicker["f"..index] == nil and self.tabFlickerFlag["f"..index] == true and (index~=12 or index~=13) then
                self.tabFlicker["f"..index] = G_addFlicker(icon,2,2)
                self.tabFlickerFlag["f"..index] = nil
            end

            local txtLb = tolua.cast(icon:getChildByTag(1),"CCLabelTTF")
            if txtLb~=nil then
                txtLb:setVisible(true)
            end

            local newsIcon = tolua.cast(icon:getChildByTag(10),"LuaCCScale9Sprite")
            if newsIcon ~= nil then
               newsIcon:setVisible(true)
            end
            if index == 3 then
                local btnItem = tolua.cast(icon:getChildByTag(11),"CCMenuItemSprite")
                if btnItem then
                    local btnLabel = tolua.cast(btnItem:getChildByTag(12),"CCLabelTTF")
                    if btnLabel then
                        btnLabel:setVisible(true)
                    end
                end
            end
        end
        local moveTo=CCMoveTo:create(moveTime,CCPointMake(iconX,iconY))
        local fadeIn = CCFadeIn:create(0.1)
        local callFunc=CCCallFuncN:create(showAll)
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fadeIn)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        icon:runAction(seq)
    end
end

function mainUiBtnBar3:hideAllBtn()
    if self.switchFlag == 0 then
        self.switchFlag = 1
        --收起所有的按钮
        local costTimeMax,iconNums1 = self:foldIcons()
        local costTime,iconNums2 = mainUI:foldLeftAndRightIcons()
        costTimeMax = math.max(costTimeMax,costTime)
        self:showAllBtnSwitch(costTimeMax,iconNums1+iconNums2)
    end
end

function mainUiBtnBar3:showAllBtnSwitch(acTime,acIconNums)
    local oldPosX,oldPosY
    if self.switchBtn then
        oldPosX = self.switchBtn:getPositionX()
        oldPosY = self.switchBtn:getPositionY()
        self.switchBtn:removeFromParentAndCleanup(true)
        self.switchBtn = nil
    end

    local function switchFun()
        if G_checkClickEnable()==false then
            do
               return
            end
        else
          base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.switchFlag == 0 then
            self.switchFlag = 1
            --收起所有的按钮
            local costTimeMax,iconNums1 = self:foldIcons()
            local costTime,iconNums2 = mainUI:foldLeftAndRightIcons()
            costTimeMax = math.max(costTimeMax,costTime)
            self:showAllBtnSwitch(costTimeMax,iconNums1+iconNums2)
        else
            self.switchFlag = 0
            self:showAllBtnSwitch(0)
            --展开所有的按钮
            self:unFoldIcons()
            mainUI:unFoldLeftAndRightIcons()
        end
    end
    if self.switchBtn==nil then
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            self.switchBtn=LuaCCSprite:createWithSpriteFrameName("mainUi_btnUp.png",switchFun)
        else
            self.switchBtn=LuaCCSprite:createWithSpriteFrameName("mainBtnUp.png",switchFun)
            self.switchBtn:setScale(0.8)
        end
        self.switchBtn:setAnchorPoint(ccp(0.5,0.5))
        self.switchBtn:setTouchPriority(self.layerNum)
        self.layer:addChild(self.switchBtn)
    end
    if self.switchFlag == 0 then
        local switchBtnPosY = self.sy
       if self.tabIcon.icon1 or self.tabIcon.icon2 or self.tabIcon.icon3 or self.tabIcon.icon5 or self.tabIcon.icon6 or self.tabIcon.icon7 or self.tabIcon.icon8 or self.tabIcon.icon9 or self.tabIcon.icon10 or self.tabIcon.icon11 or self.tabIcon.icon12 or self.tabIcon.icon13 or self.tabIcon.icon14 or self.tabIcon.icon15 or self.tabIcon.icon16 or self.tabIcon.icon17 or self.tabIcon.icon18 or self.tabIcon.icon19 then
            switchBtnPosY = switchBtnPosY - 75 -25
        end
        if self.tabIcon.icon4 then
            switchBtnPosY = switchBtnPosY - 75
        end
        if oldPosX and oldPosY and acTime then
            self.switchBtn:setPosition(ccp(oldPosX,oldPosY))
            local delayTime = CCDelayTime:create(acTime)
            local moveTo = CCMoveTo:create(0.2,CCPointMake(mainUI.m_activityIconPosX,switchBtnPosY))
            local acArr=CCArray:create()
            if acTime > 0 then
                acArr:addObject(delayTime)
            end
            acArr:addObject(moveTo)
            local seq=CCSequence:create(acArr)
            self.switchBtn:runAction(seq)
        else
            self.switchBtn:setPosition(ccp(mainUI.m_activityIconPosX,switchBtnPosY))
        end
    else
        if oldPosX and oldPosY and acTime then
            self.switchBtn:setPosition(ccp(oldPosX,oldPosY))
            local function setRotation()
                self.switchBtn:setRotation(180)
                if acIconNums and acIconNums > 0 then
                    local iconWidth=36
                    local iconHeight=36
                    local newsNumLabel = GetTTFLabel(acIconNums,20)
                    if newsNumLabel:getContentSize().width+10>iconWidth then
                        iconWidth=newsNumLabel:getContentSize().width+10
                    end
                    local function touchClick()
                    end
                    local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),touchClick)
                    newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
                    newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
                    newsIcon:setPosition(ccp(15,15))
                    newsIcon:setRotation(-180)
                    self.switchBtn:addChild(newsIcon)
                    
                    newsNumLabel:setPosition(getCenterPoint(newsIcon))
                    newsIcon:addChild(newsNumLabel,1)
                    newsNumLabel:setColor(G_ColorWhite)
                end
            end
            local delayTime = CCDelayTime:create(acTime)
            local moveTo = CCMoveTo:create(0.2,CCPointMake(mainUI.m_activityIconPosX,mainUI.m_activityIconPosY))
            local callFunc=CCCallFuncN:create(setRotation)
            local acArr=CCArray:create()
            if acTime > 0 then
                acArr:addObject(delayTime)
            end
            acArr:addObject(moveTo)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            self.switchBtn:runAction(seq)
        else
            self.switchBtn:setRotation(180)
            self.switchBtn:setPosition(ccp(mainUI.m_activityIconPosX,mainUI.m_activityIconPosY))
        end
    end
end

function mainUiBtnBar3:updateSwitchPng()
    if self.switchBtn then
        local pic,scale
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            pic = "mainUi_btnUp.png"
            scale = 1
        else
            pic = "mainBtnUp.png"
            scale = 0.8
        end
        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
        if frame then
            self.switchBtn:setDisplayFrame(frame)
        end
        self.switchBtn:setScale(scale)
    end
end

function mainUiBtnBar3:openBtnSwitch()
    if self.switchFlag == 1 then
        self.switchFlag = 0
        self:showAllBtnSwitch(0)
        --展开所有的按钮
        self:unFoldIcons()
        mainUI:unFoldLeftAndRightIcons()
    end
end

--显示官网（概率公式）按钮
function mainUiBtnBar3:showOfficialWebsiteBtn(sx,sy)
    
end

--召回付费礼包
function mainUiBtnBar3:showZhffBtn(sx,sy)
    
end

function mainUiBtnBar3:checkZhffBtn()
    
end

--首充条件礼包
function mainUiBtnBar3:showSctjgiftBtn(sx,sy)
    
end

function mainUiBtnBar3:checkSctjgiftBtn()
    --时间到了
    local acVo=activityVoApi:getActivityVo("sctjgift")
    if(activityVoApi:isStart(acVo))then
    else
        return
    end

    if((acVo.gift and acVo.gift[acVo.gid].lastTime - (base.serverTime - acVo.ct)<0 and acVo.r~=1) or (acVo.gift and acVo.r==2))then -- 过期且不可领取或已领取则不显示按钮
        acVo.show = 0
    end
end

-- 远洋出征 伟大领袖按钮
function mainUiBtnBar3:showOceanExpeditionBtn(sx,sy)
    
end

-- 火焰岛 入口按钮
function mainUiBtnBar3:showFireLandMainBtn(sx,sy)
    if self.tabIcon.icon10==nil then  
        local function showFireLandMainDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            fireLandVoApi:showFireLandMainDialog(3)
        end

        local fireLandBtn=LuaCCSprite:createWithSpriteFrameName("fireLand_mainIcon.png",showFireLandMainDialog)
        fireLandBtn:setAnchorPoint(ccp(1,0.5))
        fireLandBtn:setTouchPriority(self.layerNum)
        fireLandBtn:setPosition(ccp(sx,sy))
        self.layer:addChild(fireLandBtn,3)

        local signLabel = GetTTFLabelWrap(getlocal("fireLand_title"),16,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        signLabel:setAnchorPoint(ccp(0.5,1))
        signLabel:setPosition(fireLandBtn:getContentSize().width/2,5)
        signLabel:setColor(G_Color_Build_Name)
        signLabel:setTag(1)
        fireLandBtn:addChild(signLabel)

        -- 添加文字阴影
        local text = signLabel:getString()
        local fontSize = signLabel:getFontSize()
        local posX = 0
        local posY = signLabel:getContentSize().height/2

        local acAndNoteLabel1 = GetTTFLabelWrap(text,fontSize,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel1:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel1:setColor(G_Color_Build_Name)
        acAndNoteLabel1:setPosition(ccp(posX,posY))
        signLabel:addChild(acAndNoteLabel1,-1)

        local acAndNoteLabel2 = GetTTFLabelWrap(text,fontSize,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel2:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel2:setColor(G_ColorBlack)
        acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
        signLabel:addChild(acAndNoteLabel2,-1)

        self.tabIcon.icon10 = fireLandBtn
    elseif sx and sy  then
        self.tabIcon.icon10:setPosition(ccp(sx,sy))
    end
end

-- 平台战 入口按钮
function mainUiBtnBar3:showPlatWarMainBtn(sx,sy)
    if self.tabIcon.icon11==nil then  
        local function showMainDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            platWarVoApi:showMainDialog(3)
        end

        local fireLandBtn=LuaCCSprite:createWithSpriteFrameName("platWar_mainIcon.png",showMainDialog)
        fireLandBtn:setAnchorPoint(ccp(1,0.5))
        fireLandBtn:setTouchPriority(self.layerNum)
        fireLandBtn:setPosition(ccp(sx,sy))
        self.layer:addChild(fireLandBtn,3)

        local signLabel = GetTTFLabelWrap(getlocal("platWar_btnName"),16,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        signLabel:setAnchorPoint(ccp(0.5,1))
        signLabel:setPosition(fireLandBtn:getContentSize().width/2,5)
        signLabel:setColor(G_Color_Build_Name)
        signLabel:setTag(1)
        fireLandBtn:addChild(signLabel)

        -- 添加文字阴影
        local text = signLabel:getString()
        local fontSize = signLabel:getFontSize()
        local posX = 0
        local posY = signLabel:getContentSize().height/2

        local acAndNoteLabel1 = GetTTFLabelWrap(text,fontSize,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel1:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel1:setColor(G_Color_Build_Name)
        acAndNoteLabel1:setPosition(ccp(posX,posY))
        signLabel:addChild(acAndNoteLabel1,-1)

        local acAndNoteLabel2 = GetTTFLabelWrap(text,fontSize,CCSizeMake(fireLandBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel2:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel2:setColor(G_ColorBlack)
        acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
        signLabel:addChild(acAndNoteLabel2,-1)

        self.tabIcon.icon11 = fireLandBtn
    elseif sx and sy  then
        self.tabIcon.icon11:setPosition(ccp(sx,sy))
    end
end

--测试用临时页面
function mainUiBtnBar3:showTestBtn(sx,sy)
    sx = sx
    if self.tabIcon.icon12==nil then  

        local function showDwDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/gamemodel/activity/acActiveShopVo"
            require "luascript/script/game/gamemodel/activity/acActiveShopVoApi"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acActiveShopDialog"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acActiveShopTab1"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acActiveShopTab2"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3ExchangeSDialog"
            local td = acActiveShopDialog:new()
            local titleStr = getlocal("activity_qxhd21_title")
            local tabTb = {"1","2"}
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
            sceneGame:addChild(vd,3)
            self.icon12Canreward = false
        end

        local showMainDialog = showDwDialog
        local btnPic = "ac_qxhd21_entericon.png"
        local titleLb = "测试测试测试测试"

        local hAcBtn=LuaCCSprite:createWithSpriteFrameName(btnPic,showMainDialog)
        hAcBtn:setAnchorPoint(ccp(1,0.5))
        hAcBtn:setTouchPriority(self.layerNum)
        hAcBtn:setPosition(ccp(sx,sy))
        hAcBtn:setScale(0.9)
        self.layer:addChild(hAcBtn,3)

        -- G_addSp(hAcBtn, ccp(G_getW(hAcBtn)/2,G_getH(hAcBtn)/2), "ac_frnd21_entericon.png", {anchorCcp=ccp(0.5,0.5)})
        
        self.tabIcon.icon12 = hAcBtn

        local titlePosY = 20

        local signLabel = GetTTFLabelWrap(titleLb,18,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        signLabel:setAnchorPoint(ccp(0.5,1))
        signLabel:setPosition(hAcBtn:getContentSize().width/2,0+titlePosY)
        signLabel:setColor(G_Color_Build_Name)
        signLabel:setTag(1)
        hAcBtn:addChild(signLabel)

        -- 添加文字阴影
        local text = signLabel:getString()
        local fontSize = signLabel:getFontSize()
        local posX = 0
        local posY = signLabel:getContentSize().height/2

        local acAndNoteLabel1 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel1:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel1:setColor(G_Color_Build_Name)
        acAndNoteLabel1:setPosition(ccp(posX,posY))
        signLabel:addChild(acAndNoteLabel1,-1)

        local acAndNoteLabel2 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel2:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel2:setColor(G_ColorBlack)
        acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
        signLabel:addChild(acAndNoteLabel2,-1)
    elseif sx and sy  then
        self.tabIcon.icon12:setPosition(ccp(sx,sy))
    end
end


-- 2021五一活动组入口
function mainUiBtnBar3:showWyhd2021(sx,sy)
    sx = sx
    if self.tabIcon.icon12==nil then  

        local function showWyDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/activityAndNote/wy21AcDialog"
            local td = wy21AcDialog:new()
            local titleStr = getlocal("ac_wy21_title")
            local tabTb = {}
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
            sceneGame:addChild(vd,3)
        end

        local function showDwDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/activityAndNote/dw21AcDialog"
            local td = dw21AcDialog:new()
            local titleStr = getlocal("activity_qxhd21_title")
            local tabTb = {}
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
            sceneGame:addChild(vd,3)
            self.icon12Canreward = td:canReward()
        end

        local showMainDialog = showWyDialog
        local btnPic = "ac_qxhd21_entericon.png"
        local titleLb = getlocal("activity_qxhd21_title")

        local hAcBtn=LuaCCSprite:createWithSpriteFrameName(btnPic,showMainDialog)
        hAcBtn:setAnchorPoint(ccp(1,0.5))
        hAcBtn:setTouchPriority(self.layerNum)
        hAcBtn:setPosition(ccp(sx,sy))
        hAcBtn:setScale(0.9)
        self.layer:addChild(hAcBtn,3)

        -- G_addSp(hAcBtn, ccp(G_getW(hAcBtn)/2,G_getH(hAcBtn)/2), "ac_frnd21_entericon.png", {anchorCcp=ccp(0.5,0.5)})
        
        self.tabIcon.icon12 = hAcBtn

        local titlePosY = 20

        local signLabel = GetTTFLabelWrap(titleLb,18,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        signLabel:setAnchorPoint(ccp(0.5,1))
        signLabel:setPosition(hAcBtn:getContentSize().width/2,0+titlePosY)
        signLabel:setColor(G_Color_Build_Name)
        signLabel:setTag(1)
        hAcBtn:addChild(signLabel)

        -- 添加文字阴影
        local text = signLabel:getString()
        local fontSize = signLabel:getFontSize()
        local posX = 0
        local posY = signLabel:getContentSize().height/2

        local acAndNoteLabel1 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel1:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel1:setColor(G_Color_Build_Name)
        acAndNoteLabel1:setPosition(ccp(posX,posY))
        signLabel:addChild(acAndNoteLabel1,-1)

        local acAndNoteLabel2 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel2:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel2:setColor(G_ColorBlack)
        acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
        signLabel:addChild(acAndNoteLabel2,-1)
    elseif sx and sy  then
        self.tabIcon.icon12:setPosition(ccp(sx,sy))
    end
end

-- 2021番茄组入口
function mainUiBtnBar3:showFqhd2021(sx,sy)
    sx = sx
    if self.tabIcon.icon12==nil then  

        local function showWyDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/activityAndNote/wy21AcDialog"
            local td = wy21AcDialog:new()
            local titleStr = getlocal("ac_wy21_title")
            local tabTb = {}
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
            sceneGame:addChild(vd,3)
        end

        local function showDwDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/activityAndNote/dw21AcDialog"
            local td = dw21AcDialog:new()
            local titleStr = getlocal("activity_fqhd21_title")
            local tabTb = {}
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
            sceneGame:addChild(vd,3)
            self.icon12Canreward = td:canReward()
        end

        local showMainDialog = showDwDialog
        local btnPic = "ac_fqhd21_entericon.png"
        local titleLb = getlocal("activity_fqhd21_title")

        local hAcBtn=LuaCCSprite:createWithSpriteFrameName(btnPic,showMainDialog)
        hAcBtn:setAnchorPoint(ccp(1,0.5))
        hAcBtn:setTouchPriority(self.layerNum)
        hAcBtn:setPosition(ccp(sx,sy - 15))
        self.layer:addChild(hAcBtn,3)

        -- G_addSp(hAcBtn, ccp(G_getW(hAcBtn)/2,G_getH(hAcBtn)/2), "ac_frnd21_entericon.png", {anchorCcp=ccp(0.5,0.5)})
        
        self.tabIcon.icon12 = hAcBtn

        local titlePosY = 15

        local signLabel = GetTTFLabelWrap(titleLb,18,CCSizeMake(hAcBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        signLabel:setAnchorPoint(ccp(0.5,1))
        signLabel:setPosition(hAcBtn:getContentSize().width/2,0)
        signLabel:setColor(G_Color_Build_Name)
        signLabel:setTag(1)
        hAcBtn:addChild(signLabel)

        -- 添加文字阴影
        local text = signLabel:getString()
        local fontSize = signLabel:getFontSize()
        local posX = 0
        local posY = signLabel:getContentSize().height/2

        local acAndNoteLabel1 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel1:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel1:setColor(G_Color_Build_Name)
        acAndNoteLabel1:setPosition(ccp(posX,posY))
        signLabel:addChild(acAndNoteLabel1,-1)

        local acAndNoteLabel2 = GetTTFLabelWrap(text,fontSize,CCSizeMake(hAcBtn:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        acAndNoteLabel2:setAnchorPoint(ccp(0,0.5))
        acAndNoteLabel2:setColor(G_ColorBlack)
        acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
        signLabel:addChild(acAndNoteLabel2,-1)
    elseif sx and sy  then
        self.tabIcon.icon12:setPosition(ccp(sx,sy))
    end
end

-- 宝藏打捞（首冲奖励）
function mainUiBtnBar3:showBzdl(sx,sy)
    
end

-- 月度礼包
function mainUiBtnBar3:showYdlb(sx,sy)
    
end

-- 添加红点提示
function mainUiBtnBar3:showRedPoint(btnId)
    if self.tabIcon then
        local parent = self.tabIcon["icon"..btnId]
        if parent then
            G_addRedPointSp(parent,ccp(parent:getContentSize().width-25,parent:getContentSize().height-25))
        end
    end
end

-- 移除红点提示
function mainUiBtnBar3:removeRedPoint(btnId)
    if self.tabIcon then
        local parent = self.tabIcon["icon"..btnId]
        if parent then
            G_removeRedPointSp(parent)
        end
    end
end



