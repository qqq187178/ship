dormitoryYjfjDialog = smallDialog:new()

function dormitoryYjfjDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dormitoryYjfjDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_yjfj"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-23)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("dormitory_cha.png","dormitory_cha.png","dormitory_cha.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    G_addWrapLb(self.bgLayer,ccp(280,615),getlocal("dormitory_fjts"),G_getLS(22,18),500,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlue})
    -- local initX = 100
    local initY = 550
    local colorList = {
        G_ColorWhite,
        G_PropertyColor18,
        G_PropertyColor19,
        G_PropertyColor20,
        G_PropertyColor21,
    }

    self.fjList = {0,0,0,0,0}
    self.checkedList = {}
    self.fjResult = dormitoryVoApi:getYjFjResult(self.fjList)

    for i=1,5,1 do
        G_addScale9Sp(self.bgLayer,ccp(270,initY),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,65),{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer,ccp(220,initY),getlocal("plane2_color_"..i),24,{anchorCcp=ccp(0.5,0.5),fColor = colorList[i]})
        G_addLb(self.bgLayer,ccp(340,initY),"x"..#dormitoryVoApi:getScreenedFurn(0,i,0,false),18,{anchorCcp=ccp(0.5,0.5)})
        local checkCb = function()
            if self.fjList[i] == 0 then
                self.fjList[i] = 1
                self.checkedList[i]:setVisible(true)
                self.fjResult = dormitoryVoApi:getYjFjResult(self.fjList)
                self.rewardTb:reloadData()
            else
                self.fjList[i] = 0
                self.checkedList[i]:setVisible(false)
                self.fjResult = dormitoryVoApi:getYjFjResult(self.fjList)
                self.rewardTb:reloadData()
            end
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(120,initY),"","dormitory_check.png","dormitory_check.png",checkCb,{anchorCcp=ccp(0.5,0.5)})
        self.checkedList[i] = G_addSp(self.bgLayer,ccp(120,initY),"dormitory_checked.png",{anchorCcp=ccp(0.5,0.5)})
        self.checkedList[i]:setVisible(false)

        -- initX = initX+110
        initY = initY-70
    end

    G_addScale9Sp(self.bgLayer,ccp(270,160),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,140),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(self.bgLayer,ccp(270,215),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(270,215),getlocal("dormitory_hdcl"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #self.fjResult
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(110,100)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            G_addItem(cell,self.layerNum,ccp(55,50),80,self.fjResult[idx+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd1 = LuaEventHandler:createHandler(cb1)
    self.rewardTb = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(360,100),nil)
    self.rewardTb:setAnchorPoint(ccp(0,0))
    self.rewardTb:setPosition(110,100)
    self.bgLayer:addChild(self.rewardTb,2)

    local yjfj = function()
        if #self.fjResult == 0 then
            G_showTipsDialog(getlocal("dormiotry_mykfjjj"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                self.acDialog:changeTab()
                self:close()
            end
        end
        local quality = {}
        for k,v in pairs(self.fjList) do
            if v == 1 then
                table.insert(quality,k)
            end
        end
        socketHelper:dormitory_resolve(false,quality,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("decompose"),"newUI_btn4.png","newUI_btn4.png",yjfj,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end