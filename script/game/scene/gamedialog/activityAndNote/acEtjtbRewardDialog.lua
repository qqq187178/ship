acEtjtbRewardDialog=newSmallDialog:new()

function acEtjtbRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 760
	return nc
end

function acEtjtbRewardDialog:initContent()
    local tvY = 15
    local tvH = self.dialogHeight-55-tvY
    self.vo= acEtjtbVoApi:getAcVo()
    local function callBack(...)
        return self:eventHandler(...)
    end
    self.rewardData = acEtjtbVoApi:getPreRewardData()
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
end

function acEtjtbRewardDialog:eventHandler(handler,fn,idx,cel)
    local width,height,itemW = 524,145,80
    local rankList = self.rewardData
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        local temp = rankList[idx + 1]
        local size = SizeOfTable(temp)
        if size <= 5 then
            return CCSizeMake(width, height + 20)
        elseif size >= 5 then
            local num = math.ceil(size / 5) - 1 
            return CCSizeMake(524, height + itemW * num + 25)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
       
        local rankRData = rankList[idx+1]
        local size = SizeOfTable(rankRData)
        local num = math.ceil(size / 5) - 1 
        local bW,bH = 524, height + itemW * num + 20
        local arr = {getlocal("ac_etjtb_reward_tips_ts"),getlocal("ac_etjtb_reward_tips_box"),getlocal("ac_etjtb_reward_tips_zd"),getlocal("ac_etjtb_reward_tips_xyc")}
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setPosition(ccp(self.dialogWidth / 2, bH / 2))
        bkg:setContentSize(CCSize(bW, bH))
        cell:addChild(bkg)

        local tFloor = G_addSp(bkg,ccp(0,bH),"newUI_taskTitleBg.png",{anchorCcp = ccp(0,1)})

        local task_title = G_addWrapLb(tFloor, ccp(4, tFloor:getContentSize().height/2),arr[idx+ 1],G_getLS(20,16),G_getW(tFloor),{anchorCcp=ccp(0, 0.5), lbType="left"})

        -- local function goBtnCallback1(idx,y)
        --     self:goBtnBack(idx)
        -- end
        -- local goBtn,goBtnMu,goBtnLb = G_addBtn(bkg,self.layerNum,ccp(self.dialogWidth - 25,bH / 2),"","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,{anchorCcp = ccp(1,0.5),tag = cellIdx})
        local rd = FormatItem(rankRData.r, nil, true)
        local num = 1
        local sx = 50
        local sy = 90
        local sy1 = 15
        local midW1 = 26
        local itemW1 = 80
        for k,v in pairs(rankRData) do
            local icon,iconScale
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            if num > 5 then
                num = 1
            end
            local j = math.ceil(k / 5)
            local y = bH - (j - 1) * (itemW1 + sy1) - sy
            icon:setPosition((num-1) * (itemW1 + midW1) + sx,y)
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
            end
            num = num + 1
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acEtjtbRewardDialog:dispose()
   
end




