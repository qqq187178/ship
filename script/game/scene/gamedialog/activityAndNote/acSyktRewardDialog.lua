acSyktRewardDialog = smallDialog:new()

function acSyktRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSyktRewardDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()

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

    local titleLb = GetTTFLabelWrap(getlocal("ac_sykt_jlyl"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    G_addSp(dialogBg,ccp(0,self.bgSize.height-50),"ac_sykt_rewardTitle.png",{anchorCcp=ccp(0,1)})
    G_addWrapLb(dialogBg,ccp(20,self.bgSize.height-50),getlocal("ac_sykt_rewardDesc1"),G_getLS(20,16),500,{anchorCcp=ccp(0,1)})

    local callFunc1 = function(cell,idx,cellH)
        self:tvHandler1(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local pool1 = FormatItem(cfg.sp1,nil,true)

    self.tv1 = G_addTv(dialogBg,ccp(20,484),self.layerNum,CCSizeMake(self.bgSize.width,154),callFunc1,callFun2,100,math.ceil(#pool1/5),{anchorCcp=ccp(0,0)})
    
    G_addSp(dialogBg,ccp(0,480),"ac_sykt_rewardTitle.png",{anchorCcp=ccp(0,1)})
    G_addWrapLb(dialogBg,ccp(20,480),getlocal("ac_sykt_rewardDesc2"),G_getLS(20,16),500,{anchorCcp=ccp(0,1)})

    for idx=0,3,1 do
        local cellH = 105
        local cell = G_addScale9Sp(dialogBg,ccp(270,380-idx*105),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,100),{anchorCcp=ccp(0.5,0.5),childNum=1})
        cell:setTouchPriority(-(self.layerNum-1)*20-4)
        G_addSp(cell,ccp(0,50),"ac_sykt_rewardBg1.png",{anchorCcp=ccp(0,0.5),childNum=2})
        G_addSp(cell,ccp(100,50),"ac_sykt_bw"..(idx+1)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.43,childNum=3})
    
        local pool = FormatItem(cfg[cfg.rewardList[idx+2].pool],nil,true)
    
        G_addSp(cell,ccp(208,9),"ac_sykt_rewardBg2.png",{anchorCcp=ccp(0,0)})
    
        local cb1 = function(handler,fn,idx1,cel)
            if fn=="numberOfCellsInTableView" then
                return #pool
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(80,80)
                return tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                local item = G_addItem(cell,self.layerNum,ccp(40,40),70,pool[idx1+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
                item:setTouchPriority(-(self.layerNum-1)*20-5)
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
        local itemList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(300,80),nil)
        itemList:setPosition(210,10)
        itemList:setAnchorPoint(ccp(0,0))
        itemList:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
        cell:addChild(itemList,4)
    end
    -- self.tv2 = G_addTv(dialogBg,ccp(0,10),self.layerNum,CCSizeMake(self.bgSize.width,430),callFunc3,callFun4,105,4,{anchorCcp=ccp(0,0)})

    -- self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-1)

    return self.dialogLayer
end

function acSyktRewardDialog:tvHandler1(cell,idx,cellH)
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()
    local pool = FormatItem(cfg.sp1,nil,true)
    for i=1,5,1 do
        local item = pool[idx*5+i]
        if not item then
            break
        end
        G_addItem(cell,self.layerNum,ccp(100*i-50,50),80,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
end

function acSyktRewardDialog:tvHandler2(cell,idx,cellH)
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()

    G_addScale9Sp(cell,ccp(270,cellH/2),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,100),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(cell,ccp(8,cellH/2),"ac_sykt_rewardBg1.png",{anchorCcp=ccp(0,0.5),childNum=2})
    G_addSp(cell,ccp(100,cellH/2),"ac_sykt_bw"..(idx+1)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.43,childNum=3})

    local pool = FormatItem(cfg[cfg.rewardList[idx+2].pool],nil,true)

    G_addSp(cell,ccp(208,9),"ac_sykt_rewardBg2.png",{anchorCcp=ccp(0,0)})

    local cb1 = function(handler,fn,idx1,cel)
        if fn=="numberOfCellsInTableView" then
            return #pool
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(80,80)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            G_addItem(cell,self.layerNum,ccp(40,40),70,pool[idx1+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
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
    local itemList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(300,80),nil)
    itemList:setPosition(210,10)
    itemList:setAnchorPoint(ccp(0,0))
    itemList:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    cell:addChild(itemList,4)
end