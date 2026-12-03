dormitoryFjDialog = smallDialog:new()

function dormitoryFjDialog:new(fid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.fid = fid
    return nc
end

function dormitoryFjDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("decompose"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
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

    G_addWrapLb(self.bgLayer,ccp(270,self.bgSize.height-100),getlocal("dormitory_fjts"),G_getLS(22,18),420,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlue})

    G_addScale9Sp(self.bgLayer,ccp(270,170),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(540,150),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(self.bgLayer,ccp(270,245),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,245),getlocal("dormitory_hdcl"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})
    self.fjResult = FormatItem(dormitoryVoApi:getFjResult(self.fid))
    local posXtb = G_getIconSequencePosx(2,110,270,#self.fjResult)
    for k,v in pairs(self.fjResult) do
        G_addItem(self.bgLayer,self.layerNum,ccp(posXtb[k],160),90,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
    -- local cb1 = function(handler,fn,idx,cel)
    --     if fn=="numberOfCellsInTableView" then
    --         return #self.fjResult
    --     elseif fn=="tableCellSizeForIndex" then
    --         local tmpSize=CCSizeMake(110,100)
    --         return tmpSize
    --     elseif fn=="tableCellAtIndex" then
    --         local cell=CCTableViewCell:new()
    --         cell:autorelease()

    --         G_addItem(cell,self.layerNum,ccp(55,50),90,self.fjResult[idx+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

    --         return cell
    --     elseif fn=="ccTouchBegan" then
    --         self.isMoved=false
    --         return true
    --     elseif fn=="ccTouchMoved" then
    --         self.isMoved=true
    --     elseif fn=="ccTouchEnded"  then
           
    --     end
    -- end
    -- local hd1 = LuaEventHandler:createHandler(cb1)
    -- self.rewardTb = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(360,100),nil)
    -- self.rewardTb:setAnchorPoint(ccp(0,0))
    -- self.rewardTb:setPosition(100,110)
    -- self.bgLayer:addChild(self.rewardTb,2)

    local fjCb = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                if self.acDialog.source == 2 or self.acDialog.source == 3 then
                    --self.state = self.acDialog.roomState["r"..self.idx]
                    self.acDialog.acDialog.list = dormitoryVoApi:getScreenedFurn(self.acDialog.acDialog.sel1,self.acDialog.acDialog.sel2,self.acDialog.acDialog.sel3)
                    self.acDialog.acDialog.maxTipLb:setString(getlocal("dormitory_rlsx",{#self.acDialog.acDialog.list,dormitoryVoApi:getFurnLimit()}))
                    local recordPoint = self.acDialog.acDialog.tv:getRecordPoint()
                    self.acDialog.acDialog.tv:reloadData()
                    self.acDialog.acDialog.tv:recoverToRecordPoint(recordPoint)
                end
                if self.acDialog.source == 4 then
                    self.acDialog.acDialog.state = self.acDialog.acDialog.acDialog.roomState["r"..self.acDialog.acDialog.idx]
                    self.acDialog.acDialog:showFurn()
                end
                if self.acDialog.source == 5 or self.acDialog.source == 6 then
                    self.acDialog.acDialog.acDialog.state = self.acDialog.acDialog.acDialog.acDialog.roomState["r"..self.acDialog.acDialog.acDialog.idx]
                    self.acDialog.acDialog.acDialog:showFurn()

                    self.acDialog.acDialog.list = dormitoryVoApi:getScreenedFurn(self.acDialog.acDialog.sel1,self.acDialog.acDialog.sel2,self.acDialog.acDialog.sel3)
                    local recordPoint = self.acDialog.acDialog.tv:getRecordPoint()
                    self.acDialog.acDialog.tv:reloadData()
                    self.acDialog.acDialog.tv:recoverToRecordPoint(recordPoint)
                end
                self.acDialog:close()
                self:close()
            end
        end
        socketHelper:dormitory_resolve(self.fid,false,cb)
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("decompose"),"newUI_btn4.png","newUI_btn4.png",fjCb,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end