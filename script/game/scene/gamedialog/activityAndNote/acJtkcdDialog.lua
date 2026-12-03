-- 军团开采队
acJtkcdDialog=commonDialog:new()

function acJtkcdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

	self.showTasks = {}
	self.rankList = {}
	self.showTs = nil

    self.layerTb = nil
    self.selectTabIndex = 1
	self.contentTvTb = {}
	self.recordPosY = nil

    return nc
end 

function acJtkcdDialog:initTableView()
	local function realSwitchSubTab()
		self.showTs = G_getWeeTs(base.serverTime)
		self:initTitle()
        self:updateUI()
    end
	acJtkcdVoApi:requestInitData(realSwitchSubTab)
end

function acJtkcdDialog:initTitle()	

    local vo=acJtkcdVoApi:getAcVo()
    local cfg=vo.acCfg
    local fontSize = G_getLS(20,18)

	local sy=G_VisibleSizeHeight-80
	-- 顶上的banner	
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acJtkcd/ac_jtkcdBkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=1})
	local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
	-- i
	G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 25, sy - 5), 8, "ac_jtkcd_info", {childNum=5, anchorCcp=ccp(1, 1), paramTb={{cfg.descParm[2], cfg.descParm[1]}}})

    -- 活动时间
	local timebg=G_addScale9Sp(bkg, ccp(0, bkg:getContentSize().height), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(bkgW, 60), {anchorCcp=ccp(0,1)} )
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acJtkcdVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    
    self.topBkg = bkg
    self.topBkgH = bkgH
	self.topBkgW = bkgW

	-- 购买礼包
	local function confirmCallBack()
		if self.buyBtn then
			self.buyBtn:setPosition(ccp(10000,0))
		end
		G_closeAllCommonDialog()
	end
	local function clickHandler()
		if allianceVoApi:isHasAlliance() == false then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
            do return end
		else
			acJtkcdVoApi:openBuyDialog(self.layerNum, confirmCallBack)
		end
	end

	-- 价格按钮
	local moneyNum = G_getMoney_ac(cfg.charge)
	local payCfg=G_getPayCfg("platCfgStoreCfg")
	local moneyType = payCfg.moneyType[GetMoneyName()]
	local btnStr = getlocal("ac_jtkcd_lb3",{moneyNum, moneyType})
	local canBuy = true
	if vo.u == 1 then
		btnStr = getlocal("hasBuy")
		canBuy = true
	end
	self.buyBtn=G_addBtn(bkg, self.layerNum, ccp(bkgW - 10, 10), btnStr, "ac_common_btn3.png", "ac_common_btn4.png", clickHandler,{anchorCcp=ccp(1, 0), touchNum=5})
	self.buyBtn:setEnabled(canBuy)
	if vo.u == 1 then
		self.buyBtn:setPosition(ccp(10000,0))
	end
end

