
-- 王者之争 3v3 队伍界面 
trioWarTeamDialog=commonDialog:new()

function trioWarTeamDialog:new(teamId,listDialog)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tv = nil
	nc.tvNum = 0
    nc.cellWidth = G_VisibleSizeWidth-33
    nc.normalHeight = 100
    nc.expandIdx = {}
    nc.expandHeight = G_SH - 90 - 150 - nc.normalHeight
    nc.expandIconBgTab = {}

    nc.teamId = teamId
    nc.teamData = nil
    nc.listDialog = listDialog
    nc.listTb = {}

    G_ap("public/trioWar/trioWarImage")
    G_ap("public/trioWar/trioWarEffImage2")
    G_ap("public/trioWar/trioWarEffImage3")
    return nc
end

function trioWarTeamDialog:dispose()

    if self.listTb then
        for k, v in pairs(self.listTb) do
            spriteController:removePlist(k)
            spriteController:removeTexture(v)
            print("remove plist....", k, v)
        end
        self.listTb = nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/trioWar/trioWarImage")
    G_rp("public/trioWar/trioWarEffImage2")
    G_rp("public/trioWar/trioWarEffImage3")
end

function trioWarTeamDialog:initTableView()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    self:initContent()
end

function trioWarTeamDialog:initContent()

    G_showLoginLoading()

    self.teamData = trioWarVoApi:getTeamData(self.teamId)

    if self.tv==nil then

        self.tvNum = trioWarVoApi:getCfg("members")

		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_SH-90-150),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
		self.tv:setPosition(16.5,150)
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(50)

        for k = 1, 2 do
            local forbidSp = G_addScale9Sp(self.bgLayer, ccp(0, 0), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW,150), {anchorCcp=ccp(0.5,0.5), childNum=0, layerNum=self.layerNum, touchNum=6, callFun=function()end})
            forbidSp:setVisible(false)
    
            if k == 1 then
                forbidSp:setAnchorPoint(ccp(0.5, 0))
                forbidSp:setPosition(G_SW/2, G_SH-90)
            elseif k == 2 then
                forbidSp:setAnchorPoint(ccp(0.5, 1))
                forbidSp:setPosition(G_SW/2, 150)
            end
        end
	else
        self.expandIconBgTab = {}
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end

    self:initBottomBtn()

    self:refreshTitle()

    G_cancleLoginLoading()
end

function trioWarTeamDialog:getLeaderNameStr()
    local bRet = ""
    if self.teamData and type(self.teamData) == "table" then
        for k, v in pairs(self.teamData) do
            if G_checkIsSameString(v.mType, "l") == true then
                bRet = v.name
                do break end
            end
        end
    end
    return bRet
end

function trioWarTeamDialog:refreshTitle()
    if G_isNull(self.titleLabel) == false then
        self.titleLabel:setString(getlocal("trioWar_teamName", {self:getLeaderNameStr()}))
        do return end
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function trioWarTeamDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum+1
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
        if self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        else
            tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        end
        return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        if idx<self.tvNum then
            self:loadCCTableViewCell(cell,idx)
        end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

