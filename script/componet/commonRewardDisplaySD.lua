-- 通用的展示奖励的小面板
commonRewardDisplaySD=smallDialog:new()
function commonRewardDisplaySD:new(height)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = height or 550

    return nc
end

function commonRewardDisplaySD:init(layerNum,rewardTb,btnInfoTb,titleStr,bottomDesc,topDesc,params)

    self.layerNum=layerNum
    self.params = params
        
    if bottomDesc then
        self.dialogHeight = self.dialogHeight + 55
    end
    if topDesc then
        self.dialogHeight = self.dialogHeight + 55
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setAnchorPoint(ccp(0.5,0.5))
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(titleStr or getlocal("shanBattleReward_tab1"),G_t4)
    titleLb:setColor(G_ColorWhite)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-22.5))
    dialogBg:addChild(titleLb)

    local topDescHeight = 0
    if topDesc then
        topDescHeight = G_getLS(70,100)
    end 
    local bgHeight = self.dialogHeight-15-50-topDescHeight
    if btnInfoTb then
        bgHeight = bgHeight - 70
    end
    if bottomDesc then
        bgHeight = bgHeight - G_getLS(70,100)
    end
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-20,bgHeight))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55-topDescHeight))
    dialogBg:addChild(blackBg)

    if topDesc then
        local lType = kCCTextAlignmentLeft
        if params and params.lType then
            lType = params.lType
        end
        local descLb=GetTTFLabelWrap(topDesc,G_getLS(20,16),CCSizeMake(self.dialogWidth-50,0),lType,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(25,self.dialogHeight-55-27.5)
        dialogBg:addChild(descLb)
    end

    if bottomDesc then
        local descLb=GetTTFLabelWrap(bottomDesc,G_getLS(20,16),CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(self.dialogWidth/2,blackBg:getPositionY()-blackBg:getContentSize().height-32)
        dialogBg:addChild(descLb)
    end
    
    local cellWidth,cellHeight = blackBg:getContentSize().width, self.params.cellHeight or 180
    local oneRowNum = self.params.orn or 4
    local cellNum = math.ceil(SizeOfTable(rewardTb)/oneRowNum)
    local posXTb = G_getIconSequencePosx(1,122,22,oneRowNum)
    local listTv
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            for i=1,oneRowNum do
                local cellIdx = idx*oneRowNum + i
                local cellData = rewardTb[cellIdx]
                if cellData then
                    local hideNum = true
                    if self.params and self.params.showNum == true then
                        hideNum = false
                    end
                    local showFangDaJing, touchPriority = G_checkItemIsShowFdj(cellData)
                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[i],cellHeight-6), 100, cellData, {anchorCcp=ccp(0,1),touchNum=touchPriority, isShowNum=(cellData.num>0), showFdj=showFangDaJing, isHideInfoPanelNum=hideNum, numSize=20,callFun=nil})

                    if self.params.showName == true or self.params.armyUniformFlag==1 then
                        local nameLb = GetTTFLabelWrap(cellData.name,G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0.5,1))
                        nameLb:setPosition(iconSp:getPositionX()+50,iconSp:getPositionY()-100-5)
                        cell:addChild(nameLb)
                    end

                    if self.params.armyUniformFlag==1 then
                        if cellData.num > 0 then

                            local mustBg = CCSprite:createWithSpriteFrameName("aum_attColorBg2.png")
                            mustBg:setAnchorPoint(ccp(0,1))
                            mustBg:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                            local mustScaleX = 110/mustBg:getContentSize().width
                            mustBg:setScaleX(mustScaleX)
                            local mustScaleY = (mustBg:getContentSize().height+8)/mustBg:getContentSize().height
                            mustBg:setScaleY(mustScaleY)
                            cell:addChild(mustBg)

                            local mustLb=GetTTFLabelWrap(getlocal("ac_qhpd_lb1"),G_getLS(20,16),CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                            mustLb:setAnchorPoint(ccp(0,0.5))
                            mustLb:setPosition(mustBg:getPositionX()+4,mustBg:getPositionY()-mustBg:getContentSize().height/2*mustScaleY)
                            cell:addChild(mustLb)
                        end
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
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,blackBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,5)
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    if cellNum <= 0 then
        G_addLb(blackBg,ccp(cellWidth*0.5,5+(blackBg:getContentSize().height-10)/2),getlocal("serverWarLocal_noData"),G_t4,{anchorCcp=ccp(0.5,0.5)})
    end

    -- 显示按钮
    if btnInfoTb then
        local btnNum = SizeOfTable(btnInfoTb)
        local btnPosXTb = G_getIconSequencePosx(2,self.dialogWidth/btnNum,self.dialogWidth/2,btnNum) 
        local btnMenu=CCMenu:create()
        for k,v in pairs(btnInfoTb) do
            local function btnHandler()
                PlayEffect(audioCfg.mouseClick)
                if v.handler then
                    v.handler()
                end
                self:close()
            end
            local btnItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",btnHandler,nil,v.name,G_getLS(20,16))
            btnItem:setAnchorPoint(ccp(0.5,0.5))
            btnItem:setPosition(btnPosXTb[k],40)
            btnMenu:addChild(btnItem)
            if v.click==false then
                btnItem:setEnabled(false)
            end
        end
        btnMenu:setTouchPriority(-(layerNum-1)*20-6)
        btnMenu:setPosition(ccp(0,0))
        dialogBg:addChild(btnMenu,1)
    end

    -- 屏蔽层
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    topForbidBg:setTouchPriority(-(layerNum-1)*20-5)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,0))
    topForbidBg:setPosition(self.dialogWidth/2,blackBg:getPositionY())
    self.bgLayer:addChild(topForbidBg)

    local bottomForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    bottomForbidBg:setTouchPriority(-(layerNum-1)*20-5)
    bottomForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidBg:setVisible(false)
    bottomForbidBg:setAnchorPoint(ccp(0.5,1))
    bottomForbidBg:setPosition(self.dialogWidth/2,blackBg:getPositionY()-blackBg:getContentSize().height)
    self.bgLayer:addChild(bottomForbidBg)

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

function commonRewardDisplaySD:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil
end




