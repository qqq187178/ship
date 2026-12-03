-- 抵抗叛军 战报列表界面
defenceEnemyReportDialog=commonDialog:new()

function defenceEnemyReportDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	self.normalHeight=170
	self.tvHeight=nil
	self.canClick=false
	-- self.mailClick=0
	self.noEmailLabel=nil
	
    self.bgLayer=nil

    return nc
end

--设置对话框里的tableView
function defenceEnemyReportDialog:initTableView()

	if self.panelLineBg then
		self.panelLineBg:setVisible(false)
	end

	-- 页面底下的一行描述
	local bottomlb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 20), getlocal("rebelReactor_lb29"), G_getLS(20,16), G_SW - 20, {fColor=ccc3(215, 124, 106), anchorCcp=ccp(0.5, 0), lbType="center"})

	self.tvWidth=G_SW
	self.tvHeight=G_SH - 80 - 10 - G_getH(bottomlb) - bottomlb:getPositionY()
	self.tvPosY = G_getH(bottomlb) + bottomlb:getPositionY() + 10

	-- 防止点穿
	local function nilFunc()
	end
	local mask = G_addScale9Sp(self.bgLayer, ccp(0, self.tvPosY + self.tvHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum, anchorCcp=ccp(0,0), touchNum=3, opacity=0, callFun=nilFunc})
	
	self.noEmailLabel=GetTTFLabel(getlocal("alliance_war_no_record"),G_t5)
	self.noEmailLabel:setPosition(getCenterPoint(self.bgLayer))
	self.bgLayer:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)

	-- 新战数据加载
	self:initTv()
	if defenceEnemyVoApi:getReportNum()==0 and self.noEmailLabel then
		self.noEmailLabel:setVisible(true)
	end

end

