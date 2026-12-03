-- 战舰涂装 第一页
newBoatSkinDialogTab1={}


function newBoatSkinDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectType = nil
    nc.selectColor = nil
    nc.selectSkin = nil

    nc.typeSelectSpTb = {}
    nc.colorSelectSpTb = {}
    nc.skinSelectSpTb = {}

    nc.canTick = false

    nc.plistTb = {}
    
    -- 调试工具开关
    nc.enableDebugTool = true
    
    nc.debugTool = nil

    spriteController:addPlist("public/boatRace/boatSkin/boatSkinImage1.plist")
    spriteController:addTexture("public/boatRace/boatSkin/boatSkinImage1.pvr.ccz")

    spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")


	return nc
end

function newBoatSkinDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    -- 第一层 选择舰队类型
	self:initTypeTv()
    -- 第二层 选择舰队颜色（几级船）
    self:initSelectColorContent()
    -- 第三层 选择涂装
    self:initSkinTv()
    -- 显示皮肤加成
    self:initSelectSkinContent()
    
   
	return self.bgLayer
end

function newBoatSkinDialogTab1:formatData()
    self.boatList = boatSkinVoApi:getShipList()
    self.typeTvNum = 0
    self.typeList = {}
    for k,v in pairs(self.boatList) do
        for kk,vv in pairs(v) do
            self.typeTvNum = self.typeTvNum + 1
            self.typeList[self.typeTvNum] = kk
        end
    end
    local function sortAsc(a, b)
        return a<b
    end
    table.sort(self.typeList,sortAsc)
end

function newBoatSkinDialogTab1:getColorList(typeId)
    if typeId==nil then
        do return {} end
    end
    local retTb = {}
    local tmp = nil
    if typeId<10 then
        tmp = self.boatList[1][typeId]
    else
        tmp = self.boatList[2][typeId]
    end
    for k,v in pairs(tmp) do
        table.insert(retTb,{color=k,key=v})
    end
    local function sortAsc(a, b)
        return a.color<b.color
    end
    table.sort(retTb,sortAsc)
    return retTb
end

function newBoatSkinDialogTab1:getSelectFleetKey()
    if self.colorList and self.colorList[self.selectColor] then
        return self.colorList[self.selectColor].key
    end
end

function newBoatSkinDialogTab1:formatSkinData()
    local fleetKey = self:getSelectFleetKey()
    self.skinList = boatSkinVoApi:getFleetAllSkin(fleetKey)
    self.skinNum = #self.skinList
    local skinId = boatSkinVoApi:getInUseSkinOfFleet(fleetKey)
    if self.selectSkin and self.selectSkin>0 then
    else
        self.selectSkin = 1
        for k,v in pairs(self.skinList) do
            if skinId==v then
                self.selectSkin = k
                do break end
            end
        end
    end
end

function newBoatSkinDialogTab1:initTypeTv()
    local topF = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 79), "new_boatSkin_top_sc9.png", CCRect(320, 20, 1, 1), CCSizeMake(G_SW, 187), {anchorCcp=ccp(0.5, 1)})
    -- 初始化数据
    self:formatData()

	local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.typeTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-94,100),nil)
    self.typeTv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.typeTv:setPosition(47,G_VisibleSizeHeight-265)
    self.bgLayer:addChild(self.typeTv,3)
    self.typeTv:setMaxDisToBottomOrTop(50)

    local leftSp = CCSprite:createWithSpriteFrameName("new_acc_left_btn.png")
    leftSp:setAnchorPoint(ccp(0.5,0.5))
    leftSp:setPosition(leftSp:getContentSize().width/2,self.typeTv:getPositionY()+50)
    self.bgLayer:addChild(leftSp,2)

    local rightSp = CCSprite:createWithSpriteFrameName("new_acc_left_btn.png")
    rightSp:setAnchorPoint(ccp(0.5,0.5))
    rightSp:setPosition(G_VisibleSizeWidth-leftSp:getContentSize().width/2,leftSp:getPositionY())
    rightSp:setFlipX(true)
    self.bgLayer:addChild(rightSp,2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/boatRace/boatSkin/boatSkin_skinDisBg_new.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_SH - 79)
    self.bgLayer:addChild(topBg)
end

