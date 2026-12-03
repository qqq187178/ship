acEtjtbTzdTypeDialog=newSmallDialog:new()

function acEtjtbTzdTypeDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 480
    self.taskData = nil;
	return nc
end

function acEtjtbTzdTypeDialog:initContent()
	-- 页签按钮
    self.vo = acEtjtbVoApi:getAcVo()

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
    bkg:setAnchorPoint(ccp(0.5, 0.5))
    bkg:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 243))
    bkg:setContentSize(CCSize(524, 264))
    self.bgLayer:addChild(bkg)
    local tstr = ""
    if self.dataTb.type == "ck" then  --查看探照灯类型 
        tstr = getlocal("ac_etjtb_cktzd_tips")
    elseif self.dataTb.type == "lq" then --领取
        tstr = getlocal("ac_etjtb_lqtzd_tips")
    end
    local title = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth / 2,self.dialogHeight - 80),tstr,G_getLS(20,16),540,{anchorCcp=ccp(0.5,0.5),lbType = "center"})

    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(524, 240),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(8,115))
    self.bgLayer:addChild(self.tv)

    --选择奖励按钮
    local function chooseReward()
       if self.dataTb.type == "ck" then  --查看探照灯类型 

       elseif self.dataTb.type == "lq" then --领取
            --领取探照灯
            if self.dataTb.okCallBack then
                self.dataTb.okCallBack()
            end
       end
        self:close()
    end
    local str = ""
    if self.dataTb.type == "ck" then  --查看探照灯类型 
        str = getlocal("ac_etjtb_cktzd_btn")
    elseif self.dataTb.type == "lq" then --领取 
        str = getlocal("daily_scene_get")
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,55),str,"newUI_btn4.png","newUI_btn4.png",chooseReward,{anchorCcp = ccp(0.5,0.5)})
end

function acEtjtbTzdTypeDialog:eventHandler(handler,fn,idx,cel)
    local rankList = acEtjtbVoApi:getPreTzdRewardData()
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(524, 120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local itemW1 = 100
        local mid = 30
        local cellData = rankList[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + mid,67,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local icon,iconScale,bg = G_getItemIcon(value,itemW1,true,self.layerNum + 10)
                bg:setVisible(false)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(posXTb[key],60)
                cell:addChild(icon)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acEtjtbTzdTypeDialog:dispose()
   
end




