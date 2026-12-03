-- 狭路相逢 部署信息界面页签
narrowBattleTeamInfoDialogTab={}
function narrowBattleTeamInfoDialogTab:new(lineId)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.lineId = lineId

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
	return nc
end

function narrowBattleTeamInfoDialogTab:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()

    local function refreshListener(event,data)
        if G_isNull(self.bgLayer) == false and data and data.lineId == self.lineId then
            self:refreshInfo()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("narrowBattle.teamInfoTab.refresh"..self.lineId,refreshListener)

	return self.bgLayer
end

function narrowBattleTeamInfoDialogTab:initTabLayer()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    local headerBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2, G_SH-160), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW - 20, 40), {anchorCcp=ccp(0.5, 1), childNum=1})
    local cur, max = narrowBattleVoApi:getLineMemerNum(self.lineId)
    self.personLb = G_addWrapLb(headerBgSp, ccp(20,G_getH(headerBgSp)/2), getlocal("narrowBattle_signPersonNum",{cur, max}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=(cur > max and G_ColorRedFlower or G_ColorWhite)})
    self.powerLb = G_addWrapLb(headerBgSp, ccp(G_getW(headerBgSp)-20,G_getH(headerBgSp)/2), getlocal("platWar_power",{FormatNumber(narrowBattleVoApi:getLineMemberTotalFight(self.lineId))}), G_getLS(20,16), 150, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    self.cellWidth = G_SW
    self.cellHeight = 110
    self.memberList = narrowBattleVoApi:getTeamMemberList(self.lineId)
    self.tvNum1 = #(self.memberList[1]) -- 正式编
    self.tvNum2 = #(self.memberList[2]) -- 替补编（超出线路人员上限数量，战力从小到大排列，肯定是这条路上战斗力最低的前几名）

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-G_getH(headerBgSp)-5-G_getLS(40,80)-110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,G_getLS(40,80)+110)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    self.noCellLb = G_addWrapLb(self.contentBg, ccp(G_SW/2, G_SH/2), getlocal("narrowBattle_teamInfoPrompt2"), G_t4, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    self.noCellLb:setVisible(self.tvNum1 == 0)

    G_addWrapLb(self.contentBg, ccp(G_SW/2,G_getLS(20,40)), getlocal("narrowBattle_teamInfoPrompt1"), G_getLS(20,16), G_SW-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
    
    self:refreshMineInfo()
end

function narrowBattleTeamInfoDialogTab:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum1 + self.tvNum2
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self:getMemberCellData(cellIdx)
        if cellData then
            local bgPic = "ac_bbw_rank_bkg4.png"
            if cellData.idx and cellData.idx < 4 then
                bgPic = "ac_bbw_rank_bkg"..cellData.idx..".png"
            end
            local cellBg = G_addSp(cell, ccp(G_SW/2, self.cellHeight/2), bgPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
            if cellData.idx and cellData.idx < 4 then
                G_addSp(cellBg,ccp(45,bgHeight/2),"top"..(cellData.idx)..".png",{noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=1})
            else
                G_addSp(cellBg, ccp(45, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                G_addLb(cellBg, ccp(45, bgHeight/2+5), cellData.idx or getlocal("narrowBattle_teamInfoBeyond"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=cellData.idx == nil and G_ColorRedFlower or G_ColorWhite})
            end

            local params = {}
            params.posX = 105
            params.headWidth = 90
            params.posY = bgHeight/2+params.headWidth/2
            params.parent = cellBg
            params.pic = cellData.pic or 201
            params.border = cellData.bpic or ""
            params.add = cellData.apic or ""
            G_addPhotoCommon(params)

            G_addWrapLb(cellBg, ccp(215, bgHeight/2+params.headWidth/2-3), cellData.name, G_getLS(22,18), 230, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_ColorYellowPro})
            G_addWrapLb(cellBg, ccp(215, bgHeight/2-params.headWidth/2+3), getlocal("platWar_power",{FormatNumber(cellData.fight)}), G_getLS(22,18), 230, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

            local function clickHandler(tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    self:clickOperateBtn(tag)
                end
            end
            G_addBtn(cellBg, self.layerNum, ccp(bgWidth-25, bgHeight/2), nil, "narrow_btn_operate.png", "narrow_btn_operate.png", clickHandler, {tag=1000+cellIdx, useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=3})
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function narrowBattleTeamInfoDialogTab:clickOperateBtn(tag)
    if G_isNull(self.bgLayer) == true then
        do return end
    end
    local cellIdx = tag - 1000
    local cellData = self:getMemberCellData(cellIdx)
    if cellData then
        narrowBattleVoApi:showTeamOperateSD(self.layerNum+1,cellData)
    end
end

function narrowBattleTeamInfoDialogTab:refreshInfo()
    if G_isNull(self.bgLayer) == true then
        do return end
    end

    G_showLoginLoading()

    if G_isNull(self.personLb) == false then
        local cur, max = narrowBattleVoApi:getLineMemerNum(self.lineId)
        self.personLb:setString(getlocal("narrowBattle_signPersonNum",{cur, max}))
        if cur > max then
            self.personLb:setColor(G_ColorRedFlower)
        else
            self.personLb:setColor(G_ColorWhite)
        end
    end

    if G_isNull(self.powerLb) == false then
        self.powerLb:setString(getlocal("platWar_power",{FormatNumber(narrowBattleVoApi:getLineMemberTotalFight(self.lineId))}))
    end
    
    if self.tv then
        self.memberList = narrowBattleVoApi:getTeamMemberList(self.lineId)
        self.tvNum1 = #(self.memberList[1])
        self.tvNum2 = #(self.memberList[2])
        self.tv:reloadData()
    end
    
    if G_isNull(self.noCellLb) == false then
        self.noCellLb:setVisible(self.tvNum1 == 0)
    end

    self:refreshMineInfo()

    G_cancleLoginLoading()
end

function narrowBattleTeamInfoDialogTab:refreshMineInfo()

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if G_isNull(self.myRankBg) == false then
        self.myRankBg:removeFromParentAndCleanup(true)
        self.myRankBg = nil
    end

    if narrowBattleVoApi:checkTeamHasMine(self.lineId) then
        local cellBg = G_addSp(self.contentBg, ccp(G_SW/2, G_getLS(40,80)), "seaDrillWar_myRank.png", {layerNum=self.layerNum, anchorCcp=ccp(0.5, 0), childNum=5, touchNum=5})
        self.myRankBg = cellBg
        local cellIdx, cellData = self:getMemberCellData(nil,playerVoApi:getUid())
        if cellIdx and cellData then
            local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
            if cellData.idx and cellData.idx < 4 then
                G_addSp(cellBg,ccp(45,bgHeight/2),"top"..(cellData.idx)..".png",{noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=1})
            else
                G_addSp(cellBg, ccp(45, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                G_addLb(cellBg, ccp(45, bgHeight/2+5), cellData.idx or getlocal("narrowBattle_teamInfoBeyond"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=cellData.idx == nil and G_ColorRedFlower or G_ColorWhite})
            end

            local params = {}
            params.posX = 105
            params.headWidth = 90
            params.posY = bgHeight/2+params.headWidth/2
            params.parent = cellBg
            params.pic = cellData.pic or 201
            params.border = cellData.bpic or ""
            params.add = cellData.apic or ""
            G_addPhotoCommon(params)

            G_addWrapLb(cellBg, ccp(215, bgHeight/2+params.headWidth/2-3), cellData.name, G_getLS(22,18), 230, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_ColorYellowPro})
            G_addWrapLb(cellBg, ccp(215, bgHeight/2-params.headWidth/2+3), getlocal("platWar_power",{FormatNumber(cellData.fight)}), G_getLS(22,18), 230, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

            local function clickHandler(tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self:clickOperateBtn(tag)
            end
            G_addBtn(cellBg, self.layerNum, ccp(bgWidth-25, bgHeight/2), nil, "narrow_btn_operate.png", "narrow_btn_operate.png", clickHandler, {tag=1000+cellIdx, useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=8})
        end
    end
end

function narrowBattleTeamInfoDialogTab:getMemberCellData(cellIdx,uid)
    if uid then
        for k, v in pairs(self.memberList[2]) do
            if G_checkIsSameNumber(v.uid, uid) == true then
                return k, v
            end
        end
        for k, v in pairs(self.memberList[1]) do
            if G_checkIsSameNumber(v.uid, uid) == true then
                return k + self.tvNum2, v
            end
        end
    else
        if cellIdx <= self.tvNum2 then
            return self.memberList[2][cellIdx]
        else
            return self.memberList[1][cellIdx-self.tvNum2]
        end
    end
end

function narrowBattleTeamInfoDialogTab:dispose()

    eventDispatcher:removeEventListener("narrowBattle.teamInfoTab.refresh"..self.lineId,self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
end
