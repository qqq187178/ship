
-- 巅峰竞技场 贡献名单
peakArenaDonateListSD=smallDialog:new()
function peakArenaDonateListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 685

    spriteController:addPlist("public/acZlhk/acZlhkImages.plist")
    spriteController:addTexture("public/acZlhk/acZlhkImages.pvr.ccz")
    return nc
end

function peakArenaDonateListSD:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(getlocal("peakArena_donateTitle"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:initContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function peakArenaDonateListSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-155))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-100)
    self.bgLayer:addChild(self.contentBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local headStrTb = {getlocal("alienMines_rank"),getlocal("alliance_scene_button_info_name"),getlocal("alliance_contribution")}
    local posXTb = {80,250,420}

    for k=1,3 do
        local headLb = GetTTFLabelWrap(headStrTb[k],G_t4,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        headLb:setPosition(posXTb[k]+6,self.dialogHeight-75)
        self.bgLayer:addChild(headLb)
    end

    local cellWidth = bgWidth
    local cellHeight = 80
    local dataList = peakArenaVoApi:getPopularyDonateList()
    local cellNum = SizeOfTable(dataList)
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("peakArena_selfCell.png", CCRect(15, 30, 2, 2),function()end)
            backSprite:setContentSize(CCSize(cellWidth-12,cellHeight-8))
            backSprite:setAnchorPoint(ccp(0.5,0.5))
            backSprite:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(backSprite)

            local bgWidth = backSprite:getContentSize().width
            local bgHeight = backSprite:getContentSize().height

            local cellIdx = idx+1
            if cellIdx<4 then
                local rankBar = CCSprite:createWithSpriteFrameName("acZlhk_rank"..cellIdx..".png")
                rankBar:setAnchorPoint(ccp(0,0.5))
                rankBar:setPosition(0,bgHeight/2)
                backSprite:addChild(rankBar)

                local rankSp = CCSprite:createWithSpriteFrameName("top"..cellIdx..".png")
                rankSp:setPosition(posXTb[1],bgHeight/2)
                backSprite:addChild(rankSp)
            else
                local rankLb = GetTTFLabel(getlocal("rankOne",{cellIdx}),G_t5)
                rankLb:setPosition(posXTb[1],bgHeight/2)
                backSprite:addChild(rankLb)
            end

            local cellData = dataList[cellIdx]

            local nameStr = cellData[1] or ""
            local donateValue = cellData[2] or 0

            local nameLb = GetTTFLabelWrap(nameStr,G_getLS(22,18),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setPosition(posXTb[2],bgHeight/2)
            backSprite:addChild(nameLb)
            
            local donateLb = GetTTFLabelWrap(FormatNumber(donateValue),G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            donateLb:setPosition(posXTb[3],bgHeight/2)
            backSprite:addChild(donateLb)
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,bgHeight-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    self.contentBg:addChild(listTv)

    local bottomLb = GetTTFLabelWrap(getlocal("peakArena_donateTop",{peakArenaCfg.main.showRank}),G_t15,CCSizeMake(self.dialogWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    bottomLb:setPosition(self.dialogWidth/2,30)
    self.bgLayer:addChild(bottomLb)
end

function peakArenaDonateListSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/acZlhk/acZlhkImages.plist")
    spriteController:removeTexture("public/acZlhk/acZlhkImages.pvr.ccz")
end




