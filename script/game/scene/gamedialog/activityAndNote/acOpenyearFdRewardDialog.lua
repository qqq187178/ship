acOpenyearFdRewardDialog=newSmallDialog:new()

function acOpenyearFdRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.isClick = true
	return nc
end

function acOpenyearFdRewardDialog:initOtherParams(params)
    self.type = params.type
end

function acOpenyearFdRewardDialog:initContent()
    self.bgLayer:setOpacity(100)
    self.closeBtnItem:setVisible(false)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local fl = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_SH - 240),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, 300),{anchorCcp = ccp(0.5,1)})
    local label1 = G_addLb(fl,ccp(G_getW(fl) / 2,G_getH(fl) - 18),getlocal("ac_bsky_get_title"),22,{anchorCcp = ccp(0.5,1)})
    self.fl = fl
    -- local chooseProp={openyear2024 = {{a4=1,index=1},{a5=1,index=2},{a6=1,index=3},{a7=1,index=4},{a7=1,index=4},{a7=1,index=4}}}
    -- local rd  = FormatItem(chooseProp, nil, true)
    self.rewardData = acOpenyearVoApi:formatFdReward(self.dataTb)
    self:addTv()
end

function acOpenyearFdRewardDialog:addTv()
    local function callBack(...)
        return self:eventHandler(...)
    end

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(520,200),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.tv:setPosition(ccp(60,35))
    local size = SizeOfTable(self.rewardData)
    if size <= 1 then
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-0)
        self.tv:setPosition(ccp(60,-15))
    end
    self.fl:addChild(self.tv)
end

function acOpenyearFdRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.rewardData)==nil)then
            return 0
        end
        return SizeOfTable(self.rewardData)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(520, 105)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local itemW1 = 80
        local mid = 25
        local sc = 10
        local cellIndex = idx + 1
        local cellData = self.rewardData[idx + 1]
        local type,midPos = 1,sc + itemW1 / 2
        if SizeOfTable(self.rewardData) <= 1 then
            type = 2
            midPos = 260
        end
        if cellData then
            local posXTb = G_getIconSequencePosx(type,itemW1 + mid,midPos,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local icon,iconScale = G_getItemIcon(value,itemW1,true,self.layerNum + 10)
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(posXTb[key],55)
                cell:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
                self:showNodeAni(icon,key * 0.1 - 0.1,iconScale)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acOpenyearFdRewardDialog:showNodeAni(node,delay,iconScale)
	node:setScale(0)
    local ac1 = CCDelayTime:create(delay)
	local ac2 = CCScaleTo:create(0.2,iconScale + 0.1)
	local ac3 = CCScaleTo:create(0.2,iconScale)
	local seq = G_getActionSequence({ac1,ac2,ac3})
	node:runAction(seq)	
end

function acOpenyearFdRewardDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




