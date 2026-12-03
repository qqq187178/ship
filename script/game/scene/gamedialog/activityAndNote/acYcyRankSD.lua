
-- 云春游 排行榜
acYcyRankSD=smallDialog:new()
function acYcyRankSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = 750

    G_ap("public/achglx/acHglx2")
    return nc
end

function acYcyRankSD:init(layerNum,parent,rankList)

    self.layerNum=layerNum
    self.parent = parent
    self.rankList = rankList
    self.vo = acYcyVoApi:getAcVo()
    self.cTitle = "acYcy_colorUse"
    if self.vo and self.vo.version and self.vo.version == 6 then
        self.cTitle = "acYcy_colorUse_v6"
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(self.dialogWidth-30,self.dialogHeight-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("mainRank"),G_t4)
    titleLb:setColor(G_ColorWhite)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()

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

function acYcyRankSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-20-60))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60))
    self.bgLayer:addChild(self.blackBg)

    local cellWidth = self.blackBg:getContentSize().width-6
    local cellHeight = 115
    local cellNum = SizeOfTable(self.rankList)
    
    if cellNum>0 then
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg1.png",CCRect(19, 19, 2, 2),function()end)
                backSprite:setContentSize(CCSize(cellWidth-20,cellHeight-5))
                backSprite:setAnchorPoint(ccp(0.5,0.5))
                backSprite:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(backSprite)

                local bgWidth = backSprite:getContentSize().width
                local bgHeight = backSprite:getContentSize().height

                local cellIdx = idx+1
                local cellData = self.rankList[cellIdx]

                local rankBg = CCSprite:createWithSpriteFrameName("ac_hglx_rank"..(cellIdx>3 and 4 or cellIdx)..".png")
                if cellIdx < 4 then
                    rankBg:setAnchorPoint(ccp(0,1))
                    rankBg:setPosition(2,bgHeight-0.5)
                else
                    rankBg:setAnchorPoint(ccp(0.5,0.5))
                    rankBg:setPosition(47,bgHeight/2)
                end
                backSprite:addChild(rankBg)

                if cellIdx > 3 then
                    local rankLb = GetTTFLabel(cellIdx,20)
                    rankLb:setAnchorPoint(ccp(0.5,0.5))
                    rankLb:setPosition(G_getW(rankBg)/2,32)
                    rankBg:addChild(rankLb)
                end

                local params = {}
                params.posX = 100
                params.posY = bgHeight/2+45
                params.headWidth = 80
                params.parent = backSprite
                params.pic = cellData[3]
                params.border = cellData[5]==nil and "" or cellData[5]
                params.add = cellData[6]==nil and "" or cellData[6]
                local photoBgSp = G_addPhotoCommon(params)

                local nameLb = GetTTFLabelWrap(cellData[1],G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                nameLb:setAnchorPoint(ccp(0,0))
                nameLb:setPosition(photoBgSp:getPositionX()+photoBgSp:getContentSize().width/2*photoBgSp:getScale()+30,photoBgSp:getPositionY()+10)
                backSprite:addChild(nameLb)

                local colorUseLb = GetTTFLabelWrap(getlocal(self.cTitle,{cellData[2]}),G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                colorUseLb:setAnchorPoint(ccp(0,1))
                colorUseLb:setPosition(nameLb:getPositionX(),photoBgSp:getPositionY()-10)
                backSprite:addChild(colorUseLb)
                
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,self.blackBg:getContentSize().height-10),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(3,5))
        listTv:setMaxDisToBottomOrTop(80)
        self.blackBg:addChild(listTv)
    else
        local noCellLb = GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t4,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setAnchorPoint(ccp(0.5,0.5))
        noCellLb:setPosition(getCenterPoint(self.blackBg))
        self.blackBg:addChild(noCellLb)
    end
end

function acYcyRankSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/achglx/acHglx2")
end




