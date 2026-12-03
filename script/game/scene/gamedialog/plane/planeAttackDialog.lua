
require "luascript/script/game/scene/gamedialog/plane/planeEquipedDialog"
require "luascript/script/game/scene/gamedialog/plane/planeSkillDialog"

planeAttackDialog=commonDialog:new()

function planeAttackDialog:new(planeId)
  local nc={}
  setmetatable(nc,self)
  self.__index=self

  nc.tab1=nil
  nc.tab2=nil
  nc.tab3=nil
  nc.layerTab1=nil
  nc.layerTab2=nil
  nc.layerTab3=nil
  nc.planeId=planeId

  nc.bottomLayer = nil
  nc.refreshListener = nil
  nc.tabMenu = nil

  nc.planeBuildLv = nil
  nc.isRequesting = false 

  require "luascript/script/componet/buildCommon3"
  return nc
end

function planeAttackDialog:resetTab()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/plane/planeModuleImage.plist")
    spriteController:addTexture("public/plane/planeModuleImage.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
        self.allTabs[k] = nil
    end

    local tbArr={getlocal("build")}
    if planeVoApi:getPlaneTotalNum()>0 then
        table.insert(tbArr,getlocal("plane_sub_title1"))
        table.insert(tbArr,getlocal("plane_sub_title2"))
    end
    local index=0
    local tabHeight=0
    local fontSize = 30
    if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" then
        fontSize = 21
    else
        fontSize = G_tabTitleSize
    end
    local function tabClick(idx)
        if idx>0 and planeVoApi:getPlaneTotalNum()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_tab_no_plane_prompt"),28)
            do return end
        end
        self.oldSelectedTabIndex=self.selectedTabIndex
        return self:tabClick(idx)
    end
    self.tabMenu = CCMenu:create()
    for k,v in pairs(tbArr) do
        local picName,picNameDown = G_getTabPicName(2)
        local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-83-tabHeight)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-83-tabHeight)
        elseif index==2 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+26+tabBtnItem:getContentSize().width*2,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-83-tabHeight)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local lb=GetTTFLabelWrap(v,fontSize,CCSizeMake((G_VisibleSizeWidth-60)/SizeOfTable(tbArr),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        tabBtnItem:addChild(lb,1)
        lb:setTag(31)
        if k~=self.selectedTabIndex then
            lb:setColor(G_tabTitleColorUnselected)
        else
            lb:setColor(G_tabTitleColorSelected)
        end

        self.allTabs[k] = tabBtnItem
        self.tabMenu:addChild(tabBtnItem)
        tabBtnItem:setTag(index)
        index=index+1
    end
    self.tabMenu:setPosition(0,0)
    self.tabMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tabMenu)

    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+7))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,23))

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    self:tabClick(self.selectedTabIndex,false)

    if tonumber(planeVoApi:getPlaneLevel())<=planeCfg.openLevel[1] then
        self.guideForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        self.guideForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        self.guideForbidSp:setAnchorPoint(ccp(0.5,0.5))
        self.guideForbidSp:setPosition(-9999,-9999)
        self.guideForbidSp:setTouchPriority(-(self.layerNum-1)*20-8)
        self.guideForbidSp:setOpacity(0)
        self.bgLayer:addChild(self.guideForbidSp)
    end

    local function refreshListener(event,data)
        self:refreshTabBtn()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("plane.unlock.refresh",refreshListener)

    self:initBottom()
end

function planeAttackDialog:tabClick(idx,eFlag)
    if eFlag==nil then
        eFlag=true
    end
    if eFlag then
        PlayEffect(audioCfg.mouseClick)
    end
    
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType1(idx+1)
    self:tabClickColor(idx)

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        if otherGuideMgr.curStep==59 then
            if idx==1 then
                otherGuideMgr:toNextStep(60)
            end
        end
    end
end

