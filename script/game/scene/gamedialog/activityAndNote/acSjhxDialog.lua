--收集海星主面板(202-4服)
acSjhxDialog=commonDialog:new()

function acSjhxDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = 0
    self.refreshItem = nil--刷新按钮
    self.activationItem = nil--激活按钮
    -- self.buffIcon = nil--已激活Buff图标
    -- self.buffLb = nil--已激活Buff文字
    self.boxTb = nil--buff集合
    self.gemIcon = nil--刷新消耗钻石图标
    self.refreshPrice = nil--刷新消耗钻石价格
    self.activationLb = nil--可激活次数文字
    self.buffEndTs = nil--buff结束时间，tick刷新用
    self.btnX = 160
    self.btnY = 55
    self.playing = nil--是否正在播放动画
    return nc
end

function acSjhxDialog:initTableView()
    local fontSize = G_getLS(20,18)
    local spaceH = 0
    local btnAdd = 50
    if G_isIphone5()==true then
        spaceH = 10
        self.btnY = 70
        btnAdd = 60
    elseif G_isIphoneX() == true then
        spaceH = 15
        self.btnY = 70
        btnAdd = 60
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg=CCSprite:create("public/acSjhx/ac_sjhx_topBg.jpg")
    local contentBg = CCSprite:create("public/acSjhx/ac_sjhx_contentBg.png")
    local bottomBg = CCSprite:create("public/acSjhx/ac_sjhx_bottomBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5,0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5,self.btnY+btnAdd+btnAdd-30))--30按钮高度的一半
    self.bgLayer:addChild(bottomBg)

    --活动时间
    local timeBg =LuaCCScale9Sprite:createWithSpriteFrameName("common_infoBg1.png",CCRect(46, 39, 1, 1),function()end)
    timeBg:setAnchorPoint(ccp(0.5,1))
    timeBg:setContentSize(CCSizeMake(topBg:getContentSize().width,timeBg:getContentSize().height))
    timeBg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-85-spaceH))
    self.bgLayer:addChild(timeBg)

    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel").." "..acSjhxVoApi:getTimeStr(), fontSize)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(timeBg:getContentSize().width*0.5,timeBg:getContentSize().height*0.5))
    timeBg:addChild(timeLabel)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {" ",getlocal("ac_sjhx_info3")," ",getlocal("ac_sjhx_info2",{acSjhxVoApi:getActivateLimit()}), " ",getlocal("ac_sjhx_info1"), " "}   
        local tabColor = {}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(timeBg:getContentSize().width - 45, timeLabel:getPositionY()))
    timeBg:addChild(menuDesc)

    topBg:setAnchorPoint(ccp(0.5,0))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,timeBg:getPositionY() - timeBg:getContentSize().height - spaceH - topBg:getContentSize().height))
    self.bgLayer:addChild(topBg)

    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5,topBg:getPositionY() - spaceH))
    self.bgLayer:addChild(contentBg)

    -- self.buffIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_icon.png")
    -- self.buffIcon:setAnchorPoint(ccp(0.5,0.5))
    -- self.buffIcon:setScale(0.5)
    -- self.bgLayer:addChild(self.buffIcon)
    -- self.buffIcon:setVisible(false)
    -- -- buff文本
    -- self.buffLb=GetTTFLabelWrap(getlocal("email_zanwu"),fontSize,CCSizeMake(G_VisibleSizeWidth-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    -- self.buffLb:setAnchorPoint(ccp(0,0))
    -- self.buffLb:setPosition(ccp(0,topBg:getPositionY() + 15))--这里x不要求，确定y值，下面update刷新时要用
    -- self.bgLayer:addChild(self.buffLb)
    -- self.buffLb:setColor(ccc3(7,41,80))

    --内容
    local function buffHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSjhxBuffSDialog"
        local buffS=acSjhxBuffSDialog:new()
        buffS:init(self.layerNum+1)
    end   
    local buffItem=GetButtonItem("ac_sjhx_btn.png","ac_sjhx_btn.png","ac_sjhx_btn.png",buffHandler)
    local buffMenu=CCMenu:createWithItem(buffItem)
    buffMenu:setPosition(ccp(contentBg:getContentSize().width - buffItem:getContentSize().width * 0.5 - 20,contentBg:getContentSize().height - buffItem:getContentSize().height * 0.5 - 20))
    buffMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    contentBg:addChild(buffMenu)
    
    self.boxTb = {}
    local boxPosXTb = {108,304,498}
    for i=1,3 do
        local boxSp = CCSprite:createWithSpriteFrameName("ac_sjhx_box1.png")
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        boxSp:setPosition(ccp(boxPosXTb[i],248))
        contentBg:addChild(boxSp)

        local lbBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jjzz_lb_bkg.png",CCRect(60, 15, 1, 1),function ()end)
        lbBkg:setContentSize(CCSizeMake(boxSp:getContentSize().width+10,lbBkg:getContentSize().height))
        lbBkg:setAnchorPoint(ccp(0.5,1))
        lbBkg:setPosition(boxSp:getPositionX(),boxSp:getPositionY() - boxSp:getContentSize().height * 0.5 - 10)
        contentBg:addChild(lbBkg)

        local lb=GetTTFLabelWrap(getlocal("email_zanwu"),fontSize,CCSizeMake(boxSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0.5,0.5))
        lb:setPosition(lbBkg:getContentSize().width*0.5,lbBkg:getContentSize().height*0.5)
        lbBkg:addChild(lb)

        self.boxTb[i] = {boxSp,lbBkg,lb}
    end

    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth*0.5,contentBg:getPositionY() - contentBg:getContentSize().height +  22),1101,102,"","common_bar2.png","common_bar1.png",103)

    -- 正在激活
    self.effectLb=GetTTFLabelWrap(getlocal("ac_sjhx_effect"),fontSize,CCSizeMake(G_VisibleSizeWidth-160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.effectLb:setAnchorPoint(ccp(0.5,0))
    self.effectLb:setPosition(ccp(G_VisibleSizeWidth*0.5,contentBg:getPositionY() - contentBg:getContentSize().height +  50))
    self.bgLayer:addChild(self.effectLb)
    self.effectLb:setVisible(false)

    local function refreshBack()
        self.playing = true
        for pos=1,3 do
            self:playCjAc(self.boxTb[pos][1],2+pos,pos,1)
            local lbBkg = self.boxTb[pos][2]
            local lb = self.boxTb[pos][3]
            lb:setString("------")
            lbBkg:setContentSize(CCSizeMake(lbBkg:getContentSize().width,math.max(30,lb:getContentSize().height+20)))--30 lbBkg图片高度，lbBkg:getContentSize().height会变大
            lb:setPosition(lbBkg:getContentSize().width*0.5,lbBkg:getContentSize().height*0.5)
        end
        local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
        local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
        timerLabel:setString("------")
    end
    local function refreshHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.initFlag == 1 then
            if self.playing == nil then
                local gemsCost  = acSjhxVoApi:getRefreshCost()
                if gemsCost > 0 then
                    local function sureClick()
                        acSjhxVoApi:refreshBuff(refreshBack,self.layerNum+1)
                    end
                    local tsD=smallDialog:new()
                    tsD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureClick,getlocal("dialog_title_prompt"),getlocal("ac_sjhx_refresh_tip",{gemsCost}),nil,self.layerNum+1)
                else
                    acSjhxVoApi:refreshBuff(refreshBack,self.layerNum+1)
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_requestLater"),30)
            end
        end
    end
    self.refreshItem = GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",refreshHandler,nil,getlocal("ac_sjhx_refresh"),G_getLS(24,20))
    self.refreshItem:setEnabled(false)
    local refreshBtn = CCMenu:createWithItem(self.refreshItem)
    refreshBtn:setPosition(ccp(self.btnX,self.btnY))
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(refreshBtn)

    self.gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.gemIcon:setAnchorPoint(ccp(0,0.5))
    self.gemIcon:setPosition(self.btnX,self.btnY+btnAdd)
    self.bgLayer:addChild(self.gemIcon)

    self.refreshPrice=GetTTFLabel("",fontSize)
    self.refreshPrice:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(self.refreshPrice)

    local function activationBack()
        self.playing = true
        for pos=1,3 do
            self:playBkAc(self.boxTb[pos][1],pos,2)
        end
    end
    local function activationHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.initFlag == 1 then
            if self.playing == nil then
                local function sureClick()
                    acSjhxVoApi:activitionBuff(activationBack)
                end
                local tsD=smallDialog:new()
                tsD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureClick,getlocal("dialog_title_prompt"),getlocal("ac_sjhx_activation_tip"),nil,self.layerNum+1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_requestLater"),30)
            end
        end
    end
    self.activationItem=GetButtonItem("common_bb_btn.png","common_bb_btnDown.png","common_bb_btnDown.png",activationHandler,nil,getlocal("ac_sjhx_activation"),G_getLS(24,20))
    self.activationItem:setEnabled(false)
    local activationMenu=CCMenu:createWithItem(self.activationItem)
    activationMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    activationMenu:setPosition(ccp(G_VisibleSizeWidth - self.btnX, self.btnY))
    self.bgLayer:addChild(activationMenu)

    self.activationLb = GetTTFLabelWrap("",fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.activationLb:setAnchorPoint(ccp(0.5,0.5))
    self.activationLb:setPosition(ccp(G_VisibleSizeWidth - self.btnX,self.btnY + btnAdd))
    self.bgLayer:addChild(self.activationLb)

    local function callback()
        self:update()
        -- self.buffIcon:setVisible(true)
        self.initFlag = 1
    end
    acSjhxVoApi:getAcData(callback)
end

function acSjhxDialog:updateBoxSpByIndex(posIndex)
    local buffCfg = acSjhxVoApi:getCurBuffCfg()
    local boxSp = self.boxTb[posIndex][1]
    local lbBkg = self.boxTb[posIndex][2]
    local lb = self.boxTb[posIndex][3]
    local buffIcon = tolua.cast(boxSp:getChildByTag(1),"CCSprite")
    local xhSp = tolua.cast(boxSp:getChildByTag(2),"CCSprite")
    if buffIcon then
        buffIcon:removeFromParentAndCleanup(true)
        buffIcon = nil
    end
    if xhSp then
        xhSp:removeFromParentAndCleanup(true)
        xhSp = nil
    end
    if buffCfg then
        local pic
        if posIndex == 1 then
            lb:setString(getlocal("ac_sjhx_scope_"..buffCfg.scope))
            pic = "ac_sjhx_scope_"..buffCfg.scope..".png"
        elseif posIndex == 2 then
            lb:setString(getlocal("ac_sjhx_way_"..buffCfg.way))
            pic = "ac_sjhx_way_"..buffCfg.way..".png"
        else
            lb:setString(getlocal("ac_sjhx_valueType_"..buffCfg.valueType))
            pic = "ac_sjhx_box3.png"
        end
        buffIcon = CCSprite:createWithSpriteFrameName(pic)
        buffIcon:setAnchorPoint(ccp(0.5,0.5))
        buffIcon:setPosition(getCenterPoint(boxSp))
        boxSp:addChild(buffIcon,1)
        buffIcon:setTag(1)

        if posIndex == 3 then
            local totalW
            local percentIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_percent.png")
            percentIcon:setAnchorPoint(ccp(0,0.5))
            buffIcon:addChild(percentIcon)

            totalW = percentIcon:getContentSize().width
            local rate = G_getHxBuffRateByIndex(buffCfg.index)
            local shi = math.floor(rate/10)
            local ge = math.floor(rate%10)
            local geIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..ge..".png")
            geIcon:setAnchorPoint(ccp(0,0.5))
            buffIcon:addChild(geIcon)
            totalW = totalW + geIcon:getContentSize().width - 20
            local shiIcon
            if shi > 0 then
                shiIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..shi..".png")
                shiIcon:setAnchorPoint(ccp(0,0.5))
                buffIcon:addChild(shiIcon)
                totalW = totalW + shiIcon:getContentSize().width - 15
            end
            local posX,posY = buffIcon:getContentSize().width * 0.5 - totalW * 0.5,buffIcon:getContentSize().height * 0.5
            if shiIcon then
                shiIcon:setPosition(ccp(posX,posY))
                posX = posX + shiIcon:getContentSize().width - 15
            end
            geIcon:setPosition(ccp(posX,posY))
            posX = posX + geIcon:getContentSize().width - 20
            percentIcon:setPosition(ccp(posX,posY))
        end
    else
        lb:setString(getlocal("email_zanwu"))
    end
    lbBkg:setContentSize(CCSizeMake(lbBkg:getContentSize().width,math.max(30,lb:getContentSize().height+20)))--30 lbBkg图片高度，lbBkg:getContentSize().height会变大
    lb:setPosition(lbBkg:getContentSize().width*0.5,lbBkg:getContentSize().height*0.5)
