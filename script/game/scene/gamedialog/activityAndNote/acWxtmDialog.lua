acWxtmDialog=commonDialog:new()

function acWxtmDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.selectedTabIndex = 1
    self.layerNum = nil -- 层级
    self.bgSize = nil
    self.tab1 = nil
    self.layer1 = nil
    self.tab2 = nil
    self.layer2 = nil
    self.tab3 = nil
    self.layer3 = nil
    self.allTabBtns = nil
    self.refreshNum=0

    return nc
end

function acWxtmDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabBtns) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(205, 253, 255))
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(205, 253, 255))
            end
        end
    end
    self:getDataByType(idx)
end

function acWxtmDialog:getDataByType(tabType)
    if self.bgLayer==nil then
        do return end
    end
    if tabType==nil then
        tabType = 1
    end
    if self["tab"..tabType]==nil then
        local function initLayer()
            local bgSize = self.bgSize
            if tabType==1 then
                self["tab"..tabType]=acWxtmTab1:new()
            elseif tabType==2 then
                self["tab"..tabType]=acWxtmTab2:new()
            elseif tabType==3 then
                bgSize = CCSizeMake(self.bgSize.width, self.bgSize.height + 70)
                self["tab"..tabType]=acWxtmTab3:new()
            end
            self["layer"..tabType]=self["tab"..tabType]:init(self.layerNum, self,bgSize)
            self.bgLayer:addChild(self["layer"..tabType])
        end
        initLayer()
    end
    self:switchTab(self.selectedTabIndex)
end

function acWxtmDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,self.allTabNum do
        local posY = 0
        if i == 3 then
            posY = -70
        end 
        if(i==type)then
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(0,posY))
                self["layer"..i]:setVisible(true)
            end
        else
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(999333,posY))
                self["layer"..i]:setVisible(false)
            end
        end
    end
end

function acWxtmDialog:showDialog(layerNum)
    self.layerNum = layerNum
    local function callFun()
        self.isToday=acWxtmVoApi:isToday()

        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight3.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight4.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight5.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight6.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acFqdzz.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        -- G_closeAllCommonDialog()
        local openDialog=acWxtmDialog:new()
        -- local tabTb = {getlocal("ac_wxtm_tab1"),getlocal("ac_wxtm_tab2"),getlocal("ac_wxtm_tab3")}
        local tabTb = {}
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("activity_wxtm_title"), true, layerNum);
        sceneGame:addChild(vd,layerNum)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wxtm then
            acWxtmVoApi:updateData(sData.data.wxtm)
            self.refreshNum = 0
            callFun()
        end
    end
    socketHelper:wxtm_refresh(realSwitchSubTab)
end

function acWxtmDialog:initTableView()
    local vo=acWxtmVoApi:getAcVo()
    self.bgSize=CCSizeMake(640,1136)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addSp(self.bgLayer, ccp(0, self.bgLayer:getContentSize().height -  80), "ac_wxtm_banner.png", {anchorCcp=ccp(0, 1), childNum = 0})
    local btnW1=198
    local midW1=10
    local sx=G_getCenterSx(G_getW(self.bgLayer), btnW1, 3, midW1)

    self.allTabBtns={}
    local tabBtn=CCMenu:create()
    local tabStrTb = {getlocal("ac_wxtm_tab1"),getlocal("ac_wxtm_tab2"),getlocal("ac_wxtm_tab3")}

    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create("tabBtnSmall.png","tabBtnSmall_Selected.png","tabBtnSmall_Selected.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1),self.bgLayer:getContentSize().height-80-tabBtnItem:getContentSize().height))
        tabBtn:addChild(tabBtnItem)
        self.allTabBtns[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(22,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    self.bgLayer:addChild(tabBtn,5)

    -- -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setPosition(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 165)
    self.bgLayer:addChild(acLabel,5)
    acLabel:setColor(ccc3(205, 253, 255))

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 190))
    self.bgLayer:addChild(timeLabel,5)

    -- i
    local function addOneNum(num)
        if num<10 then
            return "0"..num
        else
            return num
        end
    end
    local startTimeStr = addOneNum(vo.acCfg.startTime[1])..":"..addOneNum(vo.acCfg.startTime[2])
    local endTimeStr = addOneNum(vo.acCfg.endTime[1])..":"..addOneNum(vo.acCfg.endTime[2])
    local getItemNum = FormatItem(vo.acCfg.recoverReward1)[1].num
    local getItemNum1 = FormatItem(vo.acCfg.recoverReward2)[1].num
    local intervalTime = vo.acCfg.bossList[1][1].intervalTime
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(self.bgLayer:getContentSize().width - 30, self.bgLayer:getContentSize().height - 195), 9, "ac_wxtm_info", {childNum=5, touchNum=6, anchorCcp=ccp(1, 0.5), paramTb={{},{startTimeStr},{},{vo.acCfg.recoverHp},{getItemNum1, getItemNum - getItemNum1},{intervalTime},{endTimeStr},{endTimeStr},{vo.acCfg.rankRewardLimit}}})

    self.allTabNum = SizeOfTable(self.allTabBtns)

    self:tabClick(1)

    -- 防止点穿
    -- local touchBlock1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    -- touchBlock1:setContentSize(CCSizeMake(self.bgSize.width, 170))
    -- touchBlock1:setTouchPriority(-(self.layerNum-1)*20-5)
    -- touchBlock1:setOpacity(0)
    -- touchBlock1:setPosition(0, self.bgSize.height - 185)
    -- touchBlock1:setAnchorPoint(ccp(0, 0))
    -- self.bgLayer:addChild(touchBlock1)

    return self.bgLayer
end

function acWxtmDialog:update()

end

function acWxtmDialog:refreshUI()
    local function refresh()
        if self.tab3 then
            local function callFunc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.wxtm then
                    acWxtmVoApi:updateData(sData.data.wxtm)
                    if self.tab3 then
                        self.tab3:updateRankData()
                    end
                end
            end
            socketHelper:wxtm_rank(self.tab3.curIdx, callFunc)
        else
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.wxtm then
                    acWxtmVoApi:updateData(sData.data.wxtm)
                    self.refreshNum = 0
                    if self.tab1 then
                        self.tab1:updateUI()
                    end
                    if self.tab2 then
                        self.tab2:updateUI()
                    end
                end
            end
            socketHelper:wxtm_refresh(realSwitchSubTab)
        end
    end
    refresh()
end

function acWxtmDialog:tick()
    if self.tab1 then
        self.tab1:tick()
    end
    if self.tab3 then
        self.tab3:tick()
    end

    local vo=acWxtmVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acWxtmVoApi:isToday() then
            self.isToday=acWxtmVoApi:isToday()
            self:refreshUI()
        end

        self.refreshNum=self.refreshNum+1
        if self.refreshNum>60 then
            self.refreshNum=0
            self:refreshUI()
        end

    end
end

function acWxtmDialog:hideMainUI()

end

function acWxtmDialog:dispose()
    for k=1,self.allTabNum do
        if self["tab"..k]~=nil then
            self["tab"..k]:dispose()
            self["tab"..k] = nil
            self["layer"..k] = nil
        end
    end

    if self.bgLayer then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")
        
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self.allTabBtns = nil
    self.allTabNum = nil
    self.selectedTabIndex = nil
    self.bgSize = nil
    self.layerNum = nil
    self = nil
    
end