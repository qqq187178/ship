-- 国土保卫战的小面板
invaderDialog=smallDialog:new()

function invaderDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 1
    nc.layerNum = nil -- 层级
    nc.bgSize = nil

    nc.tab1 = nil
    nc.layer1 = nil
    nc.tab2 = nil
    nc.layer2 = nil
    nc.tab3 = nil
    nc.layer3 = nil

    nc.infoMenu = nil

    nc.allTabs = nil
    nc.bossBg = nil--页面1的背景图

    nc.invaderlistener = nil--入侵军监听事件
    nc.updateRankData = nil--是否重新请求排行榜数据
    nc.tickTimer = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/near_search_image.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acCpem.plist")--按钮及排行榜背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary3.plist")--背景图片
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    G_ap("public/daily_task_image_2016")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/invader/invaderImages.plist")
    return nc
end


--layerNum:层次
function invaderDialog:init(layerNum)

    self.layerNum = layerNum
    self.bgSize=CCSizeMake(560,760)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png", CCRect(303, 65, 2, 136),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+70))
    self.dialogLayer:addChild(self.bgLayer,2)

    -- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(50)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)


    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("acAnniversary3_exit1.png", "acAnniversary3_exit2.png", "acAnniversary3_exit1.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(self.bgSize.width - 60, self.bgSize.height - 30))
    dialogBg:addChild(exitMenu)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bossBg = CCSprite:create("public/invader/invaderPanelBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bossBg:setAnchorPoint(ccp(0.5,0))
    self.bossBg:setPosition(ccp(self.bgSize.width/2,10))
    self.bossBg:setScale((self.bgSize.width-16)/self.bossBg:getContentSize().width)
    dialogBg:addChild(self.bossBg,1)

    local titleLb=GetTTFLabel(getlocal("invader_title"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-32))
    dialogBg:addChild(titleLb)

    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabStrTb = { getlocal("invader_sub1"),getlocal("invader_sub2"),getlocal("invader_sub3") }
    
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create("ac_cpem_tab2.png","ac_cpem_tab1.png","ac_cpem_tab1.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp((k-1)*tabBtnItem:getContentSize().width+(k-1)*5+13,self.bgSize.height-65-tabBtnItem:getContentSize().height))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_t3,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(layerNum-1)*20-4)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn,2)

    local function showInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr
        if self.selectedTabIndex == 2 then
            tabStr = {"\n",getlocal("invader_info2_4"),getlocal("invader_info2_3"),getlocal("invader_info2_2",{FormatNumber(invaderVoApi:getARankLimit())}),getlocal("invader_info2_1"),"\n"}
        else
            tabStr = {"\n",getlocal("invader_info3_3"),getlocal("invader_info3_2",{FormatNumber(invaderVoApi:getPRankLimit())}),getlocal("invader_info3_1"),"\n"}
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setScale(64/infoItem:getContentSize().width)
    self.infoMenu = CCMenu:createWithItem(infoItem)
    self.infoMenu:setPosition(ccp(self.bgSize.width-5,self.bgSize.height-110-30))
    self.infoMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(self.infoMenu,6)

    if self.invaderlistener == nil then
        local function invaderListenerHandler(event,data)
          self:update(event,data)
        end
        self.invaderlistener = invaderListenerHandler
        eventDispatcher:addEventListener("invader.data.update",self.invaderlistener)
    end
    table.insert(G_SmallDialogDialogTb,self)
    self:tabClick(1)
    local function fireTickHandler()
        self:tick()
    end
    self.tickTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fireTickHandler,1,false)
    return self.dialogLayer
end

function invaderDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
        end
    end
    if idx == 1 then
        self.infoMenu:setVisible(false)
    else
        self.infoMenu:setVisible(true)
    end
    self:getDataByType(idx)
end

function invaderDialog:getDataByType(type)
    if(type==1)then
        if(self.tab1==nil)then
            local function showTab()
                if self.bgLayer==nil then
                    do return end
                end
                require "luascript/script/game/scene/gamedialog/invader/invaderDialogTab1"
                self.tab1=invaderDialogTab1:new()
                self.layer1=self.tab1:init(self.layerNum,self,self.bgSize)
                self.bgLayer:addChild(self.layer1,3)
            end
            invaderVoApi:getInvaderData(showTab)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            local function showTab()
                self.updateRankData = true
                if self.bgLayer==nil then
                    do return end
                end
                require "luascript/script/game/scene/gamedialog/invader/invaderDialogTab2"
                self.tab2=invaderDialogTab2:new()
                self.layer2=self.tab2:init(self.layerNum,self,self.bgSize)
                self.bgLayer:addChild(self.layer2,4)
            end
            if self.updateRankData and self.updateRankData == true then
                showTab()
            else
                invaderVoApi:getInvaderRank(showTab)
            end
        end
    elseif(type==3)then
        if(self.tab3==nil)then
            local function showTab()
                self.updateRankData = true
                if self.bgLayer==nil then
                    do return end
                end
                require "luascript/script/game/scene/gamedialog/invader/invaderDialogTab3"
                self.tab3=invaderDialogTab3:new()
                self.layer3=self.tab3:init(self.layerNum,self,self.bgSize)
                self.bgLayer:addChild(self.layer3,5)
            end
            if self.updateRankData and self.updateRankData == true then
                showTab()
            else
                invaderVoApi:getInvaderRank(showTab)
            end
        end
    end
    self:switchTab(self.selectedTabIndex)
end

function invaderDialog:switchTab(ptype)
    if ptype==nil then
        ptype=1
    end
    for i=1,3 do
        if(i==ptype)then
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(0,0))
                self["layer"..i]:setVisible(true)
            end
        else
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(999333,0))
                self["layer"..i]:setVisible(false)
            end
        end
    end
    if self.bossBg then
        if ptype == 1 then
            self.bossBg:setVisible(true)
        else
            self.bossBg:setVisible(false)
        end
    end
end


function invaderDialog:update()
    if self.tab1~=nil and self.layer1 and self.tab1.update then
        self.tab1:update()
    end
end

function invaderDialog:tick()
    if self.tab1~=nil and self.layer1 and self.tab1.tick then
        self.tab1:tick()
    end
end

function invaderDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/invader/invaderPanelBg.jpg")
    if self.tickTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickTimer)
        self.tickTimer=nil
    end
    if self.invaderlistener then
        eventDispatcher:removeEventListener("invader.data.update",self.invaderlistener)
        self.invaderlistener = nil
    end

    if self.tab1~=nil then
        self.tab1:dispose()
    end
    self.tab1 = nil
    self.layer1 = nil
    
    if self.tab2~=nil then
        self.tab2:dispose()
    end
    self.tab2 = nil
    self.layer2 = nil

    if self.tab3~=nil then
        self.tab3:dispose()
    end
    self.tab3 = nil
    self.layer3 = nil

    self.infoMenu = nil

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end

    self.allTabs = nil
    self.bossBg = nil
    self.updateRankData = nil
    self.selectedTabIndex = nil
    self.bgSize = nil
    self.layerNum = nil
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/near_search_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/near_search_image.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acCpem.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acCpem.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary3.png")

    G_rp("public/daily_task_image_2016")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/invader/invaderImages.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/invader/invaderImages.pvr.ccz")
end

