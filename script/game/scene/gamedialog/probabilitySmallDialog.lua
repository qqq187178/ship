-- 概率公示的小面板
probabilitySmallDialog=smallDialog:new()

function probabilitySmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 1
    nc.layerNum = nil -- 层级
    nc.bgSize = nil

    nc.allTabs = nil

    nc.tv = nil
    require "luascript/script/config/gameconfig/probabilityCfg"

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end


--layerNum:层次
function probabilitySmallDialog:init(layerNum)
    self.layerNum = layerNum
    self.bgSize=CCSizeMake(560,800)

    self.dialogLayer=CCLayer:create()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+70))
    self.dialogLayer:addChild(self.bgLayer,2)


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)
    local titleLb=GetTTFLabel(getlocal("web_ProbabilityFormula"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    self.allTabs={}
    local fsiz=24
    local tabBtn=CCMenu:create()
    for i=1,5 do
        local function tabClick()
            return self:tabClick(i)
        end
        local picName,picNameDown = G_getTabPicName(3)
        local tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:setScale(0.8)
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(5+(self.bgSize.width - 10) * 0.1 * (i * 2 - 1),self.bgSize.height-50-tabBtnItem:getContentSize().height/2))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[i]=tabBtnItem

        local lb=GetTTFLabelWrap(i,30,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(layerNum-1)*20-4)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn)
   

    local function nilFunc()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
    local rect=CCSizeMake(self.bgSize.width-20,self.bgSize.height-105)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(10,10))
    dialogBg:addChild(touchDialogBg)

    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(rect.width-20,rect.height - 20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,20))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:tabClick(1,true)

    return self.dialogLayer
end


function probabilitySmallDialog:tabClick(idx,isInit)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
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
    if isInit == nil then
        self:switchTab()
    end
end


function probabilitySmallDialog:switchTab()
    if self.bgLayer==nil then
        do return end
    end

    if self.selectedTabIndex==nil then
        self.selectedTabIndex=1
    end 
    if self.tv then
        self.tv:reloadData()
    end
end


function probabilitySmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if probabilityCfg and probabilityCfg[self.selectedTabIndex] then
            return SizeOfTable(probabilityCfg[self.selectedTabIndex])
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local cellH = self:getHeightForCell(idx+1)
        return CCSizeMake(self.bgSize.width-40,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local showIndex = idx+1
        local function delayshow()
            self:showContentForCell(showIndex,cell)
        end

        if idx<=4 then
          delayshow()
        else
          local dly=CCDelayTime:create(showIndex*0.1)
          local callFunc=CCCallFunc:create(delayshow)
          local seq=CCSequence:createWithTwoActions(dly,callFunc)
          cell:runAction(seq)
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

function probabilitySmallDialog:getHeightForCell(showIndex)
    if probabilityCfg and probabilityCfg[self.selectedTabIndex] then
        local pageCfg = probabilityCfg[self.selectedTabIndex]
        if pageCfg[showIndex] and pageCfg[showIndex].content then
            return 50 + 40 + 40 * SizeOfTable(pageCfg[showIndex].content)
        end
    end
    return 0
end

function probabilitySmallDialog:showContentForCell(showIndex,cell)
    if probabilityCfg and probabilityCfg[self.selectedTabIndex] then
        local pageCfg = probabilityCfg[self.selectedTabIndex]
        local indexCfg = pageCfg[showIndex]
        if indexCfg and indexCfg.content then
            local contentLen = SizeOfTable(indexCfg.content)
            local cellH = 50 + 40 + 40 * contentLen
            local cellW = self.bgSize.width-40
            
            local startY = cellH - 25

            local typeLb = GetTTFLabelWrap(indexCfg.name,24,CCSizeMake(cellW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            typeLb:setAnchorPoint(ccp(0,0.5))
            typeLb:setPosition(ccp(0,startY))
            cell:addChild(typeLb)
            typeLb:setColor(G_subTitleColor)

            startY = cellH - 70
            local fontSize = 20
            local nameTitleLb=GetTTFLabel(getlocal("alliance_scene_button_info_name"),fontSize)
            nameTitleLb:setAnchorPoint(ccp(0.5,0.5))
            nameTitleLb:setPosition(ccp(cellW * 0.25,startY))
            cell:addChild(nameTitleLb)
            -- nameTitleLb:setColor(G_subTitleColor)

            local proTitleLb=GetTTFLabel(getlocal("web_Probability"),fontSize)
            proTitleLb:setAnchorPoint(ccp(0.5,0.5))
            proTitleLb:setPosition(ccp(cellW * 0.75,startY))
            cell:addChild(proTitleLb)
            -- proTitleLb:setColor(G_subTitleColor)

            startY = cellH - 90 - 20
            for i=1,contentLen do
                if indexCfg.content[i] then
                    local nameLb=GetTTFLabel(indexCfg.content[i].n,fontSize)
                    nameLb:setAnchorPoint(ccp(0.5,0.5))
                    nameLb:setPosition(ccp(cellW * 0.25,startY))
                    cell:addChild(nameLb)
                    -- nameLb:setColor(G_subTitleColor)

                    local proLb=GetTTFLabel(indexCfg.content[i].p,fontSize)
                    proLb:setAnchorPoint(ccp(0.5,0.5))
                    proLb:setPosition(ccp(cellW * 0.75,startY))
                    cell:addChild(proLb)

                    startY = startY - 40
                end
            end
        end
    end
end


function probabilitySmallDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end

    self.selectedTabIndex = nil
    self.layerNum = nil -- 层级
    self.bgSize = nil

    self.allTabs = nil

    self.tv = nil

    self = nil   
end