end

function acSjhxDialog:update()
    --动画执行过程中不能刷新，否则打乱动画
    if self.playing == true then
        do return end
    end
    for i=1,3 do
        self:updateBoxSpByIndex(i)
    end
    --刷新已激活Buff显示
    -- local curBuffName
    local lastTs--buff剩余时间
    local showTs
    if base.sqhxBuff and base.sqhxBuff[2] and base.serverTime<base.sqhxBuff[2] then
        self.buffEndTs = base.sqhxBuff[2]
        lastTs = base.sqhxBuff[2] - base.serverTime
        showTs = lastTs
        -- curBuffName = G_getHxBuffName(base.sqhxBuff[1])
        for i=1,3 do
            self:playBkAcRepeatForever(self.boxTb[i][1],i)
        end
    else
        self.buffEndTs = nil
        lastTs = 0
        if acSjhxVoApi:getCurBuffCfg() then
            showTs = acSjhxVoApi:getDuration()
        else
            showTs = 0
        end
        -- curBuffName = getlocal("email_zanwu")
    end
    -- self.buffLb:setString(curBuffName)
    -- local buffLb2 = GetTTFLabel(curBuffName,G_getLS(20,18))
    -- local totalW = math.min(self.buffLb:getContentSize().width,buffLb2:getContentSize().width)+50
    -- self.buffLb:setPositionX(G_VisibleSizeWidth*0.5-totalW*0.5+50)
    -- self.buffIcon:setPosition(ccp(self.buffLb:getPositionX() - 25,self.buffLb:getPositionY() + self.buffLb:getContentSize().height * 0.5))
    self.effectLb:setVisible(lastTs > 0)
    --刷新buff时间进度
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    timerLabel:setString(GetTimeForItemStrState(showTs))
    timerSprite:setPercentage((lastTs/acSjhxVoApi:getDuration())*100)

    --刷新刷新和激活按钮相关
    local refreshCost,activationNum = acSjhxVoApi:getRefreshCost(),acSjhxVoApi:getCanActivitionNum()
    if refreshCost > 0 then
        self.refreshPrice:setString(refreshCost)
        local totalW = self.gemIcon:getContentSize().width + 10 + self.refreshPrice:getContentSize().width
        self.gemIcon:setPositionX(self.btnX - totalW*0.5)
        self.gemIcon:setVisible(true)
        self.refreshPrice:setPosition(self.gemIcon:getPositionX()+self.gemIcon:getContentSize().width+10,self.gemIcon:getPositionY())
        if(playerVoApi:getGems()<refreshCost)then
            self.refreshPrice:setColor(G_ColorRed)
        else
            self.refreshPrice:setColor(G_ColorWhite)
        end
    else
        self.refreshPrice:setString(getlocal("daily_lotto_tip_2"))
        self.gemIcon:setVisible(false)
        self.refreshPrice:setPosition(self.btnX - self.refreshPrice:getContentSize().width * 0.5,self.gemIcon:getPositionY())
        self.refreshPrice:setColor(G_ownedColor)
    end
    self.refreshItem:setEnabled(acSjhxVoApi:checkIfCanRefresh())

    self.activationLb:setString(getlocal("ac_sjhx_activation_num",{activationNum}))
    if activationNum > 0 then
        self.activationLb:setColor(G_ColorWhite)
    else
        self.activationLb:setColor(G_ColorRed)
    end
    local can,flag = acSjhxVoApi:checkIfCanActivition()
    self.activationItem:setEnabled(can)
