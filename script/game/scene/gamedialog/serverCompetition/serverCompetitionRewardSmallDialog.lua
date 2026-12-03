-- 跨服大比拼 显示积分奖励小面板
serverCompetitionRewardSmallDialog=smallDialog:new()
function serverCompetitionRewardSmallDialog:new(loadPlist)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 560
    nc.dialogHeight = 320

    return nc
end

function serverCompetitionRewardSmallDialog:init(layerNum,rewardTb,btnInfoTb,titleStr,descStr)

    self.layerNum=layerNum
        
    if descStr then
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

    local titleFontSize,titleFontColor = 24,ccc3(183,247,255)

    local titleLb=GetTTFLabel(titleStr or getlocal("shanBattleReward_tab1"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-22.5))
    dialogBg:addChild(titleLb)

    local bgHeight = self.dialogHeight-85-70
    if descStr then
        bgHeight = bgHeight - 70
    end
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-20,bgHeight))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    dialogBg:addChild(blackBg)

    if descStr then
        local descLb=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(self.dialogWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(self.dialogWidth/2,blackBg:getPositionY()-blackBg:getContentSize().height-32)
        dialogBg:addChild(descLb)
    end
    
    local cellWidth,cellHeight = 125,110
    local cellNum = SizeOfTable(rewardTb)
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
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
            local iconSp = G_getItemIcon(rewardTb[idx+1],100,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true,100,20,true,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-10,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(5,(blackBg:getContentSize().height-cellHeight)/2)
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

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
            local btnItem=GetButtonItem6("newUI_btn2.png",btnHandler,v.name,G_getLS(20, 16))
            btnItem:setAnchorPoint(ccp(0.5,0.5))
            -- btnItem:setScale(0.7)
            btnItem:setPosition(btnPosXTb[k],55)
            btnMenu:addChild(btnItem)
            if v.click==false then
                btnItem:setEnabled(false)
            end
        end
        btnMenu:setTouchPriority(-(layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        dialogBg:addChild(btnMenu,1)
    end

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

function serverCompetitionRewardSmallDialog:dispose()
    self.dialogWidth = 500
    self.dialogHeight = 300
    self = nil
end




