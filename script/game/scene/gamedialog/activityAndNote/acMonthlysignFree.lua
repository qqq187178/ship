acMonthlysignFree={
   rewardBtnState = nil,
}

function acMonthlysignFree:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.addJpgTb= nil
    return nc;

end

function acMonthlysignFree:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    local version = acMonthlysignVoApi:getVersion()
    local theBg,theGirl,theBg2
    self.addJpgTb = {}
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if version == nil or version == 1 or version == 2  then
        if G_isArab() == true then
            local function cellClick(hd,fn,idx)
            end
            theBg = LuaCCScale9Sprite:create("ar/monthlysignFreeBg_ar.jpg",CCRect(0, 0, 598, 780),CCRect(525, 775, 1, 1),cellClick)
            theBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-160-28))
            table.insert(self.addJpgTb,"ar/monthlysignFreeBg_ar.jpg")
        else
            theBg = CCSprite:create("boatImage/mainUi/activity/monthlysignFreeBg.jpg")
            theBg:setScaleY((self.bgLayer:getContentSize().height-160-28)/theBg:getContentSize().height)
            theGirl = CCSprite:createWithSpriteFrameName("monthlysignFreeGirl.png")
            table.insert(self.addJpgTb,"boatImage/mainUi/activity/monthlysignFreeBg.jpg")
        end
    else
        theBg = CCSprite:create("boatImage/mainUi/activity/activeBgBig.jpg")
        theBg:setScaleY((self.bgLayer:getContentSize().height-160-28)/theBg:getContentSize().height)
        table.insert(self.addJpgTb,"boatImage/mainUi/activity/activeBgBig.jpg")
        theBg2=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65,25,1,1),function () do return end end)
        theBg2:setContentSize(CCSizeMake(588,185))
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if theBg then
        theBg:setAnchorPoint(ccp(0.5,1))
        theBg:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160)
        self.bgLayer:addChild(theBg)
    end

    if theGirl then
        theGirl:setAnchorPoint(ccp(0,1))
        theGirl:setPosition(20,self.bgLayer:getContentSize().height-160)
        self.bgLayer:addChild(theGirl)
    end

    if theBg2 then
        local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),28)
        timeTime:setAnchorPoint(ccp(0.5,1))
        timeTime:setColor(G_ColorYellowPro)
        timeTime:setPosition(ccp(theBg2:getContentSize().width/2,theBg2:getContentSize().height-10))
        theBg2:addChild(timeTime)

        local timeLb=GetTTFLabel(acMonthlysignVoApi:getTimeStr(),25)
        timeLb:setAnchorPoint(ccp(0.5,1))
        timeLb:setPosition(ccp(theBg2:getContentSize().width/2,timeTime:getPositionY() - timeTime:getContentSize().height-10))
        theBg2:addChild(timeLb)
        
        local descTv,descLb=G_LabelTableView(CCSize(theBg2:getContentSize().width-20,timeLb:getPositionY() - timeLb:getContentSize().height-20),getlocal("activity_monthlysign_desc_free_2"),25,kCCTextAlignmentCenter)
        descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        descTv:setAnchorPoint(ccp(0,0))
        descTv:setPosition(ccp(10,10))
        descTv:setMaxDisToBottomOrTop(50)

        theBg2:addChild(descTv)
        theBg2:setAnchorPoint(ccp(0.5,1))
        theBg2:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160)
        self.bgLayer:addChild(theBg2)
    end

    local function lableClick( ... )
        
    end
    local signBg =LuaCCScale9Sprite:createWithSpriteFrameName("monthlysignFreeRewardBg.png",CCRect(25, 25, 1, 1),lableClick)--对话背景
    signBg:ignoreAnchorPointForPosition(false)
    signBg:setAnchorPoint(ccp(0.5,1))
    signBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50,self.bgLayer:getContentSize().height-400 + 10))
    signBg:setPosition(self.bgLayer:getContentSize().width/2,48+self.bgLayer:getContentSize().height-400+10-5)
    signBg:setOpacity(200)
    self.bgLayer:addChild(signBg)

    self:initTableView()

    local function forbidClick()
    end
    local capInSet1 = CCRect(20, 20, 10, 10);
    local topForbidHeight = self.bgLayer:getContentSize().height*0.2
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
    self.topforbidSp:setAnchorPoint(ccp(0.5,1))
    self.topforbidSp:setContentSize(CCSize(self.bgLayer:getContentSize().width,358))
    self.topforbidSp:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height)
    self.bgLayer:addChild(self.topforbidSp)
    self.topforbidSp:setVisible(false)

    if self.tv then
        local freeCfg = acMonthlysignVoApi:getFreeCfg()
        if freeCfg then
            local maxLen = math.ceil(SizeOfTable(freeCfg)/4)
            local todayCfgIndex = acMonthlysignVoApi:getCurrentFreeCfg()
            if todayCfgIndex then
                local itemH = (G_VisibleSizeWidth - 100)/4
                local posIndex = math.ceil(todayCfgIndex/4)
                local hang = -itemH * (maxLen - posIndex)+(self.bgLayer:getContentSize().height-430) - (itemH+10) --(maxLen - todayCfgIndex + 1)--maxLen - todayCfgIndex + 1 -- tv 自动跑到当天所在行
                if hang > 0 then
                    if maxLen * itemH < self.bgLayer:getContentSize().height-430 then
                        hang = -itemH * maxLen + self.bgLayer:getContentSize().height-430
                    else
                        hang = 0
                    end
                end
                -- local hang = -((G_VisibleSizeWidth - 140)/4) * (maxLen - todayCfgIndex)-- tv 自动跑到当天所在行
                local recordPoint = self.tv:getRecordPoint()
                recordPoint.y = hang
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
    return self.bgLayer
