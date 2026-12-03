acJjryTaskDialog=commonDialog:new()

function acJjryTaskDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    self.taskData = nil;
    self.selectedTabIndex = 1
	return nc
end
  
function acJjryTaskDialog:initBg()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 273)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    self.vo= acJjryVoApi:getAcVo()
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 90))
    self.bgLayer:addChild(timeTips,5)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 22))
    self.bgLayer:addChild(timeLabel,5)
    self.timeLabel = timeLabel

    -- local tb = {childNum = 5,anchorCcp = ccp(1, 0.5)}
    -- G_addInfoBtn(self.bgLayer, self.layerNum,ccp(G_SW - 18, G_SH-105), 5, "ac_jjry_task_des",tb)
    local vo = acJjryVoApi:getAcVo()
    local str = "public/acJjry/ac_jjry_task_banner.png"
    if vo and vo.appear and vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_task_banner_v" ..vo.appear .. ".png"
    end
    self.task_banner = G_addSp_noPlist(self.bgLayer, str, ccp(G_SW / 2,G_SH-77), {anchorCcp=ccp(0.5,1)})
end

function acJjryTaskDialog:initTableView()
    local tabArr = {getlocal('ac_jjry_task_tab1'), getlocal('ac_jjry_task_tab2'), getlocal('ac_jjry_task_tab3')}
    -- 页签按钮
    self.vo = acJjryVoApi:getAcVo()
    if self.vo and self.vo.acCfg and self.vo.acCfg.tabKey then
        tabArr = {}
        for key, value in pairs(self.vo.acCfg.tabKey) do
            tabArr[key] = getlocal('ac_jjry_task_tab' .. value)
        end
    end
	self:initTabBtn(tabArr)

    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 273),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
end

function acJjryTaskDialog:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1= 120
    local midW1= 50
    local sx = btnW1 / 2 + 90
	local tabPosY = G_SH - 200

    local vo = acJjryVoApi:getAcVo()
    local btnstr1 = "ac_jjry_task_tab2.png"
    local btnstr2 = "ac_jjry_task_tab1.png"
    if vo and vo.appear and vo.appear >= 2 then
        btnstr1 = "ac_jjry_task_tab2_v" ..vo.appear .. ".png"
        btnstr2 = "ac_jjry_task_tab1_v" ..vo.appear .. ".png"
    end

	for k,v in pairs(tabArr) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create(btnstr1,btnstr1,btnstr2)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        local red = G_addSp(tabBtnItem,ccp(G_getW(tabBtnItem) / 2 + 3,151),"newNumBg.png",{anchorCcp=ccp(1,1)})
        red:setVisible(false)
        self.allTabs[k]={btn = tabBtnItem ,red = red}

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(btnW1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

function acJjryTaskDialog:refreshRed()
    for k,v in pairs(self.allTabs) do
        local able = acJjryVoApi:getTaskRedByKey(k)
        v.red:setVisible(able)
    end
end

function acJjryTaskDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v.btn:setEnabled(false)
            self.selectedTabIndex=idx
            self.taskData = acJjryVoApi:getTaskData(idx)
        else
            v.btn:setEnabled(true)
        end
    end
    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
		self.tv:reloadData()
    end
    self:refreshRed()
end

function acJjryTaskDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self.taskData
    local height = 153
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellNode = {}
        local cellIdx = idx+1
        local cellData = rankList[cellIdx]
        local bH = 149
        if cellData then
            local backSprie =G_addSp(cell, ccp(9,0), "ac_jjry_task_bkg.png", {anchorCcp=ccp(0,0)})
    
            local taskName = G_addWrapLb(backSprie,ccp(10,bH - 20),"",G_getLS(20,16),G_SW - 20)

            local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,bH - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            bigRewardMenu:setPosition(ccp(G_SW - goBtn:getContentSize().width / 2 - 30,bH / 2))
            backSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 70
            local midW1 = 10
            local sx = 58
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),20))
                backSprie:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
        
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end
            cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJjryTaskDialog:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.task[self.selectedTabIndex][cellCfg.index]
    local state = acJjryVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    local curV = cellData[1]
    if curV > cellCfg.value then
        curV = cellCfg.value
    end
    if state == 3 then
        curV = cellCfg.value
    end
    local params = {}
    if cellCfg.mid then
        local midStr = mechaVoApi:getMechaNameStr(cellCfg.mid)
        params = {[1] = midStr,[2] = curV,[3] = cellCfg.value}
    else
        params = {[1] = curV,[2] = cellCfg.value}
    end
    cell.taskName:setString(getlocal("ac_jjry_task_" ..cellCfg.type,params))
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

function acJjryTaskDialog:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acJjryVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        G_goToDialog(cellCfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jjry then
                acJjryVoApi:updateData(sData.data.jjry)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    FormatItem2(sData.data.jjry.reward, true, true)
                    local cellCfg = self.taskData[idx]
                    G_dadian2("ac_jjry_task_".. self.selectedTabIndex .. "_" .. cellCfg.index,1)
                    self.taskData = acJjryVoApi:getTaskData(self.selectedTabIndex)
                    self.tv:reloadData()
                    self:refreshRed()
                end
            end
        end
        socketHelper:jjry_task(self.selectedTabIndex,cellCfg.index,taskRewardCallBack)
    end
end

function acJjryTaskDialog:tick()
    if acJjryVoApi:acIsStop()==true then
        G_showTipsDialog(getlocal("activity_over"))
        self:close()
        do return end
    end
end

function acJjryTaskDialog:dispose()
    local vo = acJjryVoApi:getAcVo()
    local str = "public/acJjry/ac_jjry_task_banner.png"
    if vo and vo.appear and vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_task_banner_v" ..vo.appear .. ".png"
    end
    G_rj(str)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