-- 用于选择舰队种类的
function newBoatSkinDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.typeTvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(116,100)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local cellWidth = 116
        local cellHeight = 100

        local cellIdx = idx + 1
        local typeId = self.typeList[cellIdx]
        if self.selectType==nil then
            self.selectType = cellIdx
        end
        local function clickType(p1,p2,tag)
            if self.typeTv and self.typeTv:getScrollEnable() == true and self.typeTv:getIsScrolled() == false then
                if self.selectType~=tag then
                    if self.typeSelectSpTb[self.selectType] then
                        self.typeSelectSpTb[self.selectType]:setVisible(false)
                    end
                    self.selectType = tag
                    self:selectTypeHandler() -- todo
                end
            end
        end

        local bgPic = "new_boatSkin_typeBg1.png"
        local selectPic = "new_boatSkin_typeSelect1.png"
        if typeId>8 then
            bgPic = "new_boatSkin_typeBg2.png"
            selectPic = "new_boatSkin_typeSelect2.png"
        end

        local bgSp = LuaCCSprite:createWithSpriteFrameName(bgPic,clickType)
        bgSp:setAnchorPoint(ccp(0.5,0.5))
        bgSp:setPosition(cellWidth/2,cellHeight/2)
        bgSp:setTouchPriority(-(self.layerNum-1)*20-6)
        bgSp:setTag(cellIdx)
        cell:addChild(bgSp,1)

        local selectSp = CCSprite:createWithSpriteFrameName(selectPic)
        selectSp:setAnchorPoint(ccp(0.5,0.5))
        selectSp:setPosition(getCenterPoint(bgSp))
        if self.selectType~=cellIdx then
            selectSp:setVisible(false)
        end
        bgSp:addChild(selectSp,1)
        self.typeSelectSpTb[cellIdx] = selectSp

        local bgWidth = bgSp:getContentSize().width
        local bgHeight = bgSp:getContentSize().height

        local typeIconSp = CCSprite:createWithSpriteFrameName(boatSkinVoApi:getTypeShowPic(typeId))
        typeIconSp:setAnchorPoint(ccp(0.5,0.5))
        typeIconSp:setPosition(getCenterPoint(bgSp))
        typeIconSp:setScale(95/typeIconSp:getContentSize().width)
        bgSp:addChild(typeIconSp,2)
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function newBoatSkinDialogTab1:initSelectColorContent()

    if self.selectColorBg~=nil then
        self.selectColorBg:removeFromParentAndCleanup(true)
        self.selectColorBg = nil
    end

    self.colorList = self:getColorList(self.typeList[self.selectType])

    local bgWidth = 200
    local bgHeight = 300

    self.selectColorBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    self.selectColorBg:setContentSize(CCSizeMake(bgWidth,bgHeight))
    self.selectColorBg:setAnchorPoint(ccp(0,0))
    self.selectColorBg:setPosition(0,G_VisibleSizeHeight-600)
    self.selectColorBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.selectColorBg:setOpacity(0)
    self.bgLayer:addChild(self.selectColorBg,3)

    local function clickColor(p1,p2,tag)
        if self.selectColor~=tag then
            if self.colorSelectSpTb[self.selectColor] then
                self.colorSelectSpTb[self.selectColor]:setVisible(false)
                if self.colorSelectSpTb[self.selectColor].blackOne then
                    self.colorSelectSpTb[self.selectColor].blackOne:setVisible(true)
                end
            end
            self.selectColor = tag
            self:selectColorHandler()
        end
    end
    local cellHeight = 91
    self.colorSelectSpTb={}
    self.colorTvW=bgWidth
    self.colorTvH=cellHeight
    self.colorTvLen=#self.colorList
    local function callFun(cell,idx,cellH)
        self:colorTvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.colorTv = G_addTv(self.selectColorBg, ccp(5,5), self.layerNum, CCSizeMake(self.colorTvW, bgHeight), callFun, callFun2, self.colorTvH, self.colorTvLen,{touchNum=5})
    clickColor(p1,p2,#self.colorList)
    if self.colorTvLen > 3 then
        self.colorTv:recoverToRecordPoint(ccp(0,-4))
    end
    -- for k,v in pairs(self.colorList) do
    --     local colorBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickColor)
    --     colorBgSp:setContentSize(CCSizeMake(bgWidth,cellHeight))
    --     colorBgSp:setAnchorPoint(ccp(0,1))
    --     colorBgSp:setPosition(0,bgHeight-(k-1)*cellHeight)
    --     colorBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
    --     colorBgSp:setOpacity(0)
    --     colorBgSp:setTag(k)
    --     self.selectColorBg:addChild(colorBgSp)

    --     local selectColorBgSp = CCSprite:createWithSpriteFrameName("boatSkin_colorBg1_new.png")
    --     selectColorBgSp:setAnchorPoint(ccp(0,0))
    --     selectColorBgSp:setPosition(0,0)
    --     colorBgSp:addChild(selectColorBgSp,1)

    --     local selectColorSp = CCSprite:createWithSpriteFrameName("boatSkin_colorBg2_new.png")
    --     selectColorSp:setAnchorPoint(ccp(0,0))
    --     selectColorSp:setPosition(0,0)
    --     selectColorSp:setVisible(false)
    --     colorBgSp:addChild(selectColorSp,1)
    --     self.colorSelectSpTb[k] = selectColorSp
    --     self.colorSelectSpTb[k].blackOne = selectColorBgSp

    --     if k==1 then
    --         self.selectColor = k
    --         selectColorSp:setVisible(true)
    --         selectColorBgSp:setVisible(false)
    --     end
    --     local fleetCfg = G_getFleetCfgByKey(v.key)
    --     local fleetNameLb = GetTTFLabelWrap(getlocal(fleetCfg.name),16,CCSizeMake(selectColorBgSp:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    --     fleetNameLb:setAnchorPoint(ccp(0,0))
    --     fleetNameLb:setPosition(8,2)
    --     fleetNameLb:setColor(G_ColorWhite)
    --     colorBgSp:addChild(fleetNameLb,2)

    --     local fleetIconSp = CCSprite:createWithSpriteFrameName(fleetCfg.icon)
    --     fleetIconSp:setAnchorPoint(ccp(0,0))
    --     fleetIconSp:setPosition(fleetNameLb:getPositionX(),fleetNameLb:getPositionY()+fleetNameLb:getContentSize().height+3)
    --     fleetIconSp:setScale(50/fleetIconSp:getContentSize().height)
    --     colorBgSp:addChild(fleetIconSp,2)
    -- end
end

function newBoatSkinDialogTab1:colorTvHandler(cell,idx,cellH)
    local index = idx + 1
    local fCfg = self.colorList[index]

    if fCfg then
        local bgWidth = 200
        local function clickColor()
            local tag = idx + 1
            if self.selectColor~=tag then
                if self.colorSelectSpTb[self.selectColor] then
                    self.colorSelectSpTb[self.selectColor]:setVisible(false)
                    if self.colorSelectSpTb[self.selectColor].blackOne then
                        self.colorSelectSpTb[self.selectColor].blackOne:setVisible(true)
                    end
                end
                self.selectColor = tag
                self:selectColorHandler()
            end
        end

        local colorBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickColor)
        colorBgSp:setContentSize(CCSizeMake(bgWidth,cellH))
        colorBgSp:setAnchorPoint(ccp(0,1))
        colorBgSp:setPosition(0,cellH)
        colorBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
        colorBgSp:setOpacity(0)
        colorBgSp:setTag(index)
        cell:addChild(colorBgSp)

        local selectColorBgSp = CCSprite:createWithSpriteFrameName("new_boatSkin_colorBg1.png")
        selectColorBgSp:setAnchorPoint(ccp(0,0))
        selectColorBgSp:setPosition(0,0)
        colorBgSp:addChild(selectColorBgSp,1)

        local selectColorSp = CCSprite:createWithSpriteFrameName("new_boatSkin_colorBg2.png")
        selectColorSp:setAnchorPoint(ccp(0,0))
        selectColorSp:setPosition(0,0)
        selectColorSp:setVisible(false)
        colorBgSp:addChild(selectColorSp,1)
        self.colorSelectSpTb[index] = selectColorSp
        self.colorSelectSpTb[index].blackOne = selectColorBgSp

        local fleetCfg = G_getFleetCfgByKey(fCfg.key)
        local fleetNameLb = GetTTFLabelWrap(getlocal(fleetCfg.name),16,CCSizeMake(selectColorBgSp:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        fleetNameLb:setAnchorPoint(ccp(0,0))
        fleetNameLb:setPosition(8,2)
        fleetNameLb:setColor(G_ColorWhite)
        colorBgSp:addChild(fleetNameLb,2)

        local fleetIconSp = CCSprite:createWithSpriteFrameName(fleetCfg.icon)
        fleetIconSp:setAnchorPoint(ccp(0,0))
        fleetIconSp:setPosition(fleetNameLb:getPositionX(),fleetNameLb:getPositionY()+fleetNameLb:getContentSize().height+3)
        fleetIconSp:setScale(50/fleetIconSp:getContentSize().height)
        colorBgSp:addChild(fleetIconSp,2)
    end
    
end

function newBoatSkinDialogTab1:initSkinTv()

    self:formatSkinData()
    self.skinCellHeight = G_getLS(135,155)
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,self.skinCellHeight))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(G_VisibleSizeWidth/2,G_getLS(G_VisibleSizeHeight-810,G_VisibleSizeHeight-825))
    self.bgLayer:addChild(backSprie,1)
    backSprie:setOpacity(0)

    G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth/2,G_getLS(G_VisibleSizeHeight-810,G_VisibleSizeHeight-825) + self.skinCellHeight),"new_boatSkin_bottom.png",{anchorCcp=ccp(0.5,1)})

    local leftSp = CCSprite:createWithSpriteFrameName("new_acc_left_btn.png")
    leftSp:setAnchorPoint(ccp(0.5,0.5))
    leftSp:setPosition(leftSp:getContentSize().width/2,backSprie:getPositionY()+backSprie:getContentSize().height/2)
    self.bgLayer:addChild(leftSp,2)

    local rightSp = CCSprite:createWithSpriteFrameName("new_acc_left_btn.png")
    rightSp:setAnchorPoint(ccp(0.5,0.5))
    rightSp:setPosition(G_VisibleSizeWidth-leftSp:getContentSize().width/2,leftSp:getPositionY())
    rightSp:setFlipX(true)
    self.bgLayer:addChild(rightSp,2)

    local function tvCallBack1(...)
        return self:eventHandler1(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack1)
    self.skinTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-94,backSprie:getContentSize().height),nil)
    self.skinTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.skinTv:setPosition(47,backSprie:getPositionY())
    self.bgLayer:addChild(self.skinTv,3)
    self.skinTv:setMaxDisToBottomOrTop(50)