end

function acMonthlysignFree:initTableView()
    local version = acMonthlysignVoApi:getVersion()

	local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={};
        local tabColor ={};
        local td=smallDialog:new()
        if version == nil or version == 1 or version == 2 then
            tabStr = {"\n",getlocal("activity_speedupdisc_freeDesc4"),"\n",getlocal("activity_speedupdisc_freeDesc3"),"\n",getlocal("activity_speedupdisc_freeDesc2"),"\n",getlocal("activity_speedupdisc_freeDesc1"),"\n"}
        else
            tabStr = {"\n",getlocal("activity_speedupdisc_freeDesc4_2"),"\n",getlocal("activity_speedupdisc_freeDesc3_2"),"\n",getlocal("activity_speedupdisc_freeDesc2_2"),"\n",getlocal("activity_speedupdisc_freeDesc1_2"),"\n"}
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    infoItem:setAnchorPoint(ccp(1,0.5))
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setAnchorPoint(ccp(1,0.5))
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-20,self.bgLayer:getContentSize().height-190))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn,3)
    
    if G_isArab() ~= true then
        if version == nil or version == 1 or version == 2  then
            local addx = 30--不同语言根据图片的长短x坐标往左移动
            local titlePic1 = CCSprite:createWithSpriteFrameName("monthlysignFreeTitle1.png")
            self.bgLayer:addChild(titlePic1)
            titlePic1:setAnchorPoint(ccp(1,0.5))
            titlePic1:setPosition(self.bgLayer:getContentSize().width-addx, self.bgLayer:getContentSize().height - 240)

            local titlePic2 = CCSprite:createWithSpriteFrameName("monthlysignFreeTitle2.png")
            self.bgLayer:addChild(titlePic2)
            titlePic2:setAnchorPoint(ccp(1,0.5))
            titlePic2:setPosition(self.bgLayer:getContentSize().width-addx, self.bgLayer:getContentSize().height - 310)
        end
    end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-400),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(20,48))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(100)
end

