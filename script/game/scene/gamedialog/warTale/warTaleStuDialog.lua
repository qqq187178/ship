-- 战争传记 传记研究界面
warTaleStuDialog = commonDialog:new()

function warTaleStuDialog:new(parent)
    local nc = {
    }
    setmetatable(nc, self)

	nc.parent = parent
    self.__index = self

    G_ap("public/warTale/warTale1")

    return nc
end

function warTaleStuDialog:dispose()
	if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 164) then
		otherGuideMgr:toNextStep()
	end

    G_rp("public/warTale/warTale1")
	G_rj("public/warTale/warTale_bkg2.jpg")
	G_rj("public/warTale/warTale_sdBg_S.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function warTaleStuDialog:initTableView()
	self.panelLineBg:setOpacity(0)
	-- banner
	local bkg1 = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_bkg2.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
	self.bkg1 = bkg1
	-- 返回按钮
    -- local function backToMainDialog()
    --     if self.parent.close then
    --         self:close()
    --         self.parent:close()
    --     end
    -- end
    -- local backSp = G_addSp(self.bgLayer, ccp(10, G_SH-90), "warTale_btnBack.png", {anchorCcp=ccp(0, 1), callFun=backToMainDialog,layerNum=self.layerNum,touchNum=9,childNum=2})
    -- G_addLb(backSp, ccp(G_getW(backSp)+10, G_getH(backSp)-5), getlocal("coverFleetBack"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 1)})


	-- 研究的部分
    self:initStudyUI()

	-- 排行榜的部分
	self:initRankUI()

	-- 另一个排行榜
    local function showYRank()
        warTaleVoApi:showYRankDialog(self.layerNum+1)
    end
    local yesterdayLb = G_addLb(bkg1, ccp(70, G_getH(bkg1)-565), getlocal("ac_xrdz_yestRank"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    G_addSp(bkg1, ccp(yesterdayLb:getPositionX()-5, yesterdayLb:getPositionY()), "adj_icon_rank.png", {anchorCcp=ccp(1,0.5),callFun=showYRank,layerNum=self.layerNum,touchNum=9})
end

--更新页面
function warTaleStuDialog:updateUI()

end

-- 刷新道具
function warTaleStuDialog:refreshReward(parent, pos, item)
	if self.stuItem then
		self.stuItem:removeFromParentAndCleanup(true)
		self.stuItem = nil
	end
	self.stuItem = G_addItem(parent, self.layerNum, pos, 85, item, {anchorCcp=ccp(0, 1),touchNum=5})
end

function warTaleStuDialog:initStudyUI()
	local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
	local titleBgX = 260
	local titleLbX = 20

	-- 任务
	local titleBg1 = G_addSp(self.bkg1, ccp(titleBgX,G_getH(self.bkg1)-20), "warTale_studyTitleBg.png", {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleBg1, ccp(titleLbX, G_getH(titleBg1)/2+2), getlocal("warTale_stuLb1"), G_getLS(20, 18), 370, {anchorCcp = ccp(0, 0.5), childNum =4, lbType="left"})
    local taskIdx = 1
    local descLb1 = G_addLb(titleBg1, ccp(titleLbX, -15), getlocal("warTale_lb33"), G_getLS(18, 16), {childNum=4,anchorCcp = ccp(0, 0.5),fColor=G_ColorGreenNew})
    local taskLbBgY = descLb1:getPositionY()-G_getH(descLb1)/2-10
	for k, v in pairs(cfg.task) do
        local state, taskSch = warTaleVoApi:getTaskState(k)

		local taskLbBg = G_addScale9Sp(titleBg1, ccp(titleLbX, taskLbBgY-(taskIdx-1)*40), "warTale_stuTextBg.png",CCRect(150, 15, 1, 1), CCSizeMake(335, 30), {anchorCcp=ccp(0, 1),childNum=1})
        -- 任务描述
        G_addWrapLb(taskLbBg, ccp(10,G_getH(taskLbBg)/2), taskIdx.."."..getlocal("warTale_stuTask_"..k,{v.num, taskSch or 0}), G_getLS(20, 16), 300, {anchorCcp = ccp(0, 0.5), childNum=1, lbType="left"})
        -- 完成状态
		G_addSp(taskLbBg, ccp(G_getW(taskLbBg),G_getH(taskLbBg)/2), "warTale_stuTaskS"..state..".png", {anchorCcp=ccp(1,0.5), childNum=2})
        
		taskIdx = taskIdx + 1
    end

	-- 奖励
	local titleBg2 = G_addSp(self.bkg1, ccp(titleBgX, G_getH(self.bkg1)-238), "warTale_stuTitleBg.png", {anchorCcp=ccp(0,1)})
    G_addLb(titleBg2, ccp(titleLbX, G_getH(titleBg2)/2), getlocal("warTale_stuLb2"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    local textBg2 = G_addScale9Sp(titleBg2, ccp(titleLbX, -5), "warTale_stuTextBg.png",CCRect(150, 15, 1, 1), CCSizeMake(335, 160), {anchorCcp=ccp(0, 1),childNum=1})
    self:refreshReward(textBg2, ccp(15, G_getH(textBg2)-15), warTaleVoApi:getStuItem())
	-- 刷新按钮
	local refreshY = G_getH(textBg2)-135
	local refreshBtnPosX = 78
    local function refreshStu()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if vo.stuRefreshTime == 0 then
                else
                    playerVoApi:setGems(playerVoApi:getGems() - cfg.Recoin)
                end
                warTaleVoApi:updateData(sData.data)
				self:refreshReward(textBg2, ccp(15, G_getH(textBg2)-15), warTaleVoApi:getStuItem())

				self.costLb:removeFromParentAndCleanup(true)
                self.reBtn:removeFromParentAndCleanup(true)

                local costText = getlocal("fireLand_bloodNum", {cfg.Recoin})
                if vo.stuRefreshTime == 0 then
                    costText = getlocal("warTale_lb17")
                end
                self.reBtn = G_addBtn(textBg2, self.layerNum, ccp(refreshBtnPosX, refreshY), "", "warTale_refreshBtn.png", "warTale_refreshBtn.png", refreshStu, {anchorCcp=ccp(0,0.5)})
                self.refreshCoin:setPositionX(refreshBtnPosX+G_getW(self.reBtn)+10)
                self.refreshCoin:setVisible(true)
                self.costLb = G_addLb(textBg2, ccp(self.refreshCoin:getPositionX()+G_getW(self.refreshCoin)+5, refreshY), costText, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
                if cfg.Recoin > playerVoApi:getGems() then
                    self.costLb:setColor(G_ColorRed)
                end

                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acjbtb_refresh_success"), 30)
            end
        end	
        local function sureFunc()
            socketHelper:warTaleRefreshStu(socketCallback)
        end
        if vo.stuRefreshTime == 0 then
            sureFunc()
        else
            if cfg.Recoin > playerVoApi:getGems() then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30, nil, true)
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFunc, getlocal("dialog_title_prompt"), getlocal("warTale_lb18",{cfg.Recoin}), nil, self.layerNum + 1)
            end
        end
    end
    local costText = getlocal("fireLand_bloodNum", {cfg.Recoin})
    local showCoin = true
    if vo.stuRefreshTime == 0 then
        costText = getlocal("warTale_lb17")
        showCoin = false
    end
    self.reBtn = G_addBtn(textBg2, self.layerNum, ccp(refreshBtnPosX, refreshY), "", "warTale_refreshBtn.png", "warTale_refreshBtn.png", refreshStu, {anchorCcp=ccp(0, 0.5)})
	self.costLb = G_addLb(textBg2, ccp(refreshBtnPosX+G_getW(self.reBtn)+10, refreshY), costText, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    self.refreshCoin = G_addSp(textBg2, ccp(refreshBtnPosX+G_getW(self.reBtn)+10, refreshY), "IconGold.png", {anchorCcp=ccp(0, 0.5)})
    if showCoin == true then
        self.refreshCoin:setVisible(true)
        self.costLb:setPositionX(self.refreshCoin:getPositionX()+G_getW(self.refreshCoin)+5)
    else
        self.refreshCoin:setVisible(false)
    end

    if cfg.Recoin > playerVoApi:getGems() then
        self.costLb:setColor(G_ColorRed)
    end

	local stuBtnX, stuBtnY = 450, G_getH(self.bkg1)-530
    -- 研究按钮
	local function stu()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                -- self.accSp:setPosition(408.5,76)
                warTaleVoApi:updateData(sData.data)
                FormatItem2(sData.data.reward,true,true)
                local vo = warTaleVoApi:getVo()
                if sData.data.memoir.dinfo.rc == nil then
                    vo.stuTimes = 0
                end
                if vo.stuTimes <= 0 then
                    self.stuBtn:setEnabled(false)
                end
                self.stuTimeLb:setString(getlocal("warTale_stuLb4",{vo.stuTimes}))
				self:refreshReward(textBg2, ccp(15, G_getH(textBg2)-15), warTaleVoApi:getStuItem())
                if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 163) then
                    otherGuideMgr:toNextStep()
                end
            end
        end	
        socketHelper:warTaleStu(socketCallback)
    end
    self.stuBtn = G_addBtn(self.bkg1, self.layerNum, ccp(stuBtnX, stuBtnY),getlocal("warTale_stuLb3"), "warTale_btn_study.png", "warTale_btn_study.png", stu, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3,lbTag=74751})
    if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 162) then
		otherGuideMgr:toNextStep()
	end
	if vo.stuTimes <= 0 then
        self.stuBtn:setEnabled(false)
    end

	-- 研究次数
	self.stuTimeLb = G_addWrapLb(self.bkg1, ccp(stuBtnX, stuBtnY+G_getH(self.stuBtn)/2+10), getlocal("warTale_stuLb4",{vo.stuTimes}), G_getLS(20, 16), 360, {anchorCcp = ccp(0.5, 0), childNum =4, lbType="center"})
end

function warTaleStuDialog:initRankUI()
	self.rankTextPosXTb = {65,305,520}
	local rankBgY = self.bkg1:getPositionY()-G_getH(self.bkg1)
    if G_is5x(1, 2) == 2 then
        rankBgY = self.bkg1:getPositionY()-G_getH(self.bkg1)+20
    end
	local rankBg = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_S.png", ccp(G_SW/2, rankBgY), {anchorCcp=ccp(0.5, 1), childNum=2})

	-- 排行榜标题
	local titleLbY = G_getH(rankBg) - 38
	G_addLb(rankBg, ccp(self.rankTextPosXTb[1],titleLbY), getlocal("rank"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})
    G_addLb(rankBg, ccp(self.rankTextPosXTb[2],titleLbY), getlocal("playerRole"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})
    G_addLb(rankBg, ccp(self.rankTextPosXTb[3],titleLbY), getlocal("warTale_lb27"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})

    -- 自己的排行
    local vo = warTaleVoApi:getVo()
    local selfBgY = G_is5x(0, 195)
    local selfRankBg = G_addSp(rankBg, ccp(G_SW/2,selfBgY), "warTale_selfRankBg.png", {anchorCcp=ccp(0.5, 0),childNum=3})
    local selfRankNum
    local lbY = G_getH(selfRankBg)/2

    local taleNum = warTaleVoApi:getTotalScore()
    if vo and vo.rankList then
        for k, v in pairs(vo.rankList) do
            if G_checkIsSameString(v[1], playerVoApi:getUid()) == true then
                selfRankNum = k
                taleNum = v[2]
                do break end
            end
        end
    end
    if selfRankNum then -- 排名
        if selfRankNum < 4 then
            G_addSp(selfRankBg, ccp(self.rankTextPosXTb[1],lbY), "common_rank"..(selfRankNum).."Icon.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
        else
            G_addLb(selfRankBg, ccp(self.rankTextPosXTb[1],lbY), selfRankNum, 20, {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
        end
    else
        G_addLb(selfRankBg, ccp(self.rankTextPosXTb[1],lbY), "-", 20, {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
    end
    -- 名字
    G_addLb(selfRankBg, ccp(self.rankTextPosXTb[2],lbY), playerVoApi:getPlayerName(), G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
    -- 积分
    G_addLb(selfRankBg, ccp(self.rankTextPosXTb[3],lbY), taleNum, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
    
	-- tv
	local vo = warTaleVoApi:getVo()
    local tvY = selfBgY+G_getH(selfRankBg)+10
    local tvH = G_getH(rankBg) - 70 - tvY
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
    self.tv:setMaxDisToBottomOrTop(100)
    rankBg:addChild(self.tv, 2)
end

function warTaleStuDialog:eventHandler(handler,fn,idx,cel)
    local vo = warTaleVoApi:getVo()
    local cellH = 85
    if fn=="numberOfCellsInTableView" then
        return #vo.rankList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addSp(cell, ccp(G_SW/2,cellH), "warTale_rankCellBg2.png", {anchorCcp=ccp(0.5, 1),childNum=1})
        local lbY = cellH - G_getH(cellBg)/2
        if idx + 1 < 4 then
            G_addSp(cell, ccp(self.rankTextPosXTb[1],lbY), "common_rank"..(idx+1).."Icon.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
        else
            G_addLb(cell, ccp(self.rankTextPosXTb[1],lbY), idx+1, 20, {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
        end
    
        G_addLb(cell, ccp(self.rankTextPosXTb[2],lbY), vo.rankList[idx+1][4], G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
        G_addLb(cell, ccp(self.rankTextPosXTb[3],lbY), vo.rankList[idx+1][2], G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2, fColor=G_ColorBlack})
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warTaleStuDialog:tick()
	-- local cfg = warTaleVoApi:getCfg()
    -- if self.stuBtn then
    --     local cdLb = tolua.cast(self.stuBtn:getChildByTag(74751), "CCLabelTTF")
    --     local vo = warTaleVoApi:getVo()
    --     if cdLb and vo.stuCD + cfg.ReTime*60 - base.serverTime > 0 then
    --         cdLb:setString(G_formatActiveDate(vo.stuCD + cfg.ReTime*60 - base.serverTime))
    --         self.stuBtn:setEnabled(false)
    --     else
    --         local vo = warTaleVoApi:getVo()
    --         cdLb:setString(getlocal("warTale_stuLb3"))
    --         if vo.stuTimes > 0 then
    --             self.stuBtn:setEnabled(true)
    --         end
    --     end
    -- end
end