end

function acSjhxDialog:tick()
    if self.initFlag == 1 and self.playing == nil then
        local vo=acSjhxVoApi:getAcVo()
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            self:close()
        else
            if acSjhxVoApi:checkIfNeedRefreshAcData() == true then
                acSjhxVoApi:setRefreshTs()
                self:update()
            elseif self.buffEndTs and self.buffEndTs > 0 then
                if base.serverTime < self.buffEndTs then
                    local lastTs = self.buffEndTs - base.serverTime
                    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
                    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
                    timerLabel:setString(GetTimeForItemStrState(lastTs))
                    timerSprite:setPercentage((lastTs/vo.acCfg.duration)*100)
                else
                    --激活buff时间到期，刷新ui
                    self.buffEndTs = nil
                    self:update()
                end
            end
        end
    end
end

--maxTime抽奖持续时长 dotype 1 刷新 2 激活
function acSjhxDialog:playCjAc(boxSp,maxTime,posIndex,dotype)
    local buffIcon = tolua.cast(boxSp:getChildByTag(1),"CCSprite")
    if buffIcon then
        buffIcon:removeFromParentAndCleanup(true)
        buffIcon = nil
    end

    local cjSp = CCSprite:createWithSpriteFrameName("ac_sjhx_cj_1.png")
    cjSp:setAnchorPoint(ccp(0.5,0.5))
    cjSp:setPosition(getCenterPoint(boxSp))
    boxSp:addChild(cjSp)

    local acArr=CCArray:create()    
    for kk=1,4 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_sjhx_cj_"..kk..".png")
        acArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(acArr)
    animation:setDelayPerUnit(0.07)
    local animate = CCAnimate:create(animation)
    local function playNext()
        if self and self.playing == true then
            cjSp:stopAllActions()
            cjSp:removeFromParentAndCleanup(true)
            cjSp = nil
            self:playBkAc(boxSp,posIndex,dotype)
        end
    end
    local acArr2 = CCArray:create()
    if posIndex > 1 then
        acArr2:addObject(CCDelayTime:create((posIndex-1)*0.07))
    end
    acArr2:addObject(CCRepeat:create(animate,maxTime))
    acArr2:addObject(CCCallFuncN:create(playNext))
    cjSp:runAction(CCSequence:create(acArr2))
