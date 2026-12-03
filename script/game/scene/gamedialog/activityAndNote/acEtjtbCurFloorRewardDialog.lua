acEtjtbCurFloorRewardDialog=newSmallDialog:new()

function acEtjtbCurFloorRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 605
    self.taskData = nil;
    self.isClick = true
	return nc
end

function acEtjtbCurFloorRewardDialog:initContent()
    local tvpY = 105
    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {tvpY+ 250, tvpY}, 22}
    self.closeBtn:setVisible(false)
	-- 页签按钮
    self.vo = acEtjtbVoApi:getAcVo()
	self:initTabBtn()

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
    bkg:setAnchorPoint(ccp(0.5, 0.5))
    bkg:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 358))
    bkg:setContentSize(CCSize(524, 305))
    self.bgLayer:addChild(bkg)
    local floor = G_addSp(bkg,ccp(0,G_getH(bkg)),"newUI_bkg8.png",{anchorCcp = ccp(0,1)})
    local title = G_addLb(bkg, ccp(4,G_getH(bkg)-3),getlocal("ac_sykt_jlyl"),G_getLS(20,16),{anchorCcp=ccp(0,1)})

    self.vo= acEtjtbVoApi:getAcVo()
    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(524, 250),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-21)
    self.tv:setPosition(ccp(8,tvpY))
    self.bgLayer:addChild(self.tv)

    --选择奖励按钮
    local function chooseReward()
        if not self.isClick then
            return 
        end
        local function chooseRewardBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.etjtb then
                acEtjtbVoApi:updateData(sData.data.etjtb)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self.isClick = false
                    if self.closeCallBack then
                        self.closeCallBack()
                    end
                    self:close()
                end
            end
        end
        socketHelper:etjtb_choose(self.selectedTabIndex,chooseRewardBack)
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,50),getlocal("ac_etjtb_curfloor_pop_btn"),"newUI_btn4.png","newUI_btn4.png",chooseReward,{anchorCcp = ccp(0.5,0.5),touchNum = 30})
end

function acEtjtbCurFloorRewardDialog:initTabBtn()
	self.allTabs={}
	local tabNum = SizeOfTable(self.vo.acCfg.showRewardList)
	self.allTabNum = tabNum

    local btnW1= 120
    local midW1= 12
    local sx = 72
	local tabPosY = self.dialogHeight - 120
    local iconArr = {"ac_etjtb_btns_icon1.png","ac_etjtb_btns_icon2.png","ac_etjtb_btns_icon3.png","ac_etjtb_btns_icon4.png"}
	for k,v in pairs(self.vo.acCfg.showRewardList) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = G_addBtn(self.bgLayer,self.layerNum,ccp(sx + (k-1)*(btnW1 + midW1), tabPosY),"","ac_etjtb_btns1.png","ac_etjtb_btns2.png",tabClick,{anchorCcp = ccp(0.5,0.5),tag = k,touchNum = 23})
        local sp = CCSprite:createWithSpriteFrameName("ac_etjtb_btns2.png")
        tabBtnItem:setDisabledImage(sp)
        local sp_icon = G_addSp(tabBtnItem,ccp(60,40),iconArr[k],{anchorCcp = ccp(0.5,0.5)})
        local sp_select = G_addSp(tabBtnItem,ccp(60,40),"ac_etjtb_btnsf.png",{anchorCcp = ccp(0.5,0.5)})
        local btnLb = G_addWrapLb(tabBtnItem, ccp(60,-20),getlocal("ac_etjtb_curfloor_pop_tab" ..k),G_getLS(20,16),120,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,})
        self.allTabs[k]={tabBtnItem = tabBtnItem,sp_icon = sp_icon,sp_select = sp_select}
	end

	self.layerWidth = self.dialogWidth / 2,55
	self.layerHeight = self.dialogHeight - 105

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acEtjtbCurFloorRewardDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v.tabBtnItem:setEnabled(false)
            v.sp_select:setVisible(true)
            self.selectedTabIndex=idx
        else
            v.tabBtnItem:setEnabled(true)
            v.sp_select:setVisible(false)
        end
    end
    self.taskData = acEtjtbVoApi:getSplitRewardData(idx)
    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
		self.tv:reloadData()
    end
end

function acEtjtbCurFloorRewardDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self.taskData
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(524, 95)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local itemW1 = 80
        local mid = 25
        local sc = 12
        local cellData = rankList[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + mid,sc + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local icon,iconScale = G_getItemIcon(value,80,true,self.layerNum + 10,nil,nil,nil,nil,nil,nil,nil,nil,true,nil,nil,true)
                icon:setTouchPriority(-(self.layerNum-1)*20-20)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(posXTb[key],50)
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

function acEtjtbCurFloorRewardDialog:dispose()
   
end




