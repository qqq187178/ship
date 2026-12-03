acEtjtbTaskDialog=newSmallDialog:new()

function acEtjtbTaskDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    self.taskData = nil;
	return nc
end

function acEtjtbTaskDialog:initContent()
    local tabArr = {getlocal("ac_etjtb_task_pop_tab1"),getlocal("ac_etjtb_task_pop_tab2")}
	-- 页签按钮
    self.vo = acEtjtbVoApi:getAcVo()
	self:initTabBtn(tabArr)

    local tvY = 15
    local tvH = self.dialogHeight- 105
    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
end

function acEtjtbTaskDialog:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1= 262
    local midW1= 6
    local sx = btnW1 / 2 + 5
	local tabPosY = self.dialogHeight - 75
	for k,v in pairs(tabArr) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        local red = G_addSp(tabBtnItem,ccp(G_getW(tabBtnItem),G_getH(tabBtnItem)),"newNumBg.png",{anchorCcp=ccp(1,1)})
        red:setVisible(false)
        self.allTabs[k]={btn = tabBtnItem ,red = red}

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(k)
        tabBtnItem:addChild(lb)
	end
	tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)


	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
    self:refreshRed()
end

function acEtjtbTaskDialog:refreshRed()
    for k,v in pairs(self.allTabs) do
        local able = acEtjtbVoApi:getTaskRedByKey(k)
        v.red:setVisible(able)
    end
end

function acEtjtbTaskDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v.btn:setEnabled(false)
            self.selectedTabIndex=idx
            self.taskData = acEtjtbVoApi:getTaskData(idx)
        else
            v.btn:setEnabled(true)
        end
    end
    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
		self.tv:reloadData()
    end
    self:refreshRed()
end

function acEtjtbTaskDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self.taskData
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth, 130)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellNode = {}
        local cellIdx = idx+1
        local rankRData = rankList[cellIdx]
        local bW,bH = 524,125
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setPosition(ccp(self.dialogWidth / 2, bH / 2))
        bkg:setContentSize(CCSize(bW, bH))
        cell:addChild(bkg)
        local tFloor = G_addSp(bkg,ccp(0,bH),"newUI_taskTitleBg.png",{anchorCcp = ccp(0,1)})

        local task_title = G_addWrapLb(tFloor, ccp(4, tFloor:getContentSize().height/2), "",G_getLS(20,16),G_getW(tFloor),{anchorCcp=ccp(0, 0.5), lbType="left"})

        local function goBtnCallback1(idx,y)
            self:goBtnBack(idx)
        end
        local goBtn,goBtnMu,goBtnLb = G_addBtn(bkg,self.layerNum,ccp(self.dialogWidth - 25,bH / 2 - 15),"","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,{anchorCcp = ccp(1,0.5),tag = cellIdx})
        -- goBtn:setDisabledImage(nil)
        goBtn:setSelectedImage(nil)
        
        local rd = FormatItem(rankRData.r, nil, true)
        local sx = 50
        local midW1 = 10
        local itemW1 = 60
        for k,v in pairs(rd) do
            local icon,iconScale
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition((k-1) * (itemW1 + midW1) + sx,bH / 2 - 20)
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),18 / iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,2)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
            end
            cellNode = {goBtn = goBtn,taksName = task_title,btnLable = goBtnLb}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acEtjtbTaskDialog:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.task[self.selectedTabIndex][cellCfg.index]
    local curV = cellData[1]
    if curV > cellCfg.value then
        curV = cellCfg.value
    end
    cell.taksName:setString(getlocal("ac_etjtb_task_" ..cellCfg.type,{[1] = curV,[2] = cellCfg.value}))
    local state = acEtjtbVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    if state == 1 then  
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
    elseif state == 2 then 
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
        cell.goBtn:setNormalImage(spNormal)
    elseif state == 3 then 
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.goBtn:setEnabled(false)
        cell.btnLable:setString(getlocal("activity_jinjiezhuangbei_2"))
    end
end 

function acEtjtbTaskDialog:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acEtjtbVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        self:close()
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.etjtb then
                acEtjtbVoApi:updateData(sData.data.etjtb)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    FormatItem2(sData.data.etjtb.reward, true, true)
                    local cellCfg = self.taskData[idx]
                    G_dadian2("ac_etjtb_task_".. self.selectedTabIndex .. "_" .. cellCfg.index,1)
                    self.taskData = acEtjtbVoApi:getTaskData(self.selectedTabIndex)
                    self.tv:reloadData()
                    self:refreshRed()
                end
            end
        end
        socketHelper:etjtb_taskreward({tab = self.selectedTabIndex,idx = cellCfg.index},taskRewardCallBack)
    end
end

function acEtjtbTaskDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