function planeAttackDialog:getDataByType1(type)
    if(type==nil)then
        type=1
    end
    if(type==1) then
        if self.tab1==nil then
            self.layerTab1=CCLayer:create()
            self.layerTab1:setPosition(ccp(30,-30))
            self.bgLayer:addChild(self.layerTab1)
            self.tab1=buildCommon3:new()
            self.tab1:init(self.layerNum,106)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            self.planeBuildLv = planeVoApi:getPlaneLevel()
            self.tab2=planeEquipedDialog:new()
            self.layerTab2=self.tab2:init(self.layerNum,self,self.planeId)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
            if self.tab2 and self.tab2.refreshTv and self.planeBuildLv~=planeVoApi:getPlaneLevel() then
                self.planeBuildLv=planeVoApi:getPlaneLevel()
                self.tab2:refreshTv()
            end
        end
    elseif(type==3)then
        if(self.tab3==nil)then
            self.tab3=planeSkillDialog:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
            if(self.selectedTabIndex==2)then
                self:switchTab(3)
            end
        else
            self:switchTab(3)
        end
    end
    if type==1 then
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-185))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
    else
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-255))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
    end
end

function planeAttackDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                if i==1 then
                    self["layerTab"..i]:setPosition(ccp(30,-30))
                else
                    self["layerTab"..i]:setPosition(ccp(0,0))
                end
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
        if self["tab"..i] and self["tab"..i].updateUI and (i==tabType) then
            self["tab"..i]:updateUI()
        end
    end
    if self.bottomLayer then
        if tabType==1 then
            self.bottomLayer:setPositionX(-99999)
            self.bottomLayer:setVisible(false)
        else
            self.bottomLayer:setPositionX(0)
            self.bottomLayer:setVisible(true)
        end
    end
end

function planeAttackDialog:initBottom()
    local function refreshFreeFlag(event,data)
        if self.freeGetFlagIcon then
            if planeVoApi:checkIfHadFreeCost()==true then
                self.freeGetFlagIcon:setVisible(true)
            else
                self.freeGetFlagIcon:setVisible(false)
            end
        end
    end
    self.refreshListener=refreshFreeFlag
    eventDispatcher:addEventListener("skill.freeget.refresh",self.refreshListener)

    self.bottomLayer = CCLayer:create()
    self.bottomLayer:setPosition(-99999,0)
    self.bgLayer:addChild(self.bottomLayer)

    local btnScale=0.8
    local strSize2=G_getLS(20,16)
    local posXTb = {90,245,395,550}

    local function bookHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showSkillBookDialog(self.layerNum+1,self)
    end

    -- 技能图鉴
    local bookItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bookHandler,1,getlocal("plane_skill_book_title"),strSize2/btnScale)
    bookItem:setScale(btnScale)
    bookItem:setPosition(ccp(posXTb[1],55))

    local function getHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showGetDialog(self.layerNum+1)
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==61 then
                otherGuideMgr:toNextStep(62)
            end
        end
    end

    -- 装备获取
    local itemGet=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,2,getlocal("skill_lottery"),strSize2/btnScale)
    itemGet:setScale(btnScale)
    itemGet:setPosition(ccp(posXTb[2],55))
    local capInSet1=CCRect(17, 17, 1, 1)
    local function touchClick()
    end
    self.freeGetFlagIcon=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
    self.freeGetFlagIcon:setPosition(ccp(itemGet:getContentSize().width-6,68))
    itemGet:addChild(self.freeGetFlagIcon,1)
    if planeVoApi:checkIfHadFreeCost() == true then
        self.freeGetFlagIcon:setVisible(true)
    else
        self.freeGetFlagIcon:setVisible(false)
    end
    local function bulkSaleHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showBulkSaleDialog(self.layerNum+1)
    end
    -- 批量分解
    local itemDecompose=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bulkSaleHandler,3,getlocal("skill_decompose"),strSize2/btnScale)
    itemDecompose:setScale(btnScale)
    itemDecompose:setPosition(ccp(posXTb[3],55))

    local function advanceHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showAdvanceDialog(self.layerNum+1)
    end
    -- 装备进阶
    local itemAdvance=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",advanceHandler,4,getlocal("skill_merge"),strSize2/btnScale)
    itemAdvance:setScale(btnScale)
    itemAdvance:setPosition(ccp(posXTb[4],55))

    local menu=CCMenu:create()
    menu:addChild(bookItem)
    menu:addChild(itemGet)
    menu:addChild(itemDecompose)
    menu:addChild(itemAdvance)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bottomLayer:addChild(menu)
end

function planeAttackDialog:tick()
    for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick and self.selectedTabIndex+1==i then
            self["tab"..i]:tick()
        end
    end
end