end

function acSjhxDialog:playBkAc(boxSp,posIndex,dotype)
    local buffCfg = acSjhxVoApi:getCurBuffCfg()
    if buffCfg then
        local pic
        if posIndex == 1 then
            pic = "ac_sjhx_scope_"..buffCfg.scope..".png"
        elseif posIndex == 2 then
            pic = "ac_sjhx_way_"..buffCfg.way..".png"
        else
            pic = "ac_sjhx_box3.png"
        end

        local xhSp = CCSprite:createWithSpriteFrameName("ac_sjhx_xh_1.png")
        xhSp:setAnchorPoint(ccp(0.5,0.5))
        xhSp:setPosition(getCenterPoint(boxSp))
        boxSp:addChild(xhSp)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        xhSp:setBlendFunc(blendFunc)

        local acArr=CCArray:create()    
        for kk=1,10 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_sjhx_xh_"..kk..".png")
            acArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(acArr)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        xhSp:runAction(animate)

        local buffIcon = tolua.cast(boxSp:getChildByTag(1),"CCSprite")
        if buffIcon == nil then
            buffIcon = CCSprite:createWithSpriteFrameName(pic)
            buffIcon:setAnchorPoint(ccp(0.5,0.5))
            buffIcon:setPosition(getCenterPoint(boxSp))
            boxSp:addChild(buffIcon)
            if posIndex == 3 then
                local totalW
                local percentIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_percent.png")
                percentIcon:setAnchorPoint(ccp(0,0.5))
                buffIcon:addChild(percentIcon)

                totalW = percentIcon:getContentSize().width
                local rate = G_getHxBuffRateByIndex(buffCfg.index)
                local shi = math.floor(rate/10)
                local ge = math.floor(rate%10)
                local geIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..ge..".png")
                geIcon:setAnchorPoint(ccp(0,0.5))
                buffIcon:addChild(geIcon)
                totalW = totalW + geIcon:getContentSize().width - 20
                local shiIcon
                if shi > 0 then
                    shiIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..shi..".png")
                    shiIcon:setAnchorPoint(ccp(0,0.5))
                    buffIcon:addChild(shiIcon)
                    totalW = totalW + shiIcon:getContentSize().width - 15
                end
                local posX,posY = buffIcon:getContentSize().width * 0.5 - totalW * 0.5,buffIcon:getContentSize().height * 0.5
                if shiIcon then
                    shiIcon:setPosition(ccp(posX,posY))
                    posX = posX + shiIcon:getContentSize().width - 15
                end
                geIcon:setPosition(ccp(posX,posY))
                posX = posX + geIcon:getContentSize().width - 20
                percentIcon:setPosition(ccp(posX,posY))
            end
        end
        buffIcon:setOpacity(0)
        buffIcon:runAction(CCFadeTo:create(0.14, 255))

        local addSp = CCSprite:createWithSpriteFrameName(pic)
        addSp:setAnchorPoint(ccp(0.5,0.5))
        addSp:setPosition(getCenterPoint(buffIcon))
        buffIcon:addChild(addSp)

        if posIndex == 3 then
            local totalW
            local percentIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_percent.png")
            percentIcon:setAnchorPoint(ccp(0,0.5))
            addSp:addChild(percentIcon)

            totalW = percentIcon:getContentSize().width
            local rate = G_getHxBuffRateByIndex(buffCfg.index)
            local shi = math.floor(rate/10)
            local ge = math.floor(rate%10)
            local geIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..ge..".png")
            geIcon:setAnchorPoint(ccp(0,0.5))
            addSp:addChild(geIcon)
            totalW = totalW + geIcon:getContentSize().width - 20
            local shiIcon
            if shi > 0 then
                shiIcon = CCSprite:createWithSpriteFrameName("ac_sjhx_number_"..shi..".png")
                shiIcon:setAnchorPoint(ccp(0,0.5))
                addSp:addChild(shiIcon)
                totalW = totalW + shiIcon:getContentSize().width - 15
            end
            local posX,posY = addSp:getContentSize().width * 0.5 - totalW * 0.5,addSp:getContentSize().height * 0.5
            if shiIcon then
                shiIcon:setPosition(ccp(posX,posY))
                posX = posX + shiIcon:getContentSize().width - 15
            end
            geIcon:setPosition(ccp(posX,posY))
            posX = posX + geIcon:getContentSize().width - 20
            percentIcon:setPosition(ccp(posX,posY))
        end
        if addSp.setCascadeColorEnabled then
            addSp:setCascadeColorEnabled(true)
        end
        addSp:setBlendFunc(blendFunc)
        addSp:setOpacity(0)
        local acArr=CCArray:create()
        acArr:addObject(CCSequence:createWithTwoActions(CCFadeTo:create(0.13, 255),CCFadeTo:create(0.27, 0)))
        acArr:addObject(CCSequence:createWithTwoActions(CCScaleTo:create(0.13,1.07),CCScaleTo:create(0.27,1.2)))
        addSp:runAction(CCSpawn:create(acArr))


        local bkSp = CCSprite:createWithSpriteFrameName("ac_sjhx_bk_1.png")
        bkSp:setAnchorPoint(ccp(0.5,0.5))
        bkSp:setPosition(getCenterPoint(boxSp))
        boxSp:addChild(bkSp)
        bkSp:setBlendFunc(blendFunc)

        local acArr=CCArray:create()    
        for kk=1,10 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_sjhx_bk_"..kk..".png")
            acArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(acArr)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        local function endFun()
            if self and self.playing == true then
                xhSp:removeFromParentAndCleanup(true)
                xhSp = nil
                bkSp:removeFromParentAndCleanup(true)
                bkSp = nil
                addSp:removeFromParentAndCleanup(true)
                addSp = nil
                buffIcon:removeFromParentAndCleanup(true)
                buffIcon = nil
                -- print("~~~~~~~~~~posIndex: ", posIndex)
                if posIndex == 3 then
                    self.playing = nil
                    if dotype == 1 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sjhx_refresh_success"),30)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sjhx_activation_success"),30)
                    end
                    self:update()
                else
                    self:updateBoxSpByIndex(posIndex)
                end
            end
        end
        bkSp:runAction(CCSequence:createWithTwoActions(animate,CCCallFuncN:create(endFun)))
    end
end


function acSjhxDialog:playBkAcRepeatForever(boxSp)
    local xhSp = CCSprite:createWithSpriteFrameName("ac_sjhx_xh_1.png")
    xhSp:setAnchorPoint(ccp(0.5,0.5))
    xhSp:setPosition(getCenterPoint(boxSp))
    boxSp:addChild(xhSp,2)
    xhSp:setTag(2)
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    xhSp:setBlendFunc(blendFunc)
    local acArr=CCArray:create()    
    for kk=1,10 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_sjhx_xh_"..kk..".png")
        acArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(acArr)
    animation:setDelayPerUnit(0.07)
    xhSp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
end

function acSjhxDialog:close(hasAnim)
    if self.playing == nil then
        self:close2(hasAnim)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sjhx_close_fail"),30)
    end
end

function acSjhxDialog:dispose()
    self.initFlag = nil
    self.refreshItem = nil
    self.activationItem = nil
    -- self.buffIcon = nil
    -- self.buffLb = nil
    self.boxTb = nil
    self.gemIcon = nil
    self.refreshPrice = nil
    self.activationLb = nil
    self.buffEndTs = nil--buff结束时间，tick刷新用
    self.btnX = nil
    self.btnY = nil
    self.playing = nil
    self = nil
end