function acMonthlysignFree:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local freeCfg = acMonthlysignVoApi:getFreeCfg()
        if freeCfg then
            return math.ceil(SizeOfTable(freeCfg)/4)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth - 40,(G_VisibleSizeWidth - 80)/4)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        

        local cfgIndex,cfg
        local MAX = 4
        local freeCfg = acMonthlysignVoApi:getFreeCfg()
        if freeCfg then
            if idx+1 ==  math.ceil(SizeOfTable(freeCfg)/4) then
               MAX = SizeOfTable(freeCfg) - idx * 4
            end
        end

        local iconW = (G_VisibleSizeWidth - 70)/4
        local cellH = iconW
        local startX = 15-- 80/2 - 20
        local iconSize = 100--iconW - 10
        for i=1,MAX do
            cfgIndex = idx * 4 + i
            --此条活动配置
            cfg = acMonthlysignVoApi:getFreeCfgByIndex(cfgIndex)
            local day  -- 某天
            local month -- 某月
            local vipDouble = -1 -- 双倍领奖所需要的最小vip等级
            if cfg then
                if cfg.d then
                  day = cfg.d
                end
                if cfg.m then
                  month = cfg.m
                end

                if cfg.vip then
                    vipDouble = cfg.vip
                end
            end

            if cfg and cfg.r then
                local reward = FormatItem(cfg.r)
                local function clickIcon(cfgIndex2)
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        PlayEffect(audioCfg.mouseClick)
                        return self:getReward(cfgIndex2)
                    end
                    return false
                end
                local showItem
                for k,v in pairs(reward) do
                    if v then
                        showItem = v
                    end
                end
                local iconBg = CCSprite:createWithSpriteFrameName("monthlysignFreeIconBg.png")
                iconBg:setAnchorPoint(ccp(0.5,0.5))
                iconBg:setPosition(startX+(i-1)*iconW+iconW/2,cellH-iconBg:getContentSize().height/2)
                cell:addChild(iconBg)
                local icon =  G_getItemIcon(showItem,iconSize,true,self.layerNum,clickIcon,self.tv,nil,nil,cfgIndex)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(getCenterPoint(iconBg))
                iconBg:addChild(icon)
                
                local numBg = CCSprite:createWithSpriteFrameName("monthlysignFreeNumBg.png")
                numBg:setAnchorPoint(ccp(1,0))
                numBg:setPosition(icon:getPositionX()+iconSize/2 - 4,icon:getPositionY()-iconSize/2 +3)
                iconBg:addChild(numBg)

                local numLb = GetTTFLabel("x"..showItem.num,30)
                numLb:setAnchorPoint(ccp(1,0.5))
                numLb:setPosition(numBg:getContentSize().width-5,numBg:getContentSize().height/2)
                numBg:addChild(numLb)
                numLb:setColor(G_ColorYellowPro)
                local vipIcon,doubleLb
                if vipDouble ~= -1 then
                    vipIcon = CCSprite:createWithSpriteFrameName("monthlysignFreeVip.png")
                    vipIcon:setAnchorPoint(ccp(0,1))
                    vipIcon:setPosition(0,iconBg:getContentSize().height)
                    iconBg:addChild(vipIcon)
                    
                    doubleLb=GetTTFLabel(getlocal("activity_monthlysign_free_double",{vipDouble}),18)
                    doubleLb:setAnchorPoint(ccp(0.5,0.5))
                    doubleLb:setRotation(-45)
                    doubleLb:setPosition(vipIcon:getContentSize().width/2 - 12,vipIcon:getContentSize().height/2 + 11)
                    vipIcon:addChild(doubleLb)
                end

                local freeState
                if month and day then
                    freeState = acMonthlysignVoApi:getFreeRewardState(cfgIndex,month,day)
                else
                    freeState = acMonthlysignVoApi:getFreeRewardState(cfgIndex)
                end
                if freeState == acMonthlysignVoApi.freeStateHadReward then -- 已领取
                    local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                    mask:setContentSize(CCSizeMake(iconBg:getContentSize().width,iconBg:getContentSize().height))
                    mask:setOpacity(130)
                    mask:setPosition(getCenterPoint(iconBg))
                    iconBg:addChild(mask,2)

                    local rightIcon=CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png")
                    rightIcon:setAnchorPoint(ccp(0.5,0.5))
                    rightIcon:setPosition(getCenterPoint(iconBg))
                    iconBg:addChild(rightIcon,3)
                elseif freeState == acMonthlysignVoApi.freeStateNoReward then -- 未领奖
                    G_addRectFlicker(iconBg,1.8,1.8)
                elseif freeState == acMonthlysignVoApi.freeStateNotOpen then -- 未开启
                elseif freeState == acMonthlysignVoApi.freeStateEnd then -- 时间已过
                    local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                    mask:setContentSize(CCSizeMake(iconBg:getContentSize().width,iconBg:getContentSize().height))
                    mask:setOpacity(130)
                    mask:setPosition(getCenterPoint(iconBg))
                    iconBg:addChild(mask,2)
                end
            end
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


function acMonthlysignFree:getReward(cfgIndex)
    local cfg = acMonthlysignVoApi:getFreeCfgByIndex(cfgIndex)
    local day  -- 某天
    local month -- 某月
    local vipDouble = -1 -- 双倍领奖所需要的最小vip等级
    if cfg then
        if cfg.d then
          day = cfg.d
        end
        if cfg.m then
          month = cfg.m
        end

        if cfg.vip then
            vipDouble = cfg.vip
        end
    end

    local vip = playerVoApi:getVipLevel() -- 玩家的vip等级

    local freeState
    if month and day then
        freeState = acMonthlysignVoApi:getFreeRewardState(cfgIndex,month,day)
    else
        freeState = acMonthlysignVoApi:getFreeRewardState(cfgIndex)
    end
    if freeState == acMonthlysignVoApi.freeStateNoReward then
        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local rewardTb
                if sData.data and sData.data.reward then
                   rewardTb = FormatItem(sData.data.reward)
                elseif cfg and cfg.r then
                   rewardTb = FormatItem(cfg.r)
                   if vipDouble ~= -1 and vip >= vipDouble then
                       for k,v in pairs(rewardTb) do
                            if v and v.num then
                                v.num = v.num * 2
                            end
                        end 
                   end
                end
                if rewardTb then
                    for k,v in pairs(rewardTb) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end 
                    G_showRewardTip(rewardTb,true)
                end
                acMonthlysignVoApi:afterGetReward()
            end
        end
        socketHelper:monthlysignGetReward(0,cfgIndex,getRawardCallback)
    elseif freeState == acMonthlysignVoApi.freeStateNotOpen or freeState == acMonthlysignVoApi.freeStateHadReward then
        return true
    end
    return false
end

function acMonthlysignFree:update()
    if self then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acMonthlysignFree:tick()
end

function acMonthlysignFree:dispose()
    if self.addJpgTb then
        for k,v in pairs(self.addJpgTb) do
            CCTextureCache:sharedTextureCache():removeTextureForKey(v)
        end
        self.addJpgTb = nil
    end

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self = nil
end
