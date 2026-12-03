acFlzbRewardDialog = smallDialog:new()

function acFlzbRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acXygj/acXygjImage")
    return nc
end

function acFlzbRewardDialog:init(layerNum, dialogSize, acDialog, titles, reward1, reward2)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.titles = titles
    self.reward1 = reward1
    self.reward2 = reward2

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_ryml_tab1"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)
    self:initContent()
    return self.dialogLayer
end

function acFlzbRewardDialog:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 100
    local otherH = 60
    for i = 1, 2, 1 do
        local rData = self:getRewardData(i)
        if SizeOfTable(rData) > 0 then
            local lineNum = math.ceil(SizeOfTable(rData)/self.eachLineNum)
            local eachH = lineNum*eachLineH + otherH
            table.insert(bkgHTb, eachH-10)

            cellH = cellH + eachH
        end 
    end
    return cellH, bkgHTb
end

function acFlzbRewardDialog:initContent()
    self.bgSize = CCSizeMake(540, 500)
	self.tv = nil

    self.eachLineNum = 5
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()
end

function acFlzbRewardDialog:initRewardInfo()

    local tvY = 30
    local tvH = self.bgSize.height - 50 - 10 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)

end

function acFlzbRewardDialog:getRewardData(groupIndex)
    if groupIndex == 1 then
        return self.reward1
    end
    return self.reward2
end

function acFlzbRewardDialog:eventHandler(handler,fn,idx,cel)
    local iconH = 100
    local strArr = self.titles

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.bgSize.width, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        for i = 1, 2, 1 do
            local bkgH = self.bkgHTb[i]
            local bgPic, titleBgPic
            if i == 1 then
                bgPic, titleBgPic = "acXygj_rwdBg2.png", "acXygj_rwdTitle2.png"
            else
                bgPic, titleBgPic = "newUI_bkg9.png", "newUI_titleBkg3.png"
            end
            local rBg = G_addScale9Sp(cell, ccp(self.bgSize.width/2, bgY), bgPic, CCRect(15, 15, 1, 1), CCSizeMake(524, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, bkgH), titleBgPic, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
            G_addLb(titleBg, getCenterPoint(titleBg), strArr[i], G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            -- 奖励展示
            local showTb = self:getRewardData(i)
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=20
            local itemWidth = 80
            local sx = 20
            local posY = bkgH - 50 - itemWidth/2

            for j = 1, lineNum, 1 do
                for ii = 1, self.eachLineNum, 1 do
                    local rIndex = (j-1)*self.eachLineNum+ii
                    if showTb[rIndex] then
                        local rewardData = showTb[rIndex]
                        local posX = sx + (ii-1)*(itemWidth + midW1)
                        G_addItem(rBg, self.layerNum, ccp(posX,posY), 85, showTb[rIndex], {touchNum=3,isShowNum=true,anchorCcp=ccp(0,0.5),childNum=1})
                    end
                end
                posY = posY - iconH
            end
            bgY = bgY - bkgH - 10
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

function acFlzbRewardDialog:dispose()
    G_rp("public/acXygj/acXygjImage")
end