-- 三个页签的主体
function acJtkcdDialog:initMainContent()
	local vo = acJtkcdVoApi:getAcVo()
	local fontSize = G_getLS(20,18)
    if self.layerTb==nil then
		self.layerTb = {}
		self.selectTabIndex = 1 -- 默认显示第一分页
		local layerCount = 3
	    local tvWidth = G_VisibleSizeWidth-40
	    local taskTabPosY = G_VisibleSizeHeight-80-self.topBkgH
		local tvHeight = taskTabPosY-80-30

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	        layer:setAnchorPoint(ccp(0,0))
	        layer:setPosition(-9999,0)
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end

			local selfAlliance=allianceVoApi:getSelfAlliance()
			local selfAid
			if(selfAlliance~=nil)then
				selfAid=selfAlliance.aid
			else
				selfAid = 0
			end

			local layerTv = nil
			if kk == 1 then -- 积分奖励
				local awardHeight = 180
				-- 军团进度
				local allienceSchedualLb = G_addWrapLb(layer, ccp(30, taskTabPosY - 75), getlocal("ac_jtkcd_lb1", {vo.ainfo[1]}), fontSize, 290, {anchorCcp=ccp(0, 1), fColor=ccc3(225, 244, 255), lbType="left", childNum=4})
				-- 个人进度
				local personalSchedualLb = G_addWrapLb(layer, ccp(G_getW(layer) - 30, allienceSchedualLb:getPositionY()), getlocal("ac_jtkcd_lb2", {vo.s}), fontSize, 290, {anchorCcp=ccp(1, 1), fColor=ccc3(225, 244, 255), lbType="right", childNum=4})

				local marginBottom = 100
				local tvHeight = taskTabPosY-78-30-(allienceSchedualLb:getContentSize().height)
				local bigCellHeight = #vo.acCfg.rewardList * awardHeight + 20 + tvHeight - 220 + marginBottom
				local bottomContentY = bigCellHeight - (tvHeight - 220)
				local fontColor = ccc3(183,247,255)

				local recordNum = 0
				local totalSchedual = 0
				local function rewardTvCallBack(handler,fn,idx,cel)
					if fn=="numberOfCellsInTableView" then
						return 1
					elseif fn=="tableCellSizeForIndex" then
						return CCSizeMake(tvWidth,bigCellHeight)
					elseif fn=="tableCellAtIndex" then
						local cell=CCTableViewCell:new()
						cell:autorelease()

						-- 底下的背景
						local bkgSp = G_addScale9Sp(cell, ccp(0, bigCellHeight), "ac_jtkcdawardContentBkg.jpg", CCRect(300,580, 1, 10), CCSizeMake(tvWidth, bigCellHeight), {anchorCcp=ccp(0, 1)})
						local bkgWidth = G_getW(bkgSp)
						local bkgHeight = G_getH(bkgSp)

	
						local awardBgWidth = 210 -- 左右两侧奖励背景的宽度
						-- 奖励背景
						local leftAwardBg = G_addScale9Sp(bkgSp, ccp(10, bottomContentY), "ac_jtkcd_rewardBgBlue.jpg", CCRect(100,1058, 1, 1), CCSizeMake(awardBgWidth, bottomContentY - marginBottom), {anchorCcp=ccp(0, 1)})
						local rightAwardBg = G_addScale9Sp(bkgSp, ccp(bkgWidth - 10 , bottomContentY), "ac_jtkcd_rewardBgYellow.jpg", CCRect(100,1058, 1, 1), CCSizeMake(awardBgWidth, bottomContentY - marginBottom), {anchorCcp=ccp(1, 1)})

						local function requestCallBack()
							if self.layerTb ~= nil and self.contentTvTb[1] then
								local recordPoint = self.contentTvTb[1]:getRecordPoint()
								self.contentTvTb[1]:reloadData()
								self.contentTvTb[1]:recoverToRecordPoint(recordPoint)
							end
						end
						local sx = 55
						for k, v in pairs(vo.acCfg.rewardList) do
							local rewardCfg = v
							-- 两边奖励的领取状态 0 可领取 1 已经领取 2 个人积分不足 3 军团积分不足 4 两个积分都不足 5 没解锁战令
							local leftAwardState = acJtkcdVoApi:getAwardState(1, v)
							local rightAwardState = acJtkcdVoApi:getAwardState(2, v, true)
							-- 左边奖励
							-- 左边个人积分描述
							local descColor = fontColor
							if leftAwardState == 2 then
								descColor = G_notOwnedColor
							elseif leftAwardState == 1 then
								descColor = G_ColorGray
							end
							local leftScoreBg = G_addScale9Sp(leftAwardBg, ccp(G_getW(leftAwardBg)/2, G_getH(leftAwardBg) - 25 - (k - 1)*awardHeight), "ac_jtkcd_scoreBgBlue.png", CCRect(94, 13, 1, 1), CCSizeMake(awardBgWidth, 26), {anchorCcp=ccp(0.5, 1)})
							G_addWrapLb(leftScoreBg, ccp(G_getW(leftScoreBg)/2, G_getH(leftScoreBg)/2), getlocal("ac_jtkcd_lb5", {rewardCfg.needPersonalScore}), G_getLS(20, 16), 200, {anchorCcp=ccp(0.5, 0.5), fColor=descColor, lbType="center", childNum=1})

							local leftAwardCanTouch = false
							if leftAwardState == 1 or leftAwardState == 4 or leftAwardState == 3 then
								leftAwardCanTouch = true
							end
							if leftAwardState == 0 or leftAwardState == 1 then
								recordNum = recordNum + 1
							end

							local function clickItemIcon1()
								if layerTv and layerTv:getScrollEnable() == true and layerTv:getIsScrolled() == false then
									if leftAwardState == 0 then
										if selfAid == 0 then
											smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wsjkh_tab2_lab9"),30)
										else
											acJtkcdVoApi:getReward(1, requestCallBack)
										end
									elseif leftAwardState == 2 then
										smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jtkcd_tip1"),30)
									end
									return true
								else
									return false
								end
							end
							local commonReward = FormatItem(v.r1,nil,true)
							for k1,v1 in pairs(commonReward) do
								local icon,iconScale
								icon,iconScale=G_getItemIcon(v1,80,leftAwardCanTouch,self.layerNum,clickItemIcon1)
								icon:setTouchPriority(-(self.layerNum-1)*20-2)
								icon:setAnchorPoint(ccp(0.5, 0.5))
								icon:setPosition(sx+(k1-1)*100, G_getH(leftAwardBg) - 120 - (k - 1)*awardHeight)
								if v1.type=="p" and leftAwardCanTouch then
									G_showPropDetail2(v1.key,icon,nil,nil,self.layerNum,nil,-326)
								end

								leftAwardBg:addChild(icon, 1)
								local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25)
								numLb:setAnchorPoint(ccp(1,0))
								numLb:setPosition(icon:getContentSize().width-5,5)
								icon:addChild(numLb, 1)
								-- 奖励显示状态处理 已领取 可领取 普通状态
								if leftAwardState == 1 then
									local maskSp = G_addScale9Sp(leftAwardBg, ccp(icon:getPositionX(),icon:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(80, 80), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
									-- G_addWrapLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,16), G_getW(maskSp) - 10, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew, lbType="center"})
									G_addLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
								end
								if leftAwardState == 0 then
									G_addRectFlicker(icon, 1.4, 1.4)
								else
									G_removeFlicker(itemIcon)
								end
							end

							-- 右边奖励
							-- 右边个人积分描述
							local rightScoreBg = G_addScale9Sp(rightAwardBg, ccp(G_getW(rightAwardBg)/2, G_getH(rightAwardBg) - 25 - (k - 1)*awardHeight), "ac_jtkcd_scoreBgYellow.png", CCRect(94, 13, 1, 1), CCSizeMake(awardBgWidth, 26), {anchorCcp=ccp(0.5, 1)})
							local descColor = ccc3(252,235,194)
							if rightAwardState == 2 then
								descColor = G_notOwnedColor
							elseif rightAwardState == 1 then
								descColor = G_ColorGray
							end
							G_addWrapLb(rightScoreBg, ccp(G_getW(rightScoreBg)/2, G_getH(rightScoreBg)/2), getlocal("ac_jtkcd_lb5", {rewardCfg.needPersonalScore}), G_getLS(20, 16), 200, {anchorCcp=ccp(0.5, 0.5), fColor=descColor, lbType="center", childNum=1})

							local rightAwardCanTouch = false
							if rightAwardState == 1 or rightAwardState == 4 or rightAwardState == 3 or rightAwardState == 5 then
								rightAwardCanTouch = true
							end
							local function clickItemIcon2()
								if layerTv and layerTv:getScrollEnable() == true and layerTv:getIsScrolled() == false then
									if rightAwardState == 0 then
										if selfAid == 0 then
											smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wsjkh_tab2_lab9"),30)
										else
											acJtkcdVoApi:getReward(2, requestCallBack)
										end
									elseif rightAwardState == 2 then
										smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jtkcd_tip1"),30)
									end
									return true
								else
									return false
								end
							end
							local superReward = FormatItem(v.r2,nil,true)
							for k2,v2 in pairs(superReward) do
								local icon,iconScale
								icon,iconScale=G_getItemIcon(v2,80,rightAwardCanTouch,self.layerNum,clickItemIcon2)
								icon:setTouchPriority(-(self.layerNum-1)*20-2)
								icon:setAnchorPoint(ccp(0.5, 0.5))
								icon:setPosition(sx+(k2-1)*100, G_getH(rightAwardBg) - 120 - (k - 1)*awardHeight)
								if v2.type=="p" and rightAwardCanTouch then
									G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum,nil,-326)
								end

								rightAwardBg:addChild(icon, 1)
								local numLb=GetTTFLabel("x"..FormatNumber(v2.num),25)
								numLb:setAnchorPoint(ccp(1,0))
								numLb:setPosition(icon:getContentSize().width-5,5)
								icon:addChild(numLb, 1)
								-- 奖励显示状态处理 已领取 可领取 普通状态
								if rightAwardState == 1 then
									local maskSp = G_addScale9Sp(rightAwardBg, ccp(icon:getPositionX(),icon:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(80, 80), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
									-- G_addWrapLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,16), G_getW(maskSp) - 10, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew, lbType="center"})
									G_addLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
								elseif rightAwardState == 5 then
									local maskSp = G_addScale9Sp(rightAwardBg, ccp(icon:getPositionX(),icon:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(80, 80), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
									G_addWrapLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("backstage12013"), G_getLS(18,14), G_getW(maskSp) - 10, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
								end
								if rightAwardState == 0 then
									G_addRectFlicker(icon,1.4,1.4)
								else
									G_removeFlicker(itemIcon)
								end
							end

							-- 进度条两边的刻度值
							local centerValueNumBg = G_addSp(bkgSp, ccp(tvWidth/2, bottomContentY - 38 - (k - 1)*awardHeight), "ac_jtkcd_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
							local deepValueLb = G_addWrapLb(bkgSp, ccp(tvWidth/2, bottomContentY - 38 - (k - 1)*awardHeight), rewardCfg.needAllianceScore, fontSize, 65, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4, fColor=fontColor})
						end

						-- 中间进度条
						local awardTbSize = #vo.acCfg.rewardList
						local maxPoint=vo.acCfg.rewardList[awardTbSize].needAllianceScore
						local acPoint= math.min(vo.ainfo[1], maxPoint)
						local function gerNexNum(i)
							if i<1 then
								return 0
							end
							return vo.acCfg.rewardList[i].needAllianceScore
						end
					
						local function getPer()
							local pW=100/awardTbSize
							local per=0
							for i=1,awardTbSize do
								local preNum=gerNexNum(i-1)
								local curNum=gerNexNum(i)
								
								if acPoint>=curNum then
									per=per+pW
								else
									per=per+(acPoint-preNum)/(curNum-preNum)*pW
									return per
								end
							end
							return per
						end
						local per = getPer() 
						totalSchedual = per
						local barWidth = bottomContentY				
						AddProgramTimer(bkgSp,ccp(tvWidth/2, barWidth/2 + awardHeight - 30),111,12,nil,"ac_jtkcd_proBg.png","ac_jtkcd_proBar.png",131,1,1)
						local timerSpriteLv = bkgSp:getChildByTag(111)
						timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
						timerSpriteLv:setPercentage(per)
						timerSpriteLv:setRotation(90)
						timerSpriteLv:setScaleX(barWidth/timerSpriteLv:getContentSize().width)
						local bg = bkgSp:getChildByTag(131)
						bg:setRotation(-90)
						bg:setScaleX(barWidth/bg:getContentSize().width)

						-- 图标
						local function iconClick()
							if self.contentTvTb[1] then
								local recordY = 0
								if recordNum > 1 then
									recordY = recordNum * awardHeight
								end
				
								local recordPoint = self.contentTvTb[1]:getRecordPoint()
								recordPoint.y = self.recordPosY
								self.contentTvTb[1]:recoverToRecordPoint(recordPoint)
							end
						end
						local spStr = "ac_jtkcd_iconBlue.png"
						if vo.u and vo.u == 1 then
							spStr = "ac_jtkcd_iconYellow.png"
						end
						G_addSp(bkgSp, ccp(bkgWidth/2, bottomContentY + awardHeight - 25), spStr, {anchorCcp=ccp(0.5,1), childNum=3, callFun=iconClick, touchNum=3, layerNum=self.layerNum})
	

						return cell
					elseif fn=="ccTouchBegan" then
						return true
					elseif fn=="ccTouchMoved" then
					elseif fn=="ccTouchEnded"  then
					end
				end
				local hd1= LuaEventHandler:createHandler(rewardTvCallBack)
				layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth, tvHeight),nil)
				layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
				layerTv:setAnchorPoint(ccp(0,0))
				layerTv:setPosition(ccp(20,25))
				layerTv:setMaxDisToBottomOrTop(80)
				layer:addChild(layerTv, 2)

				local recordY = 0
				if recordNum > 1 then
					recordY = recordNum * awardHeight
				end

				local recordPoint = layerTv:getRecordPoint()
				recordPoint.y = recordPoint.y + bottomContentY * totalSchedual/100 - 110
				self.recordPosY = recordPoint.y
				layerTv:recoverToRecordPoint(recordPoint)

			elseif kk == 2 then -- 任务
				local cellHeight = 150
				local descStr = ""
				if selfAid == 0 then
					descStr = getlocal("ac_jtkcd_lb12")
					local function btnClick()
						if allianceVoApi:isHasAlliance()==false then
							local bid=1
							local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
							if buildVo and buildVo.level<4 then --指挥中心5级开放军团
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
							else
								G_closeAllCommonDialog()
								require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
								local td=allianceDialog:new(1,3)
								G_AllianceDialogTb[1]=td
								local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
								local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
								sceneGame:addChild(dialog, 3)
							end
						end
					end
					G_addBtn(layer, self.layerNum, ccp(G_getW(layer)/2, tvHeight/2), getlocal("alliance_email_title3"), "ac_common_btn3.png", "ac_common_btn4.png", btnClick, {anchorCcp=ccp(0.5, 0.5), touchNum=5})
				else
					descStr = getlocal("ac_jtkcd_lb4")
					local function taskTvCallBack(handler,fn,idx,cel)
						if fn=="numberOfCellsInTableView" then
							return SizeOfTable(self.showTasks)
						elseif fn=="tableCellSizeForIndex" then
							return CCSizeMake(tvWidth,cellHeight)
						elseif fn=="tableCellAtIndex" then
							local cell=CCTableViewCell:new()
							cell:autorelease()
		
							local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtczyl_cell.png", CCRect(350,100,1,1), function () end)
							backSprie:setContentSize(CCSizeMake(tvWidth-10, cellHeight-5))
							backSprie:setPosition(ccp(5, cellHeight-5))
							backSprie:setAnchorPoint(ccp(0, 1))
							backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
							cell:addChild(backSprie)
		
							local bgWidth = backSprie:getContentSize().width
							local bgHeight = backSprie:getContentSize().height
		
							local task = self.showTasks[idx+1]
							local taskCfg = task.cfg
		
							-- 任务名字
							local maxNum = taskCfg.value
							local curNum = math.min(maxNum, task.info[1]%maxNum)
							local taskName=G_getTaskName(taskCfg.type,{FormatNumber(curNum),FormatNumber(maxNum)})
							local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(350, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
							taskNameLb:setPosition(10, G_getH(backSprie)-5)
							taskNameLb:setAnchorPoint(ccp(0, 1))
							backSprie:addChild(taskNameLb, 1)
		
							-- 任务状态 未完成 已完成
							if task.info[2] < taskCfg.limit then
								-- 完成次数
								local finishNumLb = GetTTFLabelWrap(getlocal("ac_hdlz_lb1",{task.info[2], taskCfg.limit}), G_getLS(22,18), CCSizeMake(225, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
								finishNumLb:setPosition(G_getW(backSprie) - 25, taskNameLb:getPositionY())
								finishNumLb:setAnchorPoint(ccp(1, 1))
								backSprie:addChild(finishNumLb, 2)
	
								-- 前往按钮
								if taskCfg.type ~= "dl2" then
									local function btnHandler()
										G_goToDialog(taskCfg.type, self.layerNum + 1, true)
									end
									G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie) - 25, G_getH(backSprie)/2 - 10), getlocal("activity_heartOfIron_goto"), "ac_common_btn7.png", "ac_common_btn8.png", btnHandler, {anchorCcp=ccp(1,0.5), touchNum=3})
								end
							else
								local finishNumLb = GetTTFLabelWrap(getlocal("activity_jinjiezhuangbei_2"), G_getLS(22,18), CCSizeMake(225, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
								finishNumLb:setPosition(G_getW(backSprie) - 25, G_getH(backSprie)/2)
								finishNumLb:setAnchorPoint(ccp(1, 0.5))
								backSprie:addChild(finishNumLb, 2)
							end
		
							local function checkTvScroll()
								if layerTv and layerTv:getScrollEnable() == true and layerTv:getIsScrolled() == false then
									return true
								else
									return false
								end
							end
							
							-- 奖励
							local award = FormatItem(taskCfg.r, true, true)
							for j = 1, #award do
								local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
								icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
								icon:setAnchorPoint(ccp(0, 0))
								icon:setPosition(ccp(15 + (j - 1) * 90, 15))
								backSprie:addChild(icon, 1)
								
								local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
								numLabel:setAnchorPoint(ccp(1, 0))
								numLabel:setPosition(icon:getContentSize().width - 10, 5)
								icon:addChild(numLabel, 1)
							end
		
							return cell
						elseif fn=="ccTouchBegan" then
							return true
						elseif fn=="ccTouchMoved" then
						elseif fn=="ccTouchEnded"  then
						end
					end
					local hd1= LuaEventHandler:createHandler(taskTvCallBack)
					layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight),nil)
					layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
					layerTv:setAnchorPoint(ccp(0,0))
					layerTv:setPosition(ccp(20,30))
					layerTv:setMaxDisToBottomOrTop(80)
					layer:addChild(layerTv,2)
				end
				--页签底下的一行描述
				G_addWrapLb(layer, ccp(tvWidth/2, 5), descStr, fontSize, 400, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=2})
			elseif kk == 3 then -- 排行
				if selfAid == 0 then
					local function btnClick()
						if allianceVoApi:isHasAlliance()==false then
							local bid=1
							local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
							if buildVo and buildVo.level<4 then --指挥中心5级开放军团
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
							else
								-- self:close()
								G_closeAllCommonDialog()
								require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
								local td=allianceDialog:new(1,3)
								G_AllianceDialogTb[1]=td
								local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
								local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
								sceneGame:addChild(dialog, 3)
							end
						end
					end
					G_addBtn(layer, self.layerNum, ccp(G_getW(layer)/2, tvHeight/2), getlocal("alliance_email_title3"), "ac_common_btn3.png", "ac_common_btn4.png", btnClick, {anchorCcp=ccp(0.5, 0.5), touchNum=5})
				else
					self.hasNoDataLb = G_addWrapLb(layer, ccp(G_getW(layer)/2, tvHeight/2), getlocal("serverWarLocal_noData"), fontSize, 400, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
					if SizeOfTable(self.rankList) > 0 then
						self.hasNoDataLb:setVisible(false)
					end
					-- 排行数据展示
					local cellHeight = 85
					local function rankTvCallBack(handler,fn,idx,cel)
						if fn=="numberOfCellsInTableView" then
							return SizeOfTable(self.rankList) + 1
						elseif fn=="tableCellSizeForIndex" then
							return CCSizeMake(tvWidth - 10,cellHeight)
						elseif fn=="tableCellAtIndex" then
							local cell=CCTableViewCell:new()
							cell:autorelease()

							local function cellClick1()
							end
							local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_rank_list_bg.png", CCRect(12, 12, 96, 110), cellClick1)
							backSprie:setContentSize(CCSizeMake(tvWidth -10, cellHeight - 5))
							backSprie:ignoreAnchorPointForPosition(false)
							backSprie:setAnchorPoint(ccp(0.5,1))
							backSprie:setIsSallow(false)
							backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
							cell:addChild(backSprie)
							backSprie:setPosition(ccp((G_VisibleSizeWidth-40)/2, cellHeight))
							
							local centerX,centerY=backSprie:getContentSize().width/2,backSprie:getContentSize().height/2
							local rankData
							
							local rankStr="" -- 排名
							local headId = "" -- 头像
							local nameStr="" -- 姓名
							local valueStr="" -- 积分
							local playerIcon

							local selfRankNum = acJtkcdVoApi:getSelfRankNum(self.rankList) -- 自己的排名
							if idx==0 then
								if selfRankNum == 0 then
									rankStr = getlocal("backstage30816")
								else
									rankStr = selfRankNum
								end
								nameStr=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
								valueStr=0
								if #self.rankList > 0 then
									for i = 1, #self.rankList do
										if self.rankList[i][1] == playerVoApi:getUid() then
											valueStr = self.rankList[i][2]
											break
										end
									end
								end

								local photo,photoTs = playerVoApi:getPic(true)
								local photoBoxAdd = playerVoApi:getPicOther()
								local photoBox = photoBoxAdd[1]
								local photoAdd = photoBoxAdd[2]
								playerIcon = playerVoApi:getPhotoContainer(photo,photoBox,photoAdd,playerVoApi:getUid(),"changePicBgBox.png")
								
							else
								rankData=self.rankList[idx]
								if rankData~=nil then
									rankStr=idx
									nameStr=rankData[3] or ""
									valueStr=rankData[2] or 0

									local uid = rankData[1] or 0
									headId = rankData[4] or playerVoApi:getDefaultPic(1) -- 头像
									local apic = rankData[5] or ""
									local bpic = rankData[6] or ""
									playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil,uid)
								end
							end
							local rankBar -- 特殊的底框
							if idx == 0 then
								rankBar=CCSprite:createWithSpriteFrameName("acZlhk_my.png")
								rankBar:setScaleX(backSprie:getContentSize().width/rankBar:getContentSize().width)
								rankBar:setScaleY(backSprie:getContentSize().height/rankBar:getContentSize().height)
								rankBar:setAnchorPoint(ccp(0.5,0.5))
								rankBar:setPosition(ccp(centerX,centerY))
								backSprie:addChild(rankBar,1)
							else
								if tonumber(rankStr)==1 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank1.png")
								elseif tonumber(rankStr)==2 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank2.png")
								elseif tonumber(rankStr)==3 then
									rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank3.png")
								end
								if rankBar then
									rankBar:setAnchorPoint(ccp(0,0.5))
									rankBar:setPosition(ccp(0,centerY))
									backSprie:addChild(rankBar,1)
								end
							end
							local rankLabel=GetTTFLabel(rankStr,fontSize)
							rankLabel:setAnchorPoint(ccp(0.5,0.5))
							rankLabel:setPosition(centerX - 240,centerY)
							cell:addChild(rankLabel,2)
							
							local rankSp
							if tonumber(rankStr)==1 then
								rankSp=CCSprite:createWithSpriteFrameName("top1.png")
							elseif tonumber(rankStr)==2 then
								rankSp=CCSprite:createWithSpriteFrameName("top2.png")
							elseif tonumber(rankStr)==3 then
								rankSp=CCSprite:createWithSpriteFrameName("top3.png")
							end
							if rankSp then
								rankSp:setAnchorPoint(ccp(0.5,0.5))
								rankSp:setPosition(ccp(centerX - 240,centerY))
								backSprie:addChild(rankSp,3)
								rankLabel:setVisible(false)
							end
					
							-- 头像
							if playerIcon then
								playerIcon:setPosition(centerX - 140,centerY)
								backSprie:addChild(playerIcon,2)
								playerIcon:setScale(65/playerIcon:getContentSize().height)
							end

							local nameLabel=GetTTFLabel(nameStr,fontSize)
							nameLabel:setAnchorPoint(ccp(0.5,0.5))
							nameLabel:setPosition(centerX - 40,centerY)
							backSprie:addChild(nameLabel,2)
					
							local valueLabel=GetTTFLabel(FormatNumber(valueStr),fontSize)
							valueLabel:setAnchorPoint(ccp(0.5,0.5))
							valueLabel:setPosition(centerX+210,centerY)
							backSprie:addChild(valueLabel,2)

							return cell
						elseif fn=="ccTouchBegan" then
							return true
						elseif fn=="ccTouchMoved" then
						elseif fn=="ccTouchEnded"  then
						end
					end
					local hd1= LuaEventHandler:createHandler(rankTvCallBack)
					layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight),nil)
					layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
					layerTv:setAnchorPoint(ccp(0,0))
					layerTv:setPosition(ccp(20,30))
					layerTv:setMaxDisToBottomOrTop(80)
					layer:addChild(layerTv,2)
				end

			end
	        self.contentTvTb[kk] = layerTv
	    end

	    local tabItemTb = {}
	    local function onClickTab(tag)
	        PlayEffect(audioCfg.mouseClick)
	        local tabIdx = tag-10
	        for k,v in pairs(tabItemTb) do
	            if v:getTag()==(tabIdx+10) then
	                v:setEnabled(false)
	                self.selectTabIndex=tabIdx
	                local btnLb = tolua.cast(v:getChildByTag(33),"CCLabelTTF")
	            	if btnLb then
	            		btnLb:setColor(G_ColorWhite)
	            	end
	            else
	                v:setEnabled(true)
	                local btnLb = tolua.cast(v:getChildByTag(33),"CCLabelTTF")
	            	if btnLb then
	            		btnLb:setColor(G_tabTitleColorUnselected)
	            	end
	            end
	        end
	        for k,v in pairs(self.layerTb) do
	            if k==tabIdx then
	                v:setPositionX(0)
	                v:setVisible(true)
	            else
	                v:setPositionX(-99999)
	                v:setVisible(false)
	            end
	        end
	    end

	    local tabArray = CCArray:create()
	    for kk=1,layerCount do
	        local tabItem = CCMenuItemImage:create("minister_tabBtn6.png", "minister_tabBtn5.png","minister_tabBtn5.png")
	        tabItem:registerScriptTapHandler(onClickTab)
	        tabItem:setAnchorPoint(ccp(0,1))
	        tabItem:setPosition(20+(tabItem:getContentSize().width+2)*(kk-1),taskTabPosY)
	        tabItem:setTag(kk+10)
	        tabItem:setEnabled(true)
	        tabArray:addObject(tabItem)
	        tabItemTb[kk] = tabItem

	        local btnLb = GetTTFLabelWrap(getlocal("ac_jtkcd_tabLb"..kk),G_textSize,CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			btnLb:setAnchorPoint(ccp(0.5, 0.5))
			btnLb:setPosition(tabItem:getContentSize().width/2, tabItem:getContentSize().height/2)
			btnLb:setTag(33)
			tabItem:addChild(btnLb,2)
		end

		local touchForbid = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
		touchForbid:setTouchPriority(-(self.layerNum - 1)*20-5)
		touchForbid:setContentSize(CCSizeMake(G_VisibleSizeWidth, 80))
		touchForbid:setPosition(G_VisibleSizeWidth/2, taskTabPosY)
		touchForbid:setAnchorPoint(ccp(0.5, 1))
		touchForbid:setOpacity(0)
		self.bgLayer:addChild(touchForbid, 1)
		
	    local tabMenu = CCMenu:createWithArray(tabArray)
	    tabMenu:setPosition(ccp(0,0))
	    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	    self.bgLayer:addChild(tabMenu, 3)

	    onClickTab(self.selectTabIndex+10)

	else
		if self.contentTvTb then
			for k,v in pairs(self.contentTvTb) do
				if k == 1 and v then
					local recordPoint = v:getRecordPoint()
					v:reloadData()
					v:recoverToRecordPoint(recordPoint)
				else
					v:reloadData()
				end
			end
		end
	end
end

-- 任务数据
function acJtkcdDialog:initTaskContent()
    local vo = acJtkcdVoApi:getAcVo()
    self.showTasks = acJtkcdVoApi:getAllTaskInfo()
end

-- 排行数据
function acJtkcdDialog:initRankContent()
	local function rankHandler(sData, rankList)
		self.rankList = rankList
		if self.hasNoDataLb and SizeOfTable(self.rankList) > 0 then
			self.hasNoDataLb:setVisible(false)
		end
		if self.layerTb ~= nil and self.contentTvTb[3] then
			self.contentTvTb[3]:reloadData()
		end
    end
    acJtkcdVoApi:getRankData(rankHandler)
end

function acJtkcdDialog:tick()
	local vo=acJtkcdVoApi:getAcVo()
	if acJtkcdVoApi:acIsStop() == true then
		if self then
            self:close()
            do return end
        end
	end
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    elseif self.showTs and self.showTs < G_getWeeTs(base.serverTime) and base.serverTime > vo.et - 86400 then--跨天
        self.showTs = G_getWeeTs(base.serverTime)
        self:updateUI()
    end
end

function acJtkcdDialog:updateUI()
	self:initTaskContent() -- 任务内容
	self:initRankContent() -- 排行数据
	self:initMainContent()
end

function acJtkcdDialog:dispose()
	self.showTs = nil
	self.rankList = nil
	self.showTasks = nil
end
