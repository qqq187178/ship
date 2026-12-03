-- 附近探索的小面板
nearSearchDialog=smallDialog:new()

function nearSearchDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = tabIdx or 1
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.tab1 = nil
    nc.layer1 = nil
    nc.tab2 = nil
    nc.layer2 = nil
    nc.allTabs = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/near_search_image.plist")
    return nc
end


--layerNum:层次
function nearSearchDialog:init(layerNum)

    self.layerNum = layerNum
    self.bgSize=CCSizeMake(560,670)
    if base.alienMonsterSwitch==1 then
        self.bgSize.height = 750
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),function()end)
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

    local fontSize = 30
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        fontSize = 25
    end
    local titleLb=GetTTFLabel(getlocal("report_to_world")..getlocal("activity_equipSearch_subTitle_1"),fontSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-8))
    dialogBg:addChild(titleLb)

    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabStrTb = { getlocal("near_search_title"),getlocal("target") }
    if base.alienMonsterSwitch==1 then
        table.insert(tabStrTb,getlocal("alienMonster_title"))
    end
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create("near_tab_btn.png","near_tab_btn_down.png","near_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp((k-1)*tabBtnItem:getContentSize().width+(k-1)*3+30,self.bgSize.height-60-tabBtnItem:getContentSize().height))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,20,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(layerNum-1)*20-4)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn)

    self.allTabNum = SizeOfTable(self.allTabs)

    local function showInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb
        if base.alienMonsterSwitch==1 then
            strTb = {
                getlocal("nearSearch_newInfo1"),
                getlocal("nearSearch_newInfo2"),
                getlocal("nearSearch_newInfo3"),
                getlocal("nearSearch_newInfo4"),
                getlocal("nearSearch_newInfo5"),
                getlocal("nearSearch_newInfo6"),
                getlocal("nearSearch_newInfo7"),
                getlocal("nearSearch_newInfo8",{(alienMonsterVoApi:getConfig()["battleDamage"]*100).."%%"}),
            }
        else
            strTb = {
                getlocal("near_search_info_1"),
                getlocal("near_search_info_2"),
                getlocal("near_search_info_3"),
            }
        end
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("world_scene_info"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setScale(0.8)
    infoItem:setPosition(ccp(self.bgSize.width-45,self.bgSize.height-60-infoItem:getContentSize().height*0.8/2))
    tabBtn:addChild(infoItem)

    local blueLineSp = LuaCCScale9Sprite:createWithSpriteFrameName("near_blue_line.png",CCRect(4,3,2,2),function()end)
    blueLineSp:setContentSize(CCSizeMake(self.bgSize.width-34,blueLineSp:getContentSize().height))
    blueLineSp:setAnchorPoint(ccp(0.5,1))
    blueLineSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-108))
    dialogBg:addChild(blueLineSp)

    self:tabClick(self.selectedTabIndex)

    return self.dialogLayer
end

function nearSearchDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            nearSearchVoApi:setLastTabIdx(idx)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_ColorWhite)
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_TabLBColorGreen)
            end
        end
    end
    self:getDataByType(idx)
end

function nearSearchDialog:getDataByType(tabType)
    if self.bgLayer==nil then
        do return end
    end
    if tabType==nil then
        tabType = 1
    end
    if self["tab"..tabType]==nil then
        local function initLayer()
            if tabType==1 then
                require "luascript/script/game/scene/gamedialog/nearSearch/nearSearchDialogTab1"
                self["tab"..tabType]=nearSearchDialogTab1:new()
            elseif tabType==2 then
                require "luascript/script/game/scene/gamedialog/nearSearch/nearSearchDialogTab2"
                self["tab"..tabType]=nearSearchDialogTab2:new()
            elseif tabType==3 then
                require "luascript/script/game/scene/gamedialog/nearSearch/nearSearchDialogTab3"
                self["tab"..tabType]=nearSearchDialogTab3:new()
            end
            self["layer"..tabType]=self["tab"..tabType]:init(self.layerNum,self,self.bgSize)
            self.bgLayer:addChild(self["layer"..tabType])
        end
        if tabType==1 and nearSearchVoApi:getNearCount()<=0 then
            nearSearchVoApi:requestNearInfo(initLayer)
        else
            initLayer()
        end
    end
    self:switchTab(self.selectedTabIndex)
end

function nearSearchDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,self.allTabNum do
        if(i==type)then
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
end

function nearSearchDialog:dispose()

    for k=1,self.allTabNum do
        if self["tab"..k]~=nil then
            self["tab"..k]:dispose()
            self["tab"..k] = nil
            self["layer"..k] = nil
        end
    end

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self.allTabs = nil
    self.allTabNum = nil
    self.selectedTabIndex = nil
    self.bgSize = nil
    self.layerNum = nil
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/near_search_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/near_search_image.pvr.ccz")
end