--创建或刷新CCTableViewCell
function trioWarTeamDialog:loadCCTableViewCell(cell,idx)

	local cellIdx = idx+1
    local cellData = self.teamData[cellIdx]

    local cellWidth = self.cellWidth
    local cellHeight = 0
    local expanded=false
    if self.expandIdx["k"..idx]==nil then
        expanded=false
    else
        expanded=true
    end
    if expanded then
        cellHeight = self.expandHeight
    else
        cellHeight = self.normalHeight
    end
    cell:setContentSize(CCSizeMake(cellWidth,cellHeight))

    if cellData ~= nil then
        local function cellClick(hd,fn,idx)
            self:cellClick(idx)
        end
        local backSprie = G_addSp(cell, ccp(cellWidth/2,cellHeight-3), "trioWar_infoBg.png", {anchorCcp=ccp(0.5,1),tag=1000+idx,childNum=1,layerNum=self.layerNum,touchNum=3,callFun=cellClick})
        backSprie:setIsSallow(false)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local params = {}
        params.posX = 17
        params.headWidth = 80
        params.posY = bgHeight - 10
        params.parent = backSprie
        params.pic = cellData.pic
        params.border = cellData.bPic
        params.add = cellData.aPic
        G_addPhotoCommon(params)

        local nameStr = cellData.name
        if G_checkIsSameString(cellData.mType, "l") == true then
            nameStr = nameStr..getlocal("trioWar_isLeader")
        end
        G_addWrapLb(backSprie, ccp(115,bgHeight-30), nameStr, G_getLS(20,16), 200,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", fColor=G_newColorBlue1})

        G_addWrapLb(backSprie, ccp(115,25), getlocal("platWar_power",{FormatNumber(cellData.power)}), G_getLS(20,16), 200,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})

        -- 准备期，显示移除
        if trioWarVoApi:getStatus() == 1 then
            if trioWarVoApi:checkIsLeader(self.teamData) == true and G_checkIsSameNumber(cellData.uid, playerVoApi:getUid()) == false then
                local function clickHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function rCallBack()
                            G_showTipsDialog(getlocal("alliance_successfulOperation"))
                            self:initContent()
                        end
                        trioWarVoApi:requestRemovePerson(rCallBack,cellData.uid,self.teamId)
                    end
                end
                G_addBtn(backSprie, self.layerNum, ccp(cellWidth-15, G_getH(backSprie)/2), getlocal("unionDrill_remove"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=2, touchNum=4})
            end
        elseif (trioWarVoApi:getStatus() == 2 or trioWarVoApi:getStatus() == 3) and trioWarVoApi:checkIsLeader(self.teamData) == true then -- 战斗期，显示更改顺序按钮
            
            local function clickHandler(tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local newSeq = trioWarVoApi:getNewBattleIdx(self.teamId, cellData.mType, tag == 11)
                    if newSeq then
                        local function rCallBack()
                            G_showTipsDialog(getlocal("alliance_successfulOperation"))
                            self:initContent()
                        end
                        trioWarVoApi:requestChangeIdx(rCallBack, self.teamId, newSeq)
                    end
                end
            end

            if #self.teamData == trioWarVoApi:getCfg("members") then
                if cellIdx == 1 then
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-80, G_getH(backSprie)/2), nil, "trioWar_btnDown.png","trioWar_btnDown.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=12})
                elseif cellIdx == trioWarVoApi:getCfg("members") then
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-80, G_getH(backSprie)/2), nil, "trioWar_btnUp.png","trioWar_btnUp.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=11})
                else
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-40, G_getH(backSprie)/2), nil, "trioWar_btnUp.png","trioWar_btnUp.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=11})
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-120, G_getH(backSprie)/2), nil, "trioWar_btnDown.png","trioWar_btnDown.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=12})
                end
            elseif #self.teamData == (trioWarVoApi:getCfg("members")-1) then
                if cellIdx == 1 then
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-80, G_getH(backSprie)/2), nil, "trioWar_btnDown.png","trioWar_btnDown.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=12})
                else
                    G_addBtn(backSprie, self.layerNum, ccp(cellWidth-80, G_getH(backSprie)/2), nil, "trioWar_btnUp.png","trioWar_btnUp.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, tag=11})
                end
            end
        end

        if expanded==true then --显示展开信息
            local exBg=G_addScale9Sp(cell, ccp(cellWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+7), "trioWar_blackBg.png", CCRect(19, 19, 2, 2), CCSizeMake(cellWidth-5,cell:getContentSize().height-backSprie:getContentSize().height-10+7), {anchorCcp=ccp(0.5,1), childNum=0, opacity=0, tag=2})

            self:exbgCell(exBg,idx)
        end
    else
        local bgSp = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "trioWar_waitCell.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        G_addWrapLb(bgSp, getCenterPoint(bgSp), getlocal("kingBattle_scheduleWait"), G_getLS(20,16), 450,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
    end
end

-- 显示标准信息
function trioWarTeamDialog:exbgCell(exBg,idx)

	local cellIdx = idx+1
    local cellData = self.teamData[cellIdx]

    local bgWidth = exBg:getContentSize().width
    local bgHeight = exBg:getContentSize().height

    local posStartY = bgHeight - 20

    for i = 1, trioWarVoApi:getCanSetTroopNum(), 1 do

        local troopBgSp = G_addSp(exBg, ccp(i%2==0 and 315 or 20, posStartY-(i>2 and 175 or 0)), "trioWar_troopBg.png", {anchorCcp=ccp(0,1), childNum=1})

        G_addWrapLb(exBg, ccp(G_getPx(troopBgSp)+10, G_getPy(troopBgSp)-5), getlocal("trioWar_troopHeader",{i}), G_getLS(20,16), G_getW(troopBgSp)-20,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=10})

        if cellData.troop and cellData.troop[i] then
            local posXTb = G_getIconSequencePosx(2,G_getW(troopBgSp)/3,G_getPx(troopBgSp)+G_getW(troopBgSp)/2,3)
            local troopInfo = cellData.troop[i]
            for k = 1, 6, 1 do
                local cellBgSp = G_addSp(exBg, ccp(posXTb[(k-1)%3+1],G_getPy(troopBgSp)-70-(k > 3 and 60 or 0)), "troops_boatBkg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.45})

                if troopInfo and troopInfo[k] and troopInfo[k][1] and troopInfo[k][2] then
                    local id = tonumber(troopInfo[k][1]) or tonumber(RemoveFirstChar(troopInfo[k][1]))
                    local noSkin = tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == false
                    local fleetSp, plistInfo = tankVoApi:getFleetPicSp2(id,nil,noSkin)
                    fleetSp:setPosition(G_getPx(cellBgSp),G_getPy(cellBgSp))
                    fleetSp:setScale(0.85*0.45)
                    exBg:addChild(fleetSp,1)
                    
                    G_addLb(exBg, ccp(G_getPx(cellBgSp)+G_getW(cellBgSp)*cellBgSp:getScale()/2,G_getPy(cellBgSp)-G_getH(cellBgSp)*cellBgSp:getScale()/2), troopInfo[k][2], 18, {anchorCcp=ccp(1,0), childNum=2})

                    if plistInfo then
                        self.listTb[plistInfo.plist] = plistInfo.png
                    end
                end
            end
        end
    end

end

--点击了cell或cell上某个按钮
function trioWarTeamDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
            -- if self.expandIconBgTab and self.expandIconBgTab[tostring(idx-1000+1)] then
            --     for k,v in pairs(self.expandIconBgTab[tostring(idx-1000+1)]) do
            --         if self.parent and self.parent:checkCanRefresh()==true then
            --             v:setVisible(false)
            --         end
            --     end
            --     self.expandIconBgTab[tostring(idx-1000+1)] = {}
            -- end
        end
    end
end

-- 按钮状态 0=没在此队伍(显示加入) 1=在此队伍(显示退出，邀请）
function trioWarTeamDialog:getBtnStatus()
    if self.teamData then
        for k, v in pairs(self.teamData) do
            if G_checkIsSameNumber(v.uid, playerVoApi:getUid()) == true then
                return 1
            end
        end
    end
    return 0
end

function trioWarTeamDialog:initBottomBtn()
    
    if G_isNull(self.bottomMenu) == false then
        self.bottomMenu:removeFromParentAndCleanup(true)
        self.bottomMenu = nil
    end

    local status = trioWarVoApi:getStatus()

    if status == 1 then
        local btnStatus = self:getBtnStatus()

        local function clickHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 11 then -- 加入
                if #self.teamData >= trioWarVoApi:getCfg("members") then
                    G_showTipsDialog(getlocal("trioWar_prompt6"))
                    do return end
                end
                local function rCallBack()
                    G_showTipsDialog(getlocal("alliance_successfulOperation"))
                    eventDispatcher:dispatchEvent("trioWar.main.refresh",{})
                    self.teamData = trioWarVoApi:getTeamData(self.teamId)
                    self:initContent()
                    if self.listDialog and self.listDialog.close then
                        self.listDialog:close()
                    end
                end
                trioWarVoApi:requestJoinTeam(rCallBack,self.teamId)
            elseif tag == 12 then -- 退出
                local function confirm()
                    local function rCallBack()
                        eventDispatcher:dispatchEvent("trioWar.main.refresh",{})
                        self:close()
                    end
                    trioWarVoApi:requestExitTeam(rCallBack)
                end
                if trioWarVoApi:checkIsLeader(self.teamData) == true then
                    G_showSureAndCancle2(self.layerNum+1,getlocal("trioWar_prompt5"),confirm)
                else
                    confirm()
                end
            elseif tag == 13 then -- 邀请
                trioWarVoApi:sendToChat(self.layerNum+1,self.teamId,self:getLeaderNameStr())
            end
        end
        local btnPic, btnStr = "newUI_btn5.png", getlocal("newguide3_join")
        if btnStatus == 1 then
            btnPic = "newUI_btn4.png"
            btnStr = getlocal("exit")
        end
        local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), btnStr, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=7, tag=11})
        btnItem1:setPosition(G_SW/2, 70)
        self.bottomMenu = btnMenu

        if btnStatus == 1 then
            
            btnItem1:setPositionX(G_SW/4+30)
            btnItem1:setTag(12)

            local btnItem2 = GetButtonItem6("newUI_btn5.png",clickHandler,getlocal("unionDrill_invite"),G_getLS(20,16))
            btnMenu:addChild(btnItem2)
            btnItem2:setTag(13)
            btnItem2:setPosition(G_SW*3/4-30, 70)
        end
    elseif status == 2 or status == 3 then
        if trioWarVoApi:checkIsLeader(self.teamData) == true then
            local function clickHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
                local function rCallBack()
                    local function listCallBack()
                        trioWarVoApi:showBattleListSD(self.layerNum+1, self)
                    end
                    trioWarVoApi:requestRefreshBattleList(listCallBack)
                end
                trioWarVoApi:checkUncompleteBattle(self.layerNum+1, rCallBack)
            end
            local btnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "trioWar_battle.png", "trioWar_battle.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=7})
            btnItem:setPosition(G_SW/2, 70)
            btnItem:setEnabled(status == 3)
        end
    end

end



