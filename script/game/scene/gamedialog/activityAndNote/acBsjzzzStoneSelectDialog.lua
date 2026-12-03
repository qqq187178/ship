-- 宝石精准转置 宝石选择弹板
acBsjzzzStoneSelectDialog=smallDialog:new()

function acBsjzzzStoneSelectDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectItem = nil -- 当前选中的宝石
    self.stoneTabIdx = 0 -- 哪个页签
    self.showStoneIdx = 1 -- 选中哪个宝石的index
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    return nc
end

function acBsjzzzStoneSelectDialog:init(bgSrc, size, layerNum, closeCallBack)

    self.layerNum=layerNum
    local vo=acBsjzzzVoApi:getAcVo()

    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    self.stoneList = G_clone(alienWeaponStoneVoApi:getStoneByLevel(10))

    local function exit()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- if closeCallBack then
        --     closeCallBack(self.selectItem)
        -- end
        return self:close()
    end

    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",exit,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    local titleStr = getlocal("ac_bsjzzz_titleLb_select")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)
    self.titleLb = titleLb

    local strSize2 = G_getLS(20,16)
    local bottomHeight = 100

    self:initContent() -- 主体内容

    -- 确定
    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack(self.selectItem)
        end
        return self:close()
    end
    local menuItem=GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png",close,1000,getlocal("confirm"),strSize2)
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,bottomHeight/2))
    menu:setTouchPriority(-(layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

    local function forbidClick()
    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-6)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0, titleLb:getPositionY() - (G_getH(titleLb)/2))


    self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-6)
    self.bottomforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.bottomforbidSp:setAnchorPoint(ccp(0,1))
    self.bottomforbidSp:setPosition(0,bottomHeight)
    dialogBg:addChild(self.topforbidSp)
    dialogBg:addChild(self.bottomforbidSp)
    self.bottomforbidSp:setVisible(false)
    self.topforbidSp:setVisible(false)

    self:show()

    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function acBsjzzzStoneSelectDialog:initContent()
    local function nilFunc()
    end
    local bottomHeight = 100
    local blackBgHeight = self.titleLb:getPositionY() - G_getH(self.titleLb)/2 - 20 - bottomHeight
    local selectBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    selectBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    selectBg:setAnchorPoint(ccp(0.5,0))
    selectBg:setPosition(self.bgSize.width/2,bottomHeight)
    self.bgLayer:addChild(selectBg,1)

    -- 所有宝石
    local allStoneTb = {}
    -- 所有宝石的tableview
    local allStoneTv = nil
    -- 选中的宝石精灵
    local selectStoneSp = nil

    local tvLayerTb = {}
    -- 一行显示5个宝石
    local oneRowNum = 5
    local tvWidth = selectBg:getContentSize().width-10
    local tvHeight = (selectBg:getContentSize().height-80)/2
    local cellHeight = 120
    local iconScale = 1
    self.selectItem = G_clone(alienWeaponStoneVoApi:getStoneByLevel(10))[1]
    -- 7个layer
    for kk=1,7 do

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(selectBg:getContentSize().width,selectBg:getContentSize().height-50))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(-9999,0)
        layer:setVisible(false)
        selectBg:addChild(layer)
        tvLayerTb[kk] = layer

        local colorIndex = kk - 1
        if kk == 1 then -- 全部的满级宝石
            allStoneTb[kk] = G_clone(alienWeaponStoneVoApi:getStoneByLevel(10))
        else
            allStoneTb[kk] = G_clone(alienWeaponStoneVoApi:getStoneByColorAndLevel(colorIndex, 10))
        end

        -- 显示宝石数量
        local showStoneNum = SizeOfTable(allStoneTb[kk])

        if self.stoneTabIdx==0 and showStoneNum>0 then
            self.stoneTabIdx = kk
            layer:setPositionX(0)
            layer:setVisible(true)
        end
        
        -- 所有宝石精灵
        local allStoneSpTb = {}
        local function clickIconFunc(object,name,tag)
            if allStoneTv and allStoneTv:getScrollEnable()==true and allStoneTv:getIsScrolled()==false then
                local sIdx = tag-1000
                local iconSp = allStoneSpTb[tag]
                if iconSp==nil then
                    do return end
                end

                local function changeSelect()
                    if self.showStoneIdx==sIdx and iconSp==selectStoneSp then
                        do return end
                    end
                    self.showStoneIdx = sIdx
    
                    if selectStoneSp then
                        local oldBorderSp = tolua.cast(selectStoneSp:getChildByTag(101),"CCSprite") 
                        if oldBorderSp then
                            oldBorderSp:setVisible(false)
                        end
                    end
                    local newBorderSp = tolua.cast(iconSp:getChildByTag(101),"CCSprite") 
                    if newBorderSp then
                        newBorderSp:setVisible(true)
                    end
                    selectStoneSp = iconSp
                    self.selectItem = allStoneTb[self.stoneTabIdx][self.showStoneIdx]
                end
                local stoneVo = allStoneTb[self.stoneTabIdx][sIdx]
                acBsjzzzVoApi:showStoneInfoChooseDialog(self.layerNum, stoneVo, changeSelect)
            end
        end
        -- 显示宝石
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(showStoneNum/oneRowNum)
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(tvWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                if idx==0 then
                    allStoneSpTb = {}
                end

                local stoneVo
                for k=1,oneRowNum do
                    local stoneIdx = idx*oneRowNum+k
                    if allStoneTb[kk][stoneIdx] then
                        local stoneVo = allStoneTb[kk][stoneIdx]
                        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)

                        local iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setScale(iconScale)
                        iconSp:setPosition(ccp(12+(iconSp:getContentSize().width*iconScale+15)*(k-1),cellHeight-5-iconSp:getContentSize().height*iconScale/2))
                        iconSp:setTag(1000+stoneIdx)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        cell:addChild(iconSp,2)

                        allStoneSpTb[1000+stoneIdx] = iconSp

                        local numLb = tolua.cast(iconSp:getChildByTag(12),"CCLabelTTF")
                        if numLb then
                            numLb:setAnchorPoint(ccp(1, 0))
                            numLb:setPosition(iconSp:getContentSize().width - 5, 5)
                        end

                        local skillBg = tolua.cast(iconSp:getChildByTag(13),"CCSprite")
                        if skillBg then
                            skillBg:setAnchorPoint(ccp(1,1))
                            skillBg:setPosition(iconSp:getContentSize().width-3,iconSp:getContentSize().height-3)
                        end

                        local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2,iconSp:getPositionY())
                        iconBgSp:setScale(iconScale)
                        cell:addChild(iconBgSp,1)

                        local selectBg = G_addSp(iconSp, ccp(0, 0), "alien_stone_check_bg.png", {anchorCcp=ccp(0,0), scale=1,childNum=3})

                        local selectBorderSp = CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
                        selectBorderSp:setPosition(ccp(0, 0))
                        selectBorderSp:setAnchorPoint(ccp(0, 0))
                        selectBorderSp:setVisible(false)
                        -- selectBorderSp:setScale(1.6)
                        selectBorderSp:setTag(101)
                        iconSp:addChild(selectBorderSp,4)
                        if selectStoneSp==nil then
                            selectBorderSp:setVisible(true)
                            selectStoneSp = iconSp
                        end
                    end
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        allStoneTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(selectBg:getContentSize().width-10,selectBg:getContentSize().height-70),nil)
        allStoneTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        allStoneTv:setAnchorPoint(ccp(0,0))
        allStoneTv:setPosition(ccp(5,8))
        allStoneTv:setMaxDisToBottomOrTop(80)
        layer:addChild(allStoneTv,2)
    end

    local tabFontTb = { getlocal("local_war_alliance_feat_all"),1,2,3,4,5,6 }
    local stoneTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(stoneTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.stoneTabIdx=tabIdx
            else
                v:setEnabled(true)
            end
        end
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local tabArray = CCArray:create()
    local tabNum = SizeOfTable(tabFontTb)
    local tabWidth = 83
    local tabScaleX = tabWidth/77
    local tabScaleY = 0.94
    for k,v in pairs(tabFontTb) do
        local tabItem = CCMenuItemImage:create("alien_stone_tab.png", "alien_stone_tab_down.png","alien_stone_tab_down.png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(ccp(85/2+(k-1)*85+1,selectBg:getContentSize().height-tabItem:getContentSize().height*tabScaleY/2))
        tabItem:setTag(k+10)
        tabItem:setEnabled(true)
        tabItem:setScaleX(tabScaleX)
        tabItem:setScaleY(tabScaleY)
        tabArray:addObject(tabItem)

        local lb
        if k==1 then
            lb=GetTTFLabelWrap(v,23,CCSizeMake(tabItem:getContentSize().width-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
            lb:setTag(31)
            tabItem:addChild(lb,1)
        else
            local colorSp = CCSprite:createWithSpriteFrameName("alien_stone_small_icon_"..v..".png")
            colorSp:setPosition(getCenterPoint(tabItem))
            colorSp:setScaleX(1/tabScaleX)
            colorSp:setScaleY(1/tabScaleY)
            tabItem:addChild(colorSp)
        end

        stoneTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    selectBg:addChild(tabMenu,1)

    onClickTab(self.stoneTabIdx+10)
end

function acBsjzzzStoneSelectDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneImage.pvr.ccz")
    self.stoneList = nil
    self.titleLb = nil
    self.bgSize = nil
    self.selectItem = nil
    self.tv = nil
    self.stoneTabIdx = nil
    self.showStoneIdx = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end