end

-- 用于选择皮肤的
function newBoatSkinDialogTab1:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return (self.skinNum + 1)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(105,self.skinCellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = 105
        local cellHeight = self.skinCellHeight

        local function clickSkin(p1,p2,tag)
            if self.skinTv and self.skinTv:getScrollEnable() == true and self.skinTv:getIsScrolled() == false then
                if tag>0 then
                    if self.selectSkin~=tag then
                        if self.skinSelectSpTb[self.selectSkin] then
                            self.skinSelectSpTb[self.selectSkin]:setVisible(false)
                        end
                        self.selectSkin = tag
                        self:selectSkinHandler()
                    end
                else
                    local fleetKey = self:getSelectFleetKey()
                    local nowFlag = boatSkinVoApi:checkHideSkin(fleetKey)
                    local function confirm()
                        local function requestCallBack(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                self:refreshSkinTv()
                                self:initSelectSkinContent()
                                boatSkinVoApi:refreshFleetSkinShow(fleetKey)
                            end
                        end
                        socketHelper:boatSkinHide(requestCallBack,fleetKey,nowFlag==1 and 0 or 1)
                    end
                    if nowFlag==1 then
                        confirm()
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatSkin_hideSkinPrompt",{G_getFleetName(fleetKey)}),nil,self.layerNum+1)
                    end
                end
            end
        end

        local skinId = self.skinList[idx]
        local fleetKey = self:getSelectFleetKey()
        local iconPic = "boatSkin_noSkin.png"
        if idx~=0 then
            iconPic = boatSkinVoApi:getFleetPicWithSkin(4,fleetKey,skinId,true)
        end
        local iconHeight = 80
        local skinIconSp = LuaCCSprite:createWithSpriteFrameName(iconPic,clickSkin)
        skinIconSp:setAnchorPoint(ccp(0.5,1))
        skinIconSp:setPosition(cellWidth/2,cellHeight-15)
        skinIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        skinIconSp:setTag(idx)
        skinIconSp:setScale(iconHeight/skinIconSp:getContentSize().height)
        cell:addChild(skinIconSp)

        local str = getlocal("boatSkin_name_0")
        local skinStatus
        if idx>0 then
            local selectSkinSp = CCSprite:createWithSpriteFrameName("new_boatSkin_skinSelect.png")
            selectSkinSp:setAnchorPoint(ccp(0.5,0.5))
            selectSkinSp:setPosition(skinIconSp:getPositionX(),skinIconSp:getPositionY()-skinIconSp:getContentSize().height/2*skinIconSp:getScale())
            cell:addChild(selectSkinSp,1)
            if self.selectSkin~=idx then
                selectSkinSp:setVisible(false)
            end
            selectSkinSp:setScale((iconHeight+7)/selectSkinSp:getContentSize().height)
            self.skinSelectSpTb[idx] = selectSkinSp

            local equipedFlagSp = CCSprite:createWithSpriteFrameName("medal_equipedIcon.png")
            equipedFlagSp:setAnchorPoint(ccp(0,1))
            equipedFlagSp:setPosition(skinIconSp:getPositionX()-skinIconSp:getContentSize().width/2*skinIconSp:getScale()+5,skinIconSp:getPositionY()-5)
            cell:addChild(equipedFlagSp)
            if boatSkinVoApi:getInUseSkinOfFleet(self:getSelectFleetKey())~=skinId then
                equipedFlagSp:setVisible(false)
            end

            str,skinStatus = boatSkinVoApi:getSkinStatuStr(skinId)
        else
            if boatSkinVoApi:checkHideSkin(self:getSelectFleetKey())==1 then
                local equipedFlagSp = CCSprite:createWithSpriteFrameName("new_ship_skin_ok.png")
                equipedFlagSp:setAnchorPoint(ccp(1,0))
                equipedFlagSp:setPosition(skinIconSp:getPositionX()+skinIconSp:getContentSize().width/2*skinIconSp:getScale(),skinIconSp:getPositionY()-skinIconSp:getContentSize().height*skinIconSp:getScale())
                cell:addChild(equipedFlagSp)
            end
        end

        local leftTimeLb = GetTTFLabelWrap(str,G_getLS(20,15),CCSizeMake(cellWidth-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        leftTimeLb:setAnchorPoint(ccp(0.5,1))
        local leftLbPosY = skinIconSp:getPositionY()-skinIconSp:getContentSize().height*skinIconSp:getScale()
        leftTimeLb:setPosition(skinIconSp:getPositionX(),G_getLS(leftLbPosY-5,leftLbPosY))
        cell:addChild(leftTimeLb)
        if skinStatus==1 then
            leftTimeLb:setColor(G_ColorRedFlower)
        end
        if skinStatus==4 then
            self.leftTimeLb = leftTimeLb
        else
            self.leftTimeLb = nil
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function newBoatSkinDialogTab1:initSelectSkinContent()

    local fleetKey = self:getSelectFleetKey()
    if self.plistTb[fleetKey]==nil and boatSkinVoApi:checkFleetHasSkin(fleetKey) == true then
        self.plistTb[fleetKey] = boatSkinVoApi:loadInfoSkinPlist(fleetKey)
    end

    if self.effectPlist then
      spriteController:removePlist(self.effectPlist.plist)
      spriteController:removeTexture(self.effectPlist.png)
      self.effectPlist = nil
    end

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,2)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    if fleetKey then
        local fleetCfg = G_getFleetCfgByKey(fleetKey)
        if fleetCfg then
            local skinId = self.skinList[self.selectSkin]
            local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
            local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,fleetKey,skinId)
            local fleetBigSp = CCSprite:createWithSpriteFrameName(skinPic)
            fleetBigSp:setAnchorPoint(ccp(0.5,0.5))
            fleetBigSp:setPosition(bgWidth/2+10,bgHeight-435)  --浪费生命
            fleetBigSp:setScale(0.8)
            self.contentBg:addChild(fleetBigSp)
            local hideFlag = boatSkinVoApi:checkHideSkin(fleetKey)
            if hideFlag == nil or hideFlag~=1 then
                self.effectPlist = boatSkinVoApi:addSkinEffect(nil,3,fleetBigSp,nil,nil,skinId)
            end

            if skinId then
                local nf = G_addSp(self.contentBg,ccp(bgWidth/2,bgHeight- 265),"new_boatSkin_nf.png",{anchorCcp=ccp(0.5,1)})
                local skinNameLb = GetTTFLabelWrap(boatSkinVoApi:getSkinName(skinId),G_t5,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                skinNameLb:setAnchorPoint(ccp(0.5,1))
                skinNameLb:setPosition(G_getCx(nf),G_getH(nf)-17)
                nf:addChild(skinNameLb)

                local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
                if skinCfg.score then
                    local tjjf_f = G_addSp(self.contentBg,ccp(bgWidth,bgHeight-563),"new_boatSkin_tjjf_f.png",{anchorCcp=ccp(1,1)})
                    local pointLb = GetTTFLabelWrap(getlocal("boatSkin_skinScore",{skinCfg.score}),G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                    pointLb:setAnchorPoint(ccp(1,0.5))
                    pointLb:setPosition(G_getW(tjjf_f)-13,G_getH(tjjf_f) / 2)
                    tjjf_f:addChild(pointLb)
                end
            end

            local leftTimeStr,skinStatus = "",0
            if skinId then
                leftTimeStr,skinStatus = boatSkinVoApi:getSkinStatuStr(skinId)
                if skinStatus~=4 then
                    leftTimeStr = ""
                end
            end

            local function activeSkinHand()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if boatSkinVoApi:checkNeedActive(skinId)==false then -- 只能激活限时涂装
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatSkin_statusPrompt1"),28)
                    do return end
                end
                local function closeCallBack()
                    self:refreshSkinShow()
                end
                boatSkinVoApi:showActiveSmallDialog(self.layerNum+1,self,closeCallBack,skinId)
            end
            local activeBtnStr = getlocal("activation")
            if skinCfg and skinCfg.condition~=3 and (skinStatus==1 or skinStatus==2) then
                activeBtnStr = getlocal("boatSkin_status"..skinStatus)
            end
            local activeItem = GetButtonItem("new_aD_small_btn.png","new_aD_small_btn.png","new_aD_small_btn.png",activeSkinHand,nil,activeBtnStr,G_getLS(20,16))
            activeItem:setAnchorPoint(ccp(1,1))
            activeItem:setPosition(bgWidth/2-35,bgHeight-610)

            local function useSkinHand()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if skinStatus==1 or skinStatus==3 then -- 只能使用永久涂装和激活中的限时涂装
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatSkin_useSkinPrompt"..skinStatus),28)
                    do return end
                end
                local function useCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        self:refreshSkinShow()
                        boatSkinVoApi:refreshFleetSkinShow(fleetKey)
                    end
                end
                socketHelper:boatSkinEquip(useCallBack,fleetKey,skinId)
            end
            local useItem = GetButtonItem("new_aD_btn.png","new_aD_btn.png","new_aD_btn.png",useSkinHand,nil,getlocal("use"),G_getLS(20,16))
            useItem:setAnchorPoint(ccp(0,1))
            useItem:setPosition(bgWidth/2+35,bgHeight-610)

            local btnMenu=CCMenu:createWithItem(useItem)
            btnMenu:addChild(activeItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            self.contentBg:addChild(btnMenu,1)
            
            -- 当前已使用的，不可再次点击使用
            if boatSkinVoApi:getInUseSkinOfFleet(fleetKey)==skinId then
                useItem:setEnabled(false)
            end

            if skinId==nil or skinStatus==1 or (skinCfg and skinCfg.condition~=3) then
                activeItem:setEnabled(false)
            end
            if skinStatus==1 then
                useItem:setEnabled(false)
            end

            local selectLeftTimeLb = GetTTFLabelWrap(leftTimeStr,G_getLS(20,18),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            selectLeftTimeLb:setAnchorPoint(ccp(0.5,0))
            selectLeftTimeLb:setPosition(activeItem:getPositionX()-activeItem:getContentSize().width/2,activeItem:getPositionY()+3)
            self.contentBg:addChild(selectLeftTimeLb)
            if skinStatus==1 then
                selectLeftTimeLb:setColor(G_ColorRedFlower)
            end
            if skinStatus==4 then
                self.selectLeftTimeLb = selectLeftTimeLb
            else
                self.selectLeftTimeLb = nil
            end

            self.canTick = true

            local skinAddAtt = boatSkinVoApi:getSkinAddAtt(skinId)
            if (#skinAddAtt)>0 then
                local rightBgHeight = 30
                for k,v in pairs(skinAddAtt) do
                    local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(82,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    rightBgHeight = rightBgHeight + attNameLb:getContentSize().height + 5
                end
                local rightBg = LuaCCSprite:createWithSpriteFrameName("new_boatSkin_attBg.png",function()end)
                -- rightBg:setContentSize(CCSizeMake(rightBg:getContentSize().width,rightBgHeight+15))
                rightBg:setAnchorPoint(ccp(1,1))
                rightBg:setPosition(bgWidth,bgHeight-315)
                -- rightBg:setOpacity(150)
                self.contentBg:addChild(rightBg)

                local activeLb = GetTTFLabelWrap(getlocal("boatSkin_activeSkin"),G_getLS(20,16),CCSizeMake(rightBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                activeLb:setAnchorPoint(ccp(0.5,1))
                activeLb:setPosition(rightBg:getContentSize().width/2,rightBg:getContentSize().height-13)
                rightBg:addChild(activeLb)

                local attPosY = activeLb:getPositionY()-activeLb:getContentSize().height-25
                local attNameWidth = G_getLS(rightBg:getContentSize().width/2,rightBg:getContentSize().width/2+30)
                for k,v in pairs(skinAddAtt) do
                    local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(attNameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    attNameLb:setAnchorPoint(ccp(1,1))
                    attNameLb:setPosition(rightBg:getContentSize().width/2,attPosY)
                    attNameLb:setColor(G_subTitleColor)
                    rightBg:addChild(attNameLb)

                    local attValueLb = GetTTFLabelWrap(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16),CCSizeMake(rightBg:getContentSize().width-attNameWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    attValueLb:setAnchorPoint(ccp(0,0.5))
                    attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                    attValueLb:setColor(G_ColorEquipGreen)
                    rightBg:addChild(attValueLb)

                    attPosY = attPosY - attNameLb:getContentSize().height - 5
                end
            end

            -- 属性数据 背景 复用   seMaster_new_header1
            -- local by = G_isIPad(145, 264)
            local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_seMaster_new_header1.png",CCRect(0, 52, 636, 3),function()end)
            bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,264))
            bottomBg:setAnchorPoint(ccp(0.5,0))
            local bottomBgPosY = G_isIPad(-104, 58)
            if G_isIphoneX() == true then
                bottomBgPosY = 58 + 110
            end
            bottomBg:setPosition(G_VisibleSizeWidth/2,bottomBgPosY)
            self.contentBg:addChild(bottomBg)

            local tvHeight = bottomBg:getContentSize().height

            local conditionStr = boatSkinVoApi:getConditionStr(skinId)
            if conditionStr then
                local conditionLb = GetTTFLabelWrap(conditionStr,G_t15,CCSizeMake(bottomBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                conditionLb:setAnchorPoint(ccp(0.5,0))
                conditionLb:setPosition(bottomBg:getContentSize().width/2,-25)
                bottomBg:addChild(conditionLb)

                tvHeight = tvHeight - conditionLb:getPositionY() - conditionLb:getContentSize().height - 10
            end
            --新界面会干掉
            local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
            attTitleBg:setAnchorPoint(ccp(0.5,1))
            attTitleBg:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height)
            bottomBg:addChild(attTitleBg)

            local fleetAttLb = GetTTFLabelWrap(getlocal("allianceDomain_main_add"),G_t5,CCSizeMake(bottomBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            fleetAttLb:setAnchorPoint(ccp(0.5,1))
            fleetAttLb:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height-5)
            bottomBg:addChild(fleetAttLb)

            tvHeight = tvHeight - math.max(attTitleBg:getContentSize().height,fleetAttLb:getContentSize().height) - 10
            tvHeight = 220
            local sysId = boatSkinCfg.typeList[self.typeList[self.selectType]].sysId
            local sysAttTb = boatSkinVoApi:getSkinSysAtt(sysId) -- todo
            local sysAttNum = SizeOfTable(sysAttTb)
            local usedSkinAtt = boatSkinVoApi:getSkinAddAtt(boatSkinVoApi:getInUseSkinOfFleet(fleetKey))
            local cellHeight = math.ceil(sysAttNum/2)*60
            cellHeight = 220--G_isIPad(101, 220)
            local attPosY = cellHeight - 21  --G_is5x(10,0)
            local function tvCallBack(handler, fn, idx, cel)
                if fn == "numberOfCellsInTableView" then
                    return 1
                elseif fn == "tableCellSizeForIndex" then
                    return CCSizeMake(bottomBg:getContentSize().width, cellHeight)
                elseif fn == "tableCellAtIndex" then
                    local cell = CCTableViewCell:new()
                    cell:autorelease()
                    
                    for k,v in pairs(sysAttTb) do
                        if k%4==2 then
                            local bg = G_addSp(cell,ccp(G_getW(bottomBg)/2,attPosY),"new_boatSkin_attr_f.png",{childNum = 0, anchorCcp=ccp(0.5,0.5)})
                        end

                        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(22,16),CCSizeMake(G_getLS(bottomBg:getContentSize().width/4-50,150),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        attNameLb:setAnchorPoint(ccp(0,0.5))
                        attNameLb:setPosition(((k+1)%2)*bottomBg:getContentSize().width/2 + 35,attPosY)
                        attNameLb:setColor(G_subTitleColor)
                        cell:addChild(attNameLb)


                        local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(22,16))
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
                        cell:addChild(attValueLb)

                        for kk,vv in pairs(usedSkinAtt) do
                            if vv[1]==v[1] then
                                local skinAddAttLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(vv[1],vv[2]),G_getLS(20,16))
                                skinAddAttLb:setAnchorPoint(ccp(0,0.5))
                                skinAddAttLb:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+15,attValueLb:getPositionY())
                                skinAddAttLb:setColor(G_ColorEquipGreen)
                                cell:addChild(skinAddAttLb)
                                do break end
                            end
                        end

                        if k%2==0 then
                            attPosY = attPosY -  42 --attNameLb:getContentSize().height - 28 --G_is5x(25,20)
                        end
                    end
                    return cell
                elseif fn == "ccTouchBegan" then
                    return true
                elseif fn == "ccTouchMoved" then
                elseif fn == "ccTouchEnded" then
                end
            end
            local hd = LuaEventHandler:createHandler(tvCallBack)
            local tmpTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bottomBg:getContentSize().width, tvHeight), nil)
            tmpTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
            tmpTv:setAnchorPoint(ccp(0, 0))
            tmpTv:setPosition(0, 0)
            tmpTv:setMaxDisToBottomOrTop(50)
            bottomBg:addChild(tmpTv)
        end
    end
end

function newBoatSkinDialogTab1:refreshSkinTv()
    if self.skinTv then
        self.skinTv:reloadData()
    end
end

-- 切换舰队类型处理
function newBoatSkinDialogTab1:selectTypeHandler()
    self.canTick = false
    self.selectColor = nil
    self.selectSkin = nil
    if self.typeSelectSpTb[self.selectType] then
        self.typeSelectSpTb[self.selectType]:setVisible(true)
    end
    self:initSelectColorContent()
    self:formatSkinData()
    self:refreshSkinTv()
    self:initSelectSkinContent()
end

-- 切换舰队颜色（几级船）处理
function newBoatSkinDialogTab1:selectColorHandler()
    self.canTick = false
    if self.colorSelectSpTb[self.selectColor] then
        self.colorSelectSpTb[self.selectColor]:setVisible(true)
        if self.colorSelectSpTb[self.selectColor].blackOne then
            self.colorSelectSpTb[self.selectColor].blackOne:setVisible(false)
        end
    end
    self.selectSkin = nil
    self:formatSkinData()
    self:refreshSkinTv()
    self:initSelectSkinContent()
end

function newBoatSkinDialogTab1:selectSkinHandler()
    self.canTick = false
    if self.skinSelectSpTb[self.selectSkin] then
        self.skinSelectSpTb[self.selectSkin]:setVisible(true)
    end
    self:initSelectSkinContent()
end

function newBoatSkinDialogTab1:refreshSkinShow()
    self:formatSkinData()
    self:refreshSkinTv()
    self:initSelectSkinContent()
end

function newBoatSkinDialogTab1:tick()
    if self.canTick~=true then
        do return end
    end
    if self.skinList and self.selectSkin and self.selectLeftTimeLb and self.leftTimeLb then
        local skinId = self.skinList[self.selectSkin]
        local str = boatSkinVoApi:getSkinStatuStr(skinId)
        self.selectLeftTimeLb:setString(str)
        self.leftTimeLb:setString(str)
    end
end

function newBoatSkinDialogTab1:dispose()

    -- 清理调试工具
    if self.debugTool then
        self.debugTool:dispose()
        self.debugTool = nil
    end

    if self.effectPlist then
      spriteController:removePlist(self.effectPlist.plist)
      spriteController:removeTexture(self.effectPlist.png)
      self.effectPlist = nil
    end
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.typeTv = nil

    if self.plistTb then
        for k,v in pairs(self.plistTb) do
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end

	self = nil

    spriteController:removePlist("public/boatRace/boatSkin/boatSkinImage1.plist")
    spriteController:removeTexture("public/boatRace/boatSkin/boatSkinImage1.pvr.ccz")

    spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removeTexture("public/boatRace/boatSkin/boatSkin_skinDisBg_new.jpg")
end