function defenceEnemyReportDialog:initTv()
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0, self.tvPosY))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function defenceEnemyReportDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=defenceEnemyVoApi:getReportNum()
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvWidth,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		-- 战报基本数据
		local list=defenceEnemyVoApi:getReportList()
		local reportVo=list[idx+1] or {}
		local time=reportVo.time
		local enemyName=reportVo.enemyName
		local enemyLevel=reportVo.enemyLevel
		local place=reportVo.place
		local isVictory=reportVo.isVictory
		local isAttacker=reportVo.type
		local isRead=reportVo.isRead
		local roundNum=reportVo.roundNum
		local troopsPos=reportVo.troopsPos
		local helperName=reportVo.helperName
		local scoreNum=reportVo.scoreNum or 0
		local loseRate=reportVo.loseRate or 0
		local rtype=reportVo.rtype -- 0 个人被打战报 大于0时 1协助别人的战报 2协防我的
		local ouid=reportVo.ouid
		local helpOtherName = defenceEnemyVoApi:getHelpOtherName()
		local lbBeginX = 125
		local lbInterval = 25


		-- 背景
		local function cellClick(hd,fn,idx)
			return self:cellClick(reportVo)
		end
		local backSprie = G_addScale9Sp(cell, ccp(self.tvWidth/2, self.normalHeight), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvWidth - 20, self.normalHeight - 10), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=2, callFun=cellClick})
		local bgWidth=backSprie:getContentSize().width
		local bgHeight=backSprie:getContentSize().height

		-- 标题
		local titleBgStr = "acDE_myTroops_titleBg.png"
		if rtype > 0 then
			titleBgStr = "acDE_otherTroops_titleBg.png"
		end
		local titleBg = G_addSp(backSprie, ccp(0, bgHeight), titleBgStr, {anchorCcp=ccp(0,1)})

		-- 左上角文字
		local rebelCfg = defenceEnemyVoApi:getRoundConfig(roundNum) -- 叛军类型 等级
		local roundLbStr = getlocal("alliance_boss_checkpoint", {roundNum})
		local typeStr = defenceEnemyVoApi:getRebelTypeAndLvStr(rebelCfg.bossType, rebelCfg.lv)
		local roundLb = G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), roundLbStr, G_getLS(22, 20), {anchorCcp=ccp(0, 0.5)})
		local typeLb = G_addLb(titleBg, ccp(roundLb:getPositionX() + G_getW(roundLb) + 10, G_getH(titleBg)/2), typeStr, G_getLS(18, 16), {anchorCcp=ccp(0, 0.5)})

		-- 胜利失败的标志
		local resultSp
		if isVictory==1 then
			resultSp=CCSprite:createWithSpriteFrameName("acDE_icon_win.png")
		else
			resultSp=CCSprite:createWithSpriteFrameName("acDE_icon_lose.png")
		end
		resultSp:setAnchorPoint(ccp(0, 1))
    	resultSp:setPosition(ccp(30, titleBg:getPositionY() - G_getH(titleBg) - 5))
    	backSprie:addChild(resultSp,2)

		-- 战斗胜利或失败的描述文字
		local resultStr = ""
		local lbColor = G_ColorGreenNew
		if isVictory==1 then
			resultStr=getlocal("rebelReactor_lb24")
		else
			lbColor = G_ColorRed
			resultStr=getlocal("rebelReactor_lb25")
		end
		local resultLb = G_addWrapLb(backSprie, ccp(resultSp:getPositionX() + G_getW(resultSp)/2, resultSp:getPositionY() - G_getH(resultSp) - 10), resultStr, G_getLS(20,16), G_getLS(100, 120) , {fColor=lbColor, anchorCcp=ccp(0.5, 1), lbType="center"})

		-- 右上角战斗时间
		local timeStr=G_getDataTimeStr(time)
		local timeLabel=G_addLb(backSprie, ccp(bgWidth - 20, titleBg:getPositionY() - G_getH(titleBg)/2), timeStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5)})

		-- 我方部队或者协防部队的描述
		local descStr = ""

		if rtype <= 0 then -- 自己设置的部队
			descStr = getlocal("rebelReactor_lb26", {troopsPos})
		else
			if rtype == 1 then -- 我协防别人的
				descStr = getlocal("rebelReactor_lb85", {helpOtherName})
			elseif rtype == 2 then -- 协防我的
				descStr = getlocal("rebelReactor_lb26", {4})..getlocal("rebelReactor_lb86")
			end
		end

    	local descLb = G_addWrapLb(backSprie, ccp(lbBeginX, bgHeight - 50), descStr, G_getLS(20,16), bgWidth - lbBeginX - 10, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1)})

		-- 损失率
		local loseRateLb = G_addWrapLb(backSprie, ccp(lbBeginX, descLb:getPositionY() - G_getH(descLb) - lbInterval), getlocal("rebelReactor_lb59", {loseRate/100}), G_getLS(20,16), G_getLS(180, 200), {fColor=G_ColorWhite, anchorCcp=ccp(0, 1)})

		-- 获得积分值
		local scoreStr = ""
		if isVictory==1 then
			scoreStr=getlocal("serverwar_get_point")..scoreNum
		else
			-- scoreStr=getlocal("rebelReactor_lb28")
			scoreStr=getlocal("serverwar_get_point")..scoreNum
		end
		local scorelb = G_addWrapLb(backSprie, ccp(loseRateLb:getPositionX() + G_getW(loseRateLb) + 10, loseRateLb:getPositionY()), scoreStr, G_getLS(20,16), G_getLS(180, 200), {fColor=G_ColorWhite, anchorCcp=ccp(0, 1)})

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function defenceEnemyReportDialog:showBattle(reportVo)

	if battleScene.isBattleing==true then
		do return end
	end
	
	local function gotoBattle(newReportVo)
		if newReportVo.report==nil or SizeOfTable(newReportVo.report)==0 then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
		else
			local isAttacker=false
			if newReportVo.type==1 then
				isAttacker=true
			end
			local data={data=newReportVo,isAttacker=isAttacker,isReport=true}
			data.battleType = G_defenceEnemy_battleType
			battleScene:initData(data, self.layerNum+1)
		end
	end

	-- 战斗表现
	if reportVo.reportFlag and reportVo.reportFlag == 1 then
		gotoBattle(reportVo)
	else
		defenceEnemyVoApi:getReportContent(reportVo.rid,gotoBattle)
	end

end

--点击了cell或cell上某个按钮
function defenceEnemyReportDialog:cellClick(reportVo)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if battleScene.isBattleing==true then
			do return end
		end
        PlayEffect(audioCfg.mouseClick)

		local num=defenceEnemyVoApi:getReportNum()
		if true then
		-- if self.mailClick==0 then
			-- self.mailClick=1
			-- local reportVoTab=defenceEnemyVoApi:getReportList()
			-- local reportVo=reportVoTab[idx+1]
			if reportVo==nil then
				do return end
			end
			self:showBattle(reportVo)
		end
    end
end

function defenceEnemyReportDialog:tick()
	-- if self.mailClick>0 then
	-- 	self.mailClick=0
	-- end
	-- local flag=defenceEnemyVoApi:getFlag()
	-- if flag==0 then
	-- 	self:refresh()
	-- 	defenceEnemyVoApi:setFlag(1)
	-- end
end

function defenceEnemyReportDialog:refresh()
	if self~=nil then
		if self.noEmailLabel then
			if defenceEnemyVoApi:getReportNum()==0 then
				self.noEmailLabel:setVisible(true)
			else
				self.noEmailLabel:setVisible(false)
			end
		end
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function defenceEnemyReportDialog:dispose()

	-- self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.tvHeight=nil
	self.tvPosY=nil
	self.noEmailLabel=nil
	
    self.bgLayer=nil
    self.layerNum=nil
end