function planeAttackDialog:fastTick()
	for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].fastTick and self.selectedTabIndex+1==i then
            self["tab"..i]:fastTick()
        end
    end
end

function planeAttackDialog:refreshTabBtn()
    if tonumber(planeVoApi:getPlaneLevel())>tonumber(planeCfg.openLevel[1]) then
        do return end
    end
    if self.isRequesting==true then
        do return end
    end
    self.isRequesting = true
    local actionSp = CCSprite:createWithSpriteFrameName("BlackBg.png")
    actionSp:setPosition(-99999,-99999)
    sceneGame:addChild(actionSp)
    local function requestCallBack()
        if actionSp then
            actionSp:removeFromParentAndCleanup(true)
            actionSp = nil
        end
        --print("refreshTabBtn 555",SizeOfTable(self.allTabs))
        if self.allTabs and SizeOfTable(self.allTabs)==1 then
            local tbArr={getlocal("plane_sub_title1"),getlocal("plane_sub_title2")}
            local index=0
            local tabHeight=0
            local fontSize = 30
            if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" then
                fontSize = 21
            else
                fontSize = G_tabTitleSize
            end
            local function tabClick(idx)
                self.oldSelectedTabIndex=self.selectedTabIndex
                return self:tabClick(idx)
            end
            local isShowGuide = false
            for k,v in pairs(tbArr) do
                local picName,picNameDown = G_getTabPicName(2)
                local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
                tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
                tabBtnItem:registerScriptTapHandler(tabClick)
                if index==0 then
                    tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-83-tabHeight)
                elseif index==1 then
                    tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+26+tabBtnItem:getContentSize().width*2,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-83-tabHeight)
                end
                local lb=GetTTFLabelWrap(v,fontSize,CCSizeMake((G_VisibleSizeWidth-60)/SizeOfTable(tbArr),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
                tabBtnItem:addChild(lb,1)
                lb:setTag(31)
                lb:setColor(G_tabTitleColorUnselected)

                table.insert(self.allTabs,tabBtnItem)
                if self.tabMenu then
                    isShowGuide = true
                    self.tabMenu:addChild(tabBtnItem)
                end
                tabBtnItem:setTag(index+1)
                index=index+1
            end
            -- 飞机分布式引导
            if isShowGuide==true and otherGuideMgr:checkGuide(59)==false then
                eventDispatcher:dispatchEvent("guid.plane.start")
            end
        end
        self.isRequesting = false
    end
    -- 屏蔽点击
    if self.guideForbidSp then
        self.guideForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
        local delayTime = CCDelayTime:create(1.5)
        local function removeSelf()
            if self.guideForbidSp then
                self.guideForbidSp:removeFromParentAndCleanup(true)
                self.guideForbidSp = nil
            end
        end
        local removeFunc = CCCallFunc:create(removeSelf)
        local seq = CCSequence:createWithTwoActions(delayTime,removeFunc)
        self.guideForbidSp:runAction(seq)
    end
    local function requestHandler()
        planeVoApi:planeGet(requestCallBack)
    end
    local delayTime = CCDelayTime:create(1)
    local requestFunc = CCCallFunc:create(requestHandler)
    local seq = CCSequence:createWithTwoActions(delayTime,requestFunc)
    actionSp:runAction(seq)
end

function planeAttackDialog:dispose()
	for i=1,3 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
    self.tab1=nil
	self.tab2=nil
	self.tab3=nil
    self.layerTab1=nil
	self.layerTab2=nil
	self.layerTab3=nil
    
    self.bottomLayer = nil
    self.refreshListener = nil
    self.tabMenu = nil

    self.freeGetFlagIcon = nil
    self.planeBuildLv = nil
    self.guideForbidSp = nil

    self.isRequesting = nil

    eventDispatcher:removeEventListener("skill.freeget.refresh",self.refreshListener)
    spriteController:addPlist("public/plane/planeModuleImage.plist")
    spriteController:addTexture("public/plane/planeModuleImage.pvr.ccz")
    --[[if otherGuideMgr.isGuiding and otherGuideMgr.curStep==39 then
        require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
        local td=tankDefenseDialog:new(self.layerNum+1)
        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("defenceSetting"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    elseif otherGuideMgr.isGuiding and otherGuideMgr.curStep<39 then
        planeVoApi:endPlaneGuide()
    end--]]